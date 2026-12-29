# Contributing

Thanks for helping! Bug reports, ideas and pull requests are all welcome, in English or German.

## Reporting a bug

Please open an issue with:

- your distribution and the output of `cleanway --help`
- the command you ran and what it printed (remove private folder names first)
- what you expected instead

If `cleanway` offers something that should **not** be deleted, that is the most important kind of bug.

## Pull requests

1. Fork the repository and create a branch.
2. Make your change. User-facing texts need a German and an English version: `m "deutsch" "english"`.
3. Add a test to `tests/test.sh` if behaviour changes.
4. Open the pull request. GitHub runs the tests on Debian, Ubuntu and Fedora.

The tests change the system, so only run them as root in a container or VM:

```bash
docker run --rm -v "$PWD:/src:ro" debian:stable sh -c \
  "apt-get update && apt-get install -y sudo expect libglib2.0-bin gawk && bash /src/tests/test.sh"
```

## Rules that must not break

- System files are only offered if no installed package owns them.
- Nothing is deleted directly, everything goes to a trash folder first.
- When in doubt, leave the file alone.

AI-assisted changes are fine. Please say so in the pull request and make sure you understand the change.
