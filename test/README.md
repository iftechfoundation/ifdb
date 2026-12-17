# IFDB tests

IFDB uses PHPUnit for unit tests and Hurl for HTTP smoke tests.

Both suites require Docker. Run the commands below from the repository root.

## Unit tests (PHPUnit)

Run all [PHPUnit](https://phpunit.de) tests in `test/unit/` without starting IFDB:

```sh
./docker-phpunit.sh
```

The script installs Composer dependencies in Docker and passes arguments to PHPUnit. For example, to run only the `FixDesc` tests:

```sh
./docker-phpunit.sh --filter FixDesc
```

## HTTP smoke tests (Hurl)

These tests require Node.js and npm. Once [IFDB is running locally](../README.md#preparing-your-own-development-environment), run the smoke tests in a separate terminal.

```sh
cd test
npm test
```

`http/run.mjs` runs [Hurl](https://hurl.dev) in Docker against the port published by this checkout's `web` container. It first runs `http/write/write.hurl` to register and activate a user and create test data. It then passes the captured values to the tests in `http/readonly/`, which run in parallel.
