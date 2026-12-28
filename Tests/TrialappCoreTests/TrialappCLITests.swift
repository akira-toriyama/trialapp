import CLIKit
import Testing
@testable import TrialappCore

/// Every route of trialapp's command line, dispatched without starting the app.
/// The wording of usage errors and the layout of help are CLIKit's, and sill
/// tests them.
@Suite @MainActor struct TrialappCLITests {

    private func run(_ argv: [String]) -> CLIKit.Outcome? {
        CLIKit.dispatch(argv, TrialappCLI.grammar(version: "9.9.9"))
    }

    @Test func noArgumentRunsTheApp() {
        #expect(run([]) == nil)
    }

    @Test(arguments: [["--version"], ["-V"]])
    func versionIsOneLine(_ argv: [String]) throws {
        let out = try #require(run(argv))
        #expect(out.exitCode == 0)
        #expect(out.stdout == "trialapp 9.9.9\n")
        #expect(out.stderr == "")
    }

    @Test(arguments: [["--help"], ["-h"]])
    func helpListsTheCommand(_ argv: [String]) throws {
        let out = try #require(run(argv))
        #expect(out.exitCode == 0)
        #expect(out.stdout.contains("trialapp log --path"))
    }

    @Test func logPathNamesTheFile() throws {
        let out = try #require(run(["log", "--path"]))
        #expect(out.exitCode == 0)
        #expect(out.stdout == "/tmp/trialapp.log\n")
    }

    @Test func logFolderHoldsTheFile() throws {
        let out = try #require(run(["log", "--folder"]))
        #expect(out.exitCode == 0)
        #expect(out.stdout == "/tmp\n")
    }

    @Test(arguments: [
        ["--debug"], ["start"], ["log"], ["log", "--path", "--json"], ["--version", "log"]
    ])
    func anyOtherArgumentExits2(_ argv: [String]) throws {
        let out = try #require(run(argv))
        #expect(out.exitCode == 2)
        #expect(out.stdout == "")
        #expect(out.stderr.hasPrefix("trialapp: "))
    }
}
