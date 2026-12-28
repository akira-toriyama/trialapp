# myapp

> Empty macOS app that does nothing yet

Myapp.app is an agent (`LSUIElement`): it has no Dock icon and no window. It
needs macOS 26 or later.

## Install

```sh
brew install akira-toriyama/tap/myapp
open "$(brew --prefix)/opt/myapp/Myapp.app"
```

The notes of each
[release](https://github.com/akira-toriyama/myapp/releases) say how to install
the prebuilt app instead.

## Use

The command line is documented by its own help:

```sh
"$(brew --prefix)/opt/myapp/Myapp.app/Contents/MacOS/myapp" --help
```

The app writes its log to `/tmp/myapp.log`.

## Development

```sh
swift build && swift test
swift format --in-place --recursive Sources Tests Package.swift
CODESIGN_ID=- ./package.sh    # assemble Myapp.app, signed ad-hoc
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
