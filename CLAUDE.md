# CLAUDE.md — swift-template

akira-toriyama の新しい Swift の macOS アプリの repo を作るためのテンプレート。中身は、仮の名前 `Myapp` の空のアプリ。
この repo 自身は release を出さない。

## ビルドとテスト

commit の前に、`swift build`・`swift test`・`CODESIGN_ID=- ./package.sh` を手元で通す。どの toolchain で動くかは、hub の
[docs/swift-toolchain.md](https://github.com/akira-toriyama/.github/blob/main/docs/swift-toolchain.md) にある。

Swift のファイルを変えたら、`swift format --in-place --recursive Sources Tests Package.swift` を Bash のサンドボックスの
外で実行する。中では保存に失敗する。CI の `swift-format` が、`Sources` と `Tests` を `--strict` で検査する。

`template/init.sh` は、動かした場所の checkout を書き換える。手元で試すときは、一時フォルダに `git clone` した写しで
動かす。`template.yml` の `copy` が、同じことを pull request ごとに確かめる。

## 守ること

- **仮の名前は `Myapp`・`myapp`・`MYAPP` の 3 つの綴りだけで書く。** `template/init.sh` が、この 3 つを置き換える。
- **説明の仮の文は `Empty macOS app that does nothing yet`。** `Package.swift`・`MyappCLI.swift`・formula の `desc`・
  `template/app/README.md` に、1 字も変えず、1 行で書く。`init.sh` が文を丸ごと置き換えるため。test には、この文の一部も
  書かない。
- **テンプレートだけのものは、`template/` と `.github/workflows/template.yml` に置く。** `init.sh` がこの 2 つを消す。
  ほかの場所に `swift-template` か `template/` と書くと、`init.sh` が止まる。例外は、`init.sh` が書き換える
  `README.md`・`CLAUDE.md` と、消す `release.yml` の `if:` の行（すぐ上のコメントも一緒に消える）。
- **新しいアプリの `README.md` と `CLAUDE.md` は、`template/app/` にある。** root の 2 つは、このテンプレートのもの。
- **最小に保つ。** 設定ファイル、file の監視、daemon の操作、LaunchAgent のように、一部のアプリにしか要らないものは
  入れない。要るアプリが、[sill](https://github.com/akira-toriyama/sill) の部品から足す。
- **hub の fleet-sync が配るファイルは、ここで直さない。** 次の実行で上書きされる。一覧は
  [fleet-sync.yml](https://github.com/akira-toriyama/.github/blob/main/.github/workflows/fleet-sync.yml) の `MANIFEST=` の
  行にあり、ほかに `.github/dependabot.yml` も配る。

文書は、fleet の
[doc-consistency policy](https://github.com/akira-toriyama/.github/blob/main/docs/doc-consistency-policy.md) に従う。
