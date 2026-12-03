# homebrew-tap

Homebrew formulae for [mac-status](https://github.com/toniarndt/mac-status) and [llm-status](https://github.com/toniarndt/llm-status).

```sh
brew install toniarndt/tap/mac-status
brew services start mac-status

brew install toniarndt/tap/llm-status
brew services start llm-status
```

## Releasing

With the app repo checked out next to this one, and both on an unchanged `main` that matches `origin`:

```sh
scripts/release.sh llm-status 0.5.1
```

It tags the app repo (`v0.5.1`), pushes the tag and points the formula at it through a merged pull request. Needs the [GitHub CLI](https://cli.github.com) (`gh`).
