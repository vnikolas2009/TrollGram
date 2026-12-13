import Foundation
import ZipArchive

/// Thin Swift wrapper around the embedded CPython 3.11 interpreter.
///
/// `Python.framework` is not linked at build time: the release workflow copies it into the app's
/// `Frameworks/` and it is opened here with `dlopen`. A build without it runs in stub mode
/// (`isAvailable` is false).
///
/// Only `Py_Initialize` and `PyRun_SimpleString` are used. All plugin logic is Python
/// (`stdlib/trollgram_host.py`): Swift writes one JSON request to a file per call and reads one JSON
/// result from another file, which keeps the native side free of `PyObject` plumbing.
///
/// Threading: CPython is initialised on the main thread, which then owns the GIL. Every call into the
/// interpreter must therefore happen on the main thread; `call(_:)` refuses to run anywhere else.
final class EmbeddedPython {
    static let shared = EmbeddedPython()

    private typealias InitializeFunction = @convention(c) () -> Void
    private typealias RunFunction = @convention(c) (UnsafePointer<CChar>, UnsafeMutableRawPointer?) -> Int32

    private var isStarted = false
    private var hasFailed = false
    private var requestPath = ""
    private var resultPath = ""
    private var runFunction: RunFunction?

    private init() {}

    private var libraryPath: String {
        return (Bundle.main.privateFrameworksPath ?? "") + "/Python.framework/Python"
    }

    var isAvailable: Bool {
        return FileManager.default.fileExists(atPath: self.libraryPath)
    }

    /// Starts CPython with `PYTHONHOME` pointing at the extracted stdlib. Safe to call repeatedly.
    func start(dataDirectory: String) -> Bool {
        if self.isStarted {
            return true
        }
        if self.hasFailed || !Thread.isMainThread || !self.isAvailable {
            return false
        }
        guard let library = dlopen(self.libraryPath, RTLD_NOW | RTLD_GLOBAL),
              let initializeSymbol = dlsym(library, "Py_Initialize"),
              let runSymbol = dlsym(library, "PyRun_SimpleStringFlags") else {
            let reason = dlerror().map { String(cString: $0) } ?? "unknown error"
            NSLog("[TrollGram] Failed to load Python.framework: \(reason)")
            self.hasFailed = true
            return false
        }
        let initialize = unsafeBitCast(initializeSymbol, to: InitializeFunction.self)
        self.runFunction = unsafeBitCast(runSymbol, to: RunFunction.self)
        guard let resources = Bundle.main.resourcePath else {
            self.hasFailed = true
            return false
        }
        guard let home = self.prepareStdlib(resources: resources) else {
            NSLog("[TrollGram] Python stdlib is unavailable")
            self.hasFailed = true
            return false
        }
        let stdlib = home + "/lib/python3.11"
        // Plugin files are loaded by path (never put on `sys.path`), so a plugin named like a stdlib
        // module cannot shadow it. `home` holds the bundled SDK (`base_plugin`, `trollgram_host`, ...).
        setenv("PYTHONHOME", home, 1)
        // Compiled extension modules (`math`, `binascii`, ...) are Mach-O files, so they have to be
        // signed with the app and cannot come out of the zip.
        let dynload = (Bundle.main.privateFrameworksPath ?? "") + "/python-dynload"
        setenv("PYTHONPATH", home + ":" + stdlib + ":" + dynload, 1)
        setenv("TROLLGRAM_DATA_DIR", dataDirectory, 1)
        setenv("PYTHONDONTWRITEBYTECODE", "1", 1)

        initialize()

        if !self.run("import encodings, os, sys, json, trollgram_host") {
            NSLog("[TrollGram] Python bootstrap failed")
            self.hasFailed = true
            return false
        }
        self.requestPath = dataDirectory + "/.call_request.json"
        self.resultPath = dataDirectory + "/.call_result.json"
        self.isStarted = true
        return true
    }

    /// Extracts `python.zip` from the app bundle and returns the root `PYTHONHOME` expects
    /// (`lib/python3.11` lives directly inside it). The archive is extracted again whenever a different
    /// build is installed, so SDK updates are picked up.
    private func prepareStdlib(resources: String) -> String? {
        let fileManager = FileManager.default
        let support = (NSSearchPathForDirectoriesInDomains(.applicationSupportDirectory, .userDomainMask, true).first ?? NSTemporaryDirectory()) + "/TrollGram"
        let home = support + "/python"
        guard let archive = Bundle.main.path(forResource: "python", ofType: "zip") else {
            NSLog("[TrollGram] python.zip is not bundled (looked in \(resources))")
            return nil
        }

        let archiveSize = ((try? fileManager.attributesOfItem(atPath: archive))?[.size] as? NSNumber)?.int64Value ?? 0
        let info = Bundle.main.infoDictionary
        let version = (info?["CFBundleShortVersionString"] as? String ?? "") + "/" + (info?["CFBundleVersion"] as? String ?? "")
        let stamp = "\(archiveSize)|\(version)"
        let stampPath = home + "/.bundle-stamp"
        let installedStamp = try? String(contentsOfFile: stampPath, encoding: .utf8)
        if installedStamp == stamp && fileManager.fileExists(atPath: home + "/lib/python3.11/os.py") {
            return home
        }

        do {
            try fileManager.createDirectory(atPath: support, withIntermediateDirectories: true)
            try? fileManager.removeItem(atPath: home)
            guard SSZipArchive.unzipFile(atPath: archive, toDestination: home) else {
                NSLog("[TrollGram] Failed to extract python.zip")
                return nil
            }
            try stamp.write(toFile: stampPath, atomically: true, encoding: .utf8)
        } catch {
            NSLog("[TrollGram] Failed to prepare python stdlib: \(error)")
            return nil
        }
        return fileManager.fileExists(atPath: home + "/lib/python3.11/os.py") ? home : nil
    }

    /// Executes a Python snippet. Python prints the traceback of a failure to stderr itself.
    private func run(_ code: String) -> Bool {
        guard let runFunction = self.runFunction else {
            return false
        }
        return code.withCString { runFunction($0, nil) } == 0
    }

    private func literal(_ path: String) -> String {
        return "'" + path.replacingOccurrences(of: "\\", with: "\\\\").replacingOccurrences(of: "'", with: "\\'") + "'"
    }

    /// Sends `request` to `trollgram_host.call_file` and returns its JSON result, or `nil` when the interpreter
    /// is not running, the call is not on the main thread, or Python could not produce a result.
    func call(_ request: [String: Any]) -> [String: Any]? {
        guard self.isStarted, Thread.isMainThread else {
            return nil
        }
        guard JSONSerialization.isValidJSONObject(request),
              let data = try? JSONSerialization.data(withJSONObject: request, options: []),
              (try? data.write(to: URL(fileURLWithPath: self.requestPath), options: [.atomic])) != nil else {
            return nil
        }
        try? FileManager.default.removeItem(atPath: self.resultPath)
        let code = "import trollgram_host\ntrollgram_host.call_file(\(self.literal(self.requestPath)), \(self.literal(self.resultPath)))"
        if !self.run(code) {
            NSLog("[TrollGram] Python call failed")
            return nil
        }
        guard let raw = FileManager.default.contents(atPath: self.resultPath),
              let object = try? JSONSerialization.jsonObject(with: raw, options: []),
              let result = object as? [String: Any] else {
            return nil
        }
        return result
    }
}
