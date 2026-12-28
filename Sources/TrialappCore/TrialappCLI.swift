import CLIKit
import Foundation

/// trialapp's command line. CLIKit derives argument parsing, help, `--version`
/// and every usage error from this one table (sill `docs/clikit.md`).
///
/// It is in TrialappCore, not in the executable, so that a test can dispatch it
/// without starting the app. The version is a parameter because the executable
/// reads it from the bundle it runs in.
public enum TrialappCLI {

    public static func grammar(version: String) -> CLIKit.Grammar {
        CLIKit.Grammar(
            tool: "trialapp", version: version,
            summary: "Trial of the template that is archived after its first release",
            bare: "run the app",
            // CLIKit refuses a grammar without a command (sill v14.0.0).
            domains: [
                CLIKit.Domain(
                    "log", "the log file (never starts the app)",
                    verbs: [
                        CLIKit.Verb("--folder", "print the folder of the log file") { _ in
                            .ok((log.path as NSString).deletingLastPathComponent)
                        },
                        CLIKit.Verb("--path", "print the path of the log file", run: logPath)
                    ])
            ],
            footer: """
                ENVIRONMENT
                  TRIALAPP_DEBUG   when set, log debug lines too, and copy the log to stderr

                DOCS
                  https://github.com/akira-toriyama/trialapp
                """)
    }

    @MainActor
    static func logPath(_: CLIKit.Invocation) -> CLIKit.Outcome {
        .ok(log.path)
    }
}
