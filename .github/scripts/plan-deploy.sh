#!/bin/bash
# Decides whether .github/workflows/deploy.yml deploys $SHA (or $GITHUB_SHA),
# and whether a production deploy waits for approval first. Writes `deploy`,
# `sha` (the commit to deploy), `needs-approval`, `restore-dev` and
# `follow-dev` to $GITHUB_OUTPUT and explains itself in the job summary.
#
# The dev branch is main plus the branches deploy-dev.yml merged into it, one
# merge commit each. When main moves, dev is rebuilt by merging the same
# commits into it again. If the dev branch already includes the commit, it's
# deployed as it is. `follow-dev` tells deploy.yml to deploy wherever the dev
# branch is by the time it deploys, in case it has moved since.
#
# MODE is one of:
#   dev            After a push to main. Merge dev's branches into this commit,
#                  push the result to dev and deploy it, unless one doesn't
#                  merge cleanly. If the merged PR has the deploy-on-merge
#                  label, deploy this commit alone and set `restore-dev`.
#   dev-for-prod   Run by hand (deploy-prod.yml), before prod-manual. Wait
#                  for the push of main's tip to pass its tests, then deploy
#                  it alone unless production already includes it, setting
#                  `restore-dev` if dev has branches that aren't on main.
#   dev-restore    After a production deploy whose dev deploy set
#                  `restore-dev`. Merge dev's branches into this commit again,
#                  dropping any that don't merge cleanly, and deploy the
#                  result.
#   dev-branches   Always deploy. Run by hand (deploy-dev.yml), which pushes
#                  dev first.
#   prod-on-merge  After a push to main deployed to dev. Deploy only if the
#                  merged PR has the deploy-on-merge label.
#   prod-manual    Run by hand, after dev-for-prod. Deploy everything that
#                  isn't in production yet.
#
# A production deploy waits for approval when:
#   - sql/migrations changed since the production tag;
#   - the merged PR has the schema-change label (prod-on-merge);
#   - main has other changes that aren't in production yet (prod-on-merge);
#   - there's no production tag yet.

set -euo pipefail

sha=$(git rev-parse "${SHA:-$GITHUB_SHA}")
repo=$GITHUB_REPOSITORY

