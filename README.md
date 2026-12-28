# trialapp

> Trial of the template that is archived after its first release

Trialapp.app is an agent (`LSUIElement`): it has no Dock icon and no window. It
needs macOS 26 or later.

## Install

```sh
brew install akira-toriyama/tap/trialapp
open "$(brew --prefix)/opt/trialapp/Trialapp.app"
```

The notes of each
[release](https://github.com/akira-toriyama/trialapp/releases) say how to install
the prebuilt app instead.

## Use

The command line is documented by its own help:

```sh
"$(brew --prefix)/opt/trialapp/Trialapp.app/Contents/MacOS/trialapp" --help
```

The app writes its log to `/tmp/trialapp.log`.

## Development

```sh
swift build && swift test
swift format --in-place --recursive Sources Tests Package.swift
CODESIGN_ID=- ./package.sh    # assemble Trialapp.app, signed ad-hoc
./run.sh                      # the same, then start it with debug logging on
./stop.sh                     # stop every running instance
```

- [Swift toolchain](https://github.com/akira-toriyama/.github/blob/main/docs/swift-toolchain.md)
  says which toolchains the package must build on.
- [Releasing a family app](https://github.com/akira-toriyama/.github/blob/main/docs/app-release.md)
  is the release procedure.
- Commits follow the
  [commit convention](https://github.com/akira-toriyama/.github/blob/main/CONTRIBUTING.md);
  `glyph.toml` is its machine-readable form.

## License

[MIT](LICENSE)
