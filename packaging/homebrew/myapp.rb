# The source of this formula is packaging/homebrew/myapp.rb in
# akira-toriyama/myapp. Edit that file, not Formula/myapp.rb in
# akira-toriyama/homebrew-tap. At every published release of myapp, the
# update-tap workflow copies the file from the release tag over the tap's
# formula and fills in `url` and `sha256`, which hold placeholders in the
# source. The workflow refuses to overwrite an edit made in the tap unless the
# file at the release tag holds the same edit.
class Myapp < Formula
  desc "Empty macOS app that does nothing yet"
  homepage "https://github.com/akira-toriyama/myapp"
  url "https://github.com/akira-toriyama/myapp/archive/refs/tags/v0.0.0.tar.gz"
  sha256 "0000000000000000000000000000000000000000000000000000000000000000"
  license "MIT"
  head "https://github.com/akira-toriyama/myapp.git", branch: "main"

  # The floor in Package.swift. On an older macOS the formula would only fail
  # later, inside `swift build`. The build needs no Xcode: CommandLineTools has
  # the Swift 6 toolchain.
  depends_on macos: :tahoe

  def install
    # A plist that holds only the version, for the linker to put into the
    # binary. Started through a symlink, myapp does not find Myapp.app, and
    # Bundle.main reads this plist.
    system "/usr/libexec/PlistBuddy", "-c",
           "Add :CFBundleShortVersionString string #{version}", buildpath/"version.plist"

    # --disable-sandbox lets SwiftPM fetch sill and its dependencies from GitHub
    # and write its cache under brew's restricted home.
    system "swift", "build", "--disable-sandbox", "-c", "release",
           "-Xlinker", "-sectcreate", "-Xlinker", "__TEXT",
           "-Xlinker", "__info_plist", "-Xlinker", buildpath/"version.plist"

    app = prefix/"Myapp.app"
    (app/"Contents/MacOS").mkpath
    (app/"Contents/Resources").mkpath
    cp "Info.plist", app/"Contents/Info.plist"
    cp ".build/release/myapp", app/"Contents/MacOS/myapp"

    # Info.plist's CFBundleIconFile = AppIcon.
    cp "AppIcon.icns", app/"Contents/Resources/AppIcon.icns" if File.exist?("AppIcon.icns")

    # Stamp the release version, as package.sh does from the git tag: a
    # tarball has no tag, and the committed Info.plist value is only a
    # fallback.
    system "/usr/libexec/PlistBuddy", "-c",
           "Set :CFBundleShortVersionString #{version}", app/"Contents/Info.plist"

    # Ad-hoc: an install cannot reach the login keychain, so it cannot use
    # the identity that setup-signing-cert.sh creates.
    system "codesign", "--force", "--sign", "-", app
  end

  def caveats
    <<~EOS
      Launch:
        open #{opt_prefix}/Myapp.app

      macOS quarantines the Myapp.zip of a GitHub release, which is ad-hoc
      signed. If you use it instead, run this after unzipping into /Applications:
        xattr -dr com.apple.quarantine /Applications/Myapp.app
    EOS
  end

  test do
    # Started inside Myapp.app, myapp prints the version in the bundle's
    # Info.plist. Started through a symlink, it prints the version in the
    # binary's own plist; install makes no link under bin/, so the test makes
    # one. --version exits before the app starts.
    myapp = prefix/"Myapp.app/Contents/MacOS/myapp"
    assert_equal "myapp #{version}\n", shell_output("#{myapp} --version")
    ln_s myapp, testpath/"myapp"
    assert_equal "myapp #{version}\n", shell_output("#{testpath}/myapp --version")
  end
end