out() { echo "$1=$2" >> "$GITHUB_OUTPUT"; }
say() { echo "$*"; echo "$*" >> "$GITHUB_STEP_SUMMARY"; }
skip() { say "$*"; out deploy false; out needs-approval false; exit 0; }
deploy_dev() { out deploy true; out sha "$1"; out needs-approval false; exit 0; }
merged_pr() {
  SHA=$sha gh api "repos/$repo/commits/$sha/pulls" \
    --jq '[.[] | select(.merge_commit_sha == env.SHA)] | first // empty | {number, labels: [.labels[].name]}'
}
deploy_on_merge() {
  local pr
  pr=$(merged_pr) || exit 1
  [[ -n $pr ]] && jq -e '.labels | index("deploy-on-merge")' <<< "$pr" > /dev/null
}
# actions/checkout points origin/main at the commit being deployed, even if
# main has moved since.
fetch_branches() {
  git fetch -q origin '+refs/heads/*:refs/remotes/origin/*'
}
# Prints the commits deploy-dev.yml merged into the dev branch that $sha
# doesn't include, each followed by its merge's subject.
dev_branches() {
  local _ commit subject
  git rev-parse -q --verify refs/remotes/origin/dev > /dev/null || return 0
  git log --first-parent --merges --reverse --format='%P %s' "$sha..refs/remotes/origin/dev" |
    while read -r _ commit subject; do
      if [[ $subject == 'Merge '*' into dev' ]] && ! git merge-base --is-ancestor "$commit" "$sha"; then
        echo "$commit $subject"
      fi
    done
}
# Merges dev's branches into $sha, pushes the result to dev and leaves it at
# HEAD, retrying if the dev branch moves meanwhile. Sets $merged and
# $conflicts to the merges' subjects. In dev mode, skips if a branch doesn't
# merge cleanly.
rebuild_dev() {
  local dev branches commit subject result
  git config user.name "github-actions[bot]"
  git config user.email "41898282+github-actions[bot]@users.noreply.github.com"
  for _ in 1 2 3; do
    fetch_branches
    dev=$(git rev-parse refs/remotes/origin/dev)
    if git merge-base --is-ancestor "$sha" "$dev"; then
      say "The dev branch already includes \`$sha\`, so this is deploying it as it is."
      out follow-dev true
      deploy_dev "$dev"
    fi
    branches=$(dev_branches)
    merged=()
    conflicts=()
    git checkout -q --detach "$sha"
    while read -r commit subject; do
      if [[ -z $commit ]]; then
        continue
      fi
      if git merge -q --no-ff --no-edit -m "$subject" "$commit"; then
        merged+=("$subject")
      else
        git merge --abort
        conflicts+=("$subject")
      fi
    done <<< "$branches"
    if [[ $MODE == dev ]] && ((${#conflicts[@]})); then
      echo "::warning::Dev's branches don't merge cleanly into main anymore."
      say_list "These don't merge cleanly into \`$sha\`:" "${conflicts[@]}"
      skip "So this isn't deploying to dev. Fix them and run Deploy branches to dev again."
    fi
    if result=$(git push -q --force-with-lease="refs/heads/dev:$dev" origin HEAD:refs/heads/dev 2>&1); then
      out follow-dev true
      return
    fi
    if [[ $(git ls-remote origin refs/heads/dev) == "$dev"* ]]; then
      echo "$result"
      exit 1
    fi
  done
  echo "::error::The dev branch kept changing while this was running."
  exit 1
}
say_list() {
  local item
  say "$1"
  say ""
  for item in "${@:2}"; do
    say "- $item"
  done
  say ""
}
say_rebuilt() {
  if ((${#merged[@]})); then
    say_list "Deploying \`$sha\` to dev, with these merged in:" "${merged[@]}"
  else
    say "Deploying \`$sha\` to dev."
  fi
}
wait_for_tests() {
  local id jobs failed passed=' completed success$|^runtimes completed skipped$' commit=$1
  for _ in $(seq 1 360); do
    id=$(gh api -X GET "repos/$repo/actions/workflows/test-and-deploy.yml/runs" \
      -f head_sha="$commit" -f event=push -f branch=main \
      --jq '.workflow_runs | max_by(.run_number) // empty | .id')
    jobs=
    if [[ -n $id ]]; then
      jobs=$(gh api "repos/$repo/actions/runs/$id/jobs" \
        --jq '.jobs[] | select(.name == "phpunit" or .name == "hurl" or .name == "runtimes") | "\(.name) \(.status) \(.conclusion)"')
    fi
    if [[ $(grep -Ec "$passed" <<< "$jobs") == 3 ]]; then
      return
    fi
    if failed=$(grep ' completed ' <<< "$jobs" | grep -Ev "$passed"); then
      echo "::error::Checks on $commit failed: $failed"
      exit 1
    fi
    echo "Waiting for tests and runtime images on $commit..."
    sleep 10
  done
  echo "::error::Timed out waiting for tests and runtime images on $commit."
  exit 1
}

case $MODE in
  dev)
    fetch_branches
    branches=$(dev_branches)
    if [[ -z $branches ]]; then
      say "Deploying \`$sha\` to dev."
      deploy_dev "$sha"
    fi
    if deploy_on_merge; then
      say "Deploying \`$sha\` to dev before production. Dev gets its branches that aren't on main back afterwards."
      out restore-dev true
      deploy_dev "$sha"
    fi
    rebuild_dev
    say_rebuilt
    deploy_dev "$(git rev-parse HEAD)"
    ;;
  dev-for-prod)
    if git rev-parse -q --verify refs/tags/production > /dev/null &&
      git merge-base --is-ancestor "$sha" production; then
      skip "Production already includes \`$sha\`, so this isn't deploying it to dev first."
    fi
    wait_for_tests "$sha"
    fetch_branches
    branches=$(dev_branches)
    if [[ -n $branches ]]; then
      say "Deploying \`$sha\` to dev before production. Dev gets its branches that aren't on main back afterwards."
      out restore-dev true
    else
      say "Deploying \`$sha\` to dev."
    fi
    deploy_dev "$sha"
    ;;
  dev-restore)
    rebuild_dev
    if ((${#conflicts[@]})); then
      echo "::warning::Some of dev's branches don't merge cleanly into main anymore, so dev doesn't have them."
      say_list "These don't merge cleanly into \`$sha\`, so the dev branch doesn't have them anymore:" "${conflicts[@]}"
    fi
    say_rebuilt
    deploy_dev "$(git rev-parse HEAD)"
    ;;
  dev-branches)
    wait_for_tests "$GITHUB_SHA"
    say "Deploying \`$sha\` to dev."
    out follow-dev true
    deploy_dev "$sha"
    ;;
  prod-on-merge | prod-manual) ;;
  *)
    echo "::error::Unknown MODE: $MODE"
    exit 1
    ;;
esac

reasons=()

if [[ $MODE == prod-on-merge ]]; then
  pr=$(merged_pr)
  if [[ -z $pr ]]; then
    skip "No merged pull request has \`$sha\` as its merge commit, so this isn't deploying to production."
  fi
  number=$(jq -r .number <<< "$pr")
  if ! jq -e '.labels | index("deploy-on-merge")' <<< "$pr" > /dev/null; then
    skip "PR #$number doesn't have the deploy-on-merge label, so this isn't deploying to production."
  fi
  if jq -e '.labels | index("schema-change")' <<< "$pr" > /dev/null; then
    reasons+=("PR #$number has the schema-change label.")
  fi
fi

say "## Production deploy of \`$sha\`"

if git rev-parse -q --verify refs/tags/production > /dev/null; then
  if git merge-base --is-ancestor "$sha" production; then
    skip "Production already includes \`$sha\`. To redeploy it anyway, run dgf/deploy-prod.sh."
  fi
  say ""
  say "Changes on main since the last production deploy:"
  say ""
  say "$(git log --first-parent --format='- %h %s' "production..$sha")"
  count=$(git rev-list --first-parent --count "production..$sha")
  if [[ $MODE == prod-on-merge && $count -gt 1 ]]; then
    reasons+=("main has $((count - 1)) other change(s) that aren't in production yet.")
  fi
  if ! git diff --quiet production "$sha" -- sql/migrations; then
    reasons+=("sql/migrations changed since the last production deploy. The deploy will run the new migrations.")
  fi
else
  reasons+=("There's no production tag yet, so this can't tell what the deploy includes.")
fi

say ""
if ((${#reasons[@]})); then
  say "This deploy waits for approval because:"
  say ""
  for reason in "${reasons[@]}"; do
    say "- $reason"
  done
  out needs-approval true
else
  say "Deploying without approval."
  out needs-approval false
fi
out deploy true
out sha "$sha"
