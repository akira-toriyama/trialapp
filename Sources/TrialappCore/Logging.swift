import LogKit

/// The process-wide logger: `/tmp/trialapp.log`. `TRIALAPP_DEBUG` in the environment
/// turns on `debug` lines and the copy on stderr.
public let log = Log(app: "trialapp")
