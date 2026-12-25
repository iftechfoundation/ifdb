#!/bin/bash
set -euo pipefail

case "$1" in
    --test) revision=$(git rev-parse HEAD) ;;
    --publish|--check) revision=$(git log -1 --first-parent --format=%H -- Dockerfile .dockerignore docker) ;;
    *) exit 2 ;;
esac
context=$(mktemp -d)
trap 'rm -rf "$context"' EXIT
git archive "$revision" Dockerfile .dockerignore docker | tar -x -C "$context"

for site in dev prod; do
    repo=ghcr.io/iftechfoundation/ifdb-$site-runtime
    image=$repo:$revision
    if [[ $1 == --check ]]; then
        docker buildx imagetools inspect "$image" >/dev/null
        continue
    fi
    if [[ $1 == --publish ]]; then
        if status=$(docker buildx imagetools inspect "$image" 2>&1); then
            cosign verify --certificate-identity https://github.com/iftechfoundation/ifdb/.github/workflows/test-and-deploy.yml@refs/heads/main \
                --certificate-oidc-issuer https://token.actions.githubusercontent.com \
                -a "site=$site" -a "revision=$revision" "$image" >/dev/null
            echo "Already published $image"
            continue
        elif [[ $status != *": not found" ]]; then
            echo "$status" >&2
            exit 1
        fi
    fi

    build=(docker buildx build --platform linux/amd64 --target "$site-runtime"
        --label "org.opencontainers.image.revision=$revision"
        --label "org.opencontainers.image.source=https://github.com/iftechfoundation/ifdb")
    if [[ $1 == --test ]]; then
        "${build[@]}" --load -t "$image" "$context"
        ref=$image
    else
        "${build[@]}" --output "type=image,name=$repo,push-by-digest=true,push=true" \
            --metadata-file "$context/metadata.json" "$context"
        ref=$repo@$(jq -er '."containerimage.digest"' "$context/metadata.json")
    fi
    docker run --rm --network none -e IFDB_PORT=8081 "$ref" sh -ec '
        apachectl configtest
        test ! -e /var/www/html/home
        test ! -e /var/www/html/vendor
        test ! -e /var/www/html/local-credentials.php
        php -r "exit(!extension_loaded(\"mysqli\") || !extension_loaded(\"mbstring\") || !function_exists(\"imagettftext\"));"
    '
    if [[ $1 == --publish ]]; then
        cosign sign --yes -a "site=$site" -a "revision=$revision" "$ref"
        docker buildx imagetools create --prefer-index=false -t "$image" "$ref"
    fi
done
