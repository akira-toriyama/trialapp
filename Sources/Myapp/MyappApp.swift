import AppKit
import CLIKit
import MyappCore

@main
enum MyappApp {
    @MainActor
    static func main() {
        let argv = Array(CommandLine.arguments.dropFirst())
        if let outcome = CLIKit.dispatch(argv, MyappCLI.grammar(version: version)) {
            CLIKit.finish(outcome)
        }

        let app = NSApplication.shared
        app.setActivationPolicy(.accessory)
        // NSApplication holds its delegate weakly.
        withExtendedLifetime(MyappDelegate()) { delegate in
            app.delegate = delegate
            app.run()
        }
    }

    /// The version that package.sh and the Homebrew formula stamp into the
    /// bundle and the binary. A binary from a plain `swift build` has none.
    static var version: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String
            ?? "(development build)"
    }
}

@MainActor
final class MyappDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ note: Notification) {
        log.line("myapp up (verbose=\(log.debugEnabled))")
    }
}
