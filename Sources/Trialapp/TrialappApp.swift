import AppKit
import CLIKit
import TrialappCore

@main
enum TrialappApp {
    @MainActor
    static func main() {
        let argv = Array(CommandLine.arguments.dropFirst())
        if let outcome = CLIKit.dispatch(argv, TrialappCLI.grammar(version: version)) {
            CLIKit.finish(outcome)
        }

        let app = NSApplication.shared
        app.setActivationPolicy(.accessory)
        // NSApplication holds its delegate weakly.
        withExtendedLifetime(TrialappDelegate()) { delegate in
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
final class TrialappDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ note: Notification) {
        log.line("trialapp up (verbose=\(log.debugEnabled))")
    }
}
