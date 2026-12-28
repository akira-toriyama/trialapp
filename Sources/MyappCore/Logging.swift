import LogKit

/// The process-wide logger: `/tmp/myapp.log`. `MYAPP_DEBUG` in the environment
/// turns on `debug` lines and the copy on stderr.
public let log = Log(app: "myapp")
