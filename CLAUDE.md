# CLAUDE.md — trialapp

trialapp は macOS のアプリ。何をするかと使い方は [README.md](README.md) にある。task は furrow の board
（private の [akira-toriyama/projects](https://github.com/akira-toriyama/projects)）にあり、GitHub の issue は使わない。

## ビルドとテスト

commit の前に、`swift build`・`swift test`・`CODESIGN_ID=- ./package.sh` を手元で通す。どの toolchain で動くかは、hub の
[docs/swift-toolchain.md](https://github.com/akira-toriyama/.github/blob/main/docs/swift-toolchain.md) にある。

Swift のファイルを変えたら、`swift format --in-place --recursive Sources Tests Package.swift` を Bash のサンドボックスの
外で実行する。中では保存に失敗する。CI の `swift-format` が、`Sources` と `Tests` を `--strict` で検査する。

## 配置

target の分け方の正本は [Package.swift](Package.swift) の冒頭のコメント。`TrialappCore` は AppKit を import せず、test は
ここを確かめる。AppKit に触るものだけを `Trialapp` に置く。

コマンドラインは、sill の `CLIKit` の表 1 つ
（[Sources/TrialappCore/TrialappCLI.swift](Sources/TrialappCore/TrialappCLI.swift)）。新しい command は表に足し、argv を手で parse
しない。

## 守ること

- **共有ライブラリの [sill](https://github.com/akira-toriyama/sill) にあるものを、ここで作り直さない。** 足りなければ、
  sill を拡張する。
- **hub の fleet-sync が配るファイルは、ここで直さない。** 次の実行で上書きされる。一覧は
  [fleet-sync.yml](https://github.com/akira-toriyama/.github/blob/main/.github/workflows/fleet-sync.yml) の `MANIFEST=` の
  行にあり、ほかに `.github/dependabot.yml` も配る。
- commit の規約は [CONTRIBUTING.md](https://github.com/akira-toriyama/.github/blob/main/CONTRIBUTING.md) と `glyph.toml`。
  push の前に `glyph lint --range origin/main..HEAD` をかける。

文書は、fleet の
[doc-consistency policy](https://github.com/akira-toriyama/.github/blob/main/docs/doc-consistency-policy.md) に従う。
