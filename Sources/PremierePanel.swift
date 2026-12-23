// mREVIEW — installation du panneau Premiere Pro livré avec l'appli (Resources/Integrations/mREVIEW-Premiere.ccx).
import AppKit

enum PremierePanel {
    enum Result { case installed, opened, failed }

    static var package: URL? {
        guard let u = Bundle.main.resourceURL?.appendingPathComponent("Integrations/mREVIEW-Premiere.ccx"), FileManager.default.fileExists(atPath: u.path) else { return nil }
        return u
    }
    static var premiereInstalled: Bool {
        ((try? FileManager.default.contentsOfDirectory(atPath: "/Applications")) ?? []).contains { $0.hasPrefix("Adobe Premiere Pro") }
    }

    /// Installe sans fenêtre par l'outil d'Adobe ; à défaut, ouvre le fichier pour Creative Cloud. `done` est appelé sur le fil principal.
    static func install(_ done: @escaping (Result) -> Void) {
        guard let package else { return done(.failed) }
        let agent = URL(fileURLWithPath: "/Library/Application Support/Adobe/Adobe Desktop Common/RemoteComponents/UPI/UnifiedPluginInstallerAgent/UnifiedPluginInstallerAgent.app/Contents/MacOS/UnifiedPluginInstallerAgent")
        DispatchQueue.global(qos: .userInitiated).async {
            let process = Process(), pipe = Pipe()
            process.executableURL = agent
            process.arguments = ["--install", package.path]
            process.standardOutput = pipe; process.standardError = pipe
            var ok = false
            if (try? process.run()) != nil {
                let output = String(decoding: pipe.fileHandleForReading.readDataToEndOfFile(), as: UTF8.self)
                process.waitUntilExit()
                ok = process.terminationStatus == 0 && output.contains("Installation Successful")
            }
            DispatchQueue.main.async { done(ok ? .installed : NSWorkspace.shared.open(package) ? .opened : .failed) }
        }
    }
}
