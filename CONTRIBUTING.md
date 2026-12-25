# Contributing

* When creating pull requests, target the `main` branch. Please rebase your PRs and keep each commit small and focused. It's OK to have a big PR, as long as each commit in the PR is small, but smaller PRs are better, if feasible.
* It's OK to file a PR that only partially works, just to begin discussion about the code.
* This is PHP, so we need to be particularly careful about [XSS](https://owasp.org/www-community/attacks/xss/) bugs.
* [SQL injections](https://cheatsheetseries.owasp.org/cheatsheets/SQL_Injection_Prevention_Cheat_Sheet.html) are also a major risk.
* Be sure to [run the tests](test/README.md). We won't merge a PR that fails automated tests.
* Be careful when adding new automated tests. We're not aiming for 100% test coverage. The tests we add should be good regression tests, i.e. tests that we reasonably believe would find a bug when adding functionality in the future. (Sometimes it makes sense to write extra tests while developing a new feature, but not to add all of those tests to the repository when you're filing the PR.)
* If a change is difficult to test automatically, it's OK to test it manually and describe what you tested in the PR.
