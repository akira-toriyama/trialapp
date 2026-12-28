# swift-template

> The template for a new akira-toriyama repository that holds a macOS app in Swift.

It holds a complete app that does nothing yet, under the placeholder name Myapp:
an agent (`LSUIElement`) with no Dock icon and no window, which writes one line
to `/tmp/myapp.log` when it starts. It builds, passes its tests and runs in CI as
it is. This repository releases nothing: its `release.yml` skips the job here.

## Make a new app

The steps are for an app called Foo. The repository, the executable and the
formula take the name in lower case.

1. Create the repository. Its first CI runs pass, and they draft no release.

   ```sh
   gh repo create akira-toriyama/foo --public --template akira-toriyama/swift-template --clone
   cd foo
   ```

2. Put the name and the description in, and push. The script writes the
   description into the README, the help, the formula and `Package.swift`. It
   stops when this template's own check is red or old. In that case, repair the
   template first.

   ```sh
   ./template/init.sh Foo "Draws a ring around the active window"
   swift build && swift test
   git commit -m ':tada:(app)= start foo from the template'
   git push
   ```

3. Add the repository to
   [`repos.toml`](https://github.com/akira-toriyama/.github/blob/main/repos.toml)
   with a pull request to `.github`. The merge starts the run that sets the
   repository's basic settings. Then start the run that brings the standard files
   and the secrets:

   ```toml
   [repos.foo]
   immutable-releases = true
   ```

   ```sh
   gh workflow run fleet-sync.yml -R akira-toriyama/.github -f only-repo=foo -f dry-run=false
   ```

4. Make the settings that no run makes. The script is in a checkout of `.github`,
   and
   [Recommended repo settings](https://github.com/akira-toriyama/.github/blob/main/docs/repo-settings.md)
   says what each flag sets.

   ```sh
   ONLY=foo APPLY=1 WITH_PROTECTION=1 WITH_TOKEN_FLIP=1 WITH_IMMUTABLE=1 ./scripts/apply-repo-settings.sh
   gh repo edit akira-toriyama/foo --enable-merge-commit=false --enable-rebase-merge=false
   ```

5. Create the repository's reserved epics on the task board:

   ```sh
   projects epic provision -r akira-toriyama/foo
   ```

6. Write the app. Replace the `foo log` command in `FooCLI.swift` with the app's
   own commands. It is there because CLIKit refuses a command line without one.

7. Publish the first release as
   [Releasing a family app](https://github.com/akira-toriyama/.github/blob/main/docs/app-release.md)
   says. The tap does not know the app yet, so skip that page's checks of the tap.

8. Add the formula to the tap: copy `packaging/homebrew/foo.rb` to `Formula/foo.rb`
   in [homebrew-tap](https://github.com/akira-toriyama/homebrew-tap), fill in `url`
   and `sha256` for the released tag, and open a pull request there. After its
   merge, move `packaging/homebrew/update-tap.yml` to `.github/workflows/`, and
   run the command of step 3 again, which brings the key for writing to the tap.
   From the second release on, that workflow updates the tap.

For a library, delete what only an app needs, between steps 2 and 3: `app.vars`,
`Info.plist`, `AppIcon.icns`, `package.sh`, `stop.sh`, `setup-signing-cert.sh`,
`run.sh`, `packaging/`, the step of `build.yml` that runs `package.sh`, and in
`release.yml` the input `app` and the install notes.

## Development

```sh
swift build && swift test
swift format --in-place --recursive Sources Tests Package.swift
CODESIGN_ID=- ./package.sh    # assemble Myapp.app, signed ad-hoc
./run.sh                      # the same, then start it with debug logging on
./stop.sh                     # stop every running instance
./template/drift.sh           # compare the template with the apps in use
```

[Swift toolchain](https://github.com/akira-toriyama/.github/blob/main/docs/swift-toolchain.md)
says which toolchains the package must build on, and what to do when
`swift test` finds no `XCTest`.

## How it is kept working

[`template.yml`](.github/workflows/template.yml) makes a new app out of this
repository and builds, packages and installs it, on every pull request and once a
week. On `main` it also runs the release without writing anything, and compares
the template with the apps in use.

- **A red run** is mailed by GitHub, and it stops `init.sh`. The repair is a pull
  request here.
- **A red `drift`** lists lines that every app has and the template does not, or
  that the template has and no app does. Make the template follow the apps.
- **The weekly run depends on fleet-sync.** GitHub stops the schedule of a public
  repository that has had no activity for
  [60 days](https://docs.github.com/en/actions/reference/workflows-and-actions/events-that-trigger-workflows#schedule).
  The commits of fleet-sync are what keeps this one going, so do not take this
  repository out of it (`skip-fleet-sync` in `repos.toml`). If the schedule stops
  all the same, `init.sh` stops after 14 days without a run.

## License

[MIT](LICENSE)
