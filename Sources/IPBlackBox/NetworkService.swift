import Foundation
import AppKit

final class NetworkService {
    static let shared = NetworkService()

    private(set) var availableInterfaces: [String] = []

    init() {
        refreshInterfaces()
    }

    func refreshInterfaces() {
        let result = shell("/usr/sbin/networksetup", args: ["-listallnetworkservices"])
        availableInterfaces = result
            .components(separatedBy: "\n")
            .filter { !$0.isEmpty && !$0.hasPrefix("An asterisk") && !$0.hasPrefix("*") }
    }

    @discardableResult
    func resetToDHCP(interface: String) -> Result<Void, Error> {
        let iface = interface.replacingOccurrences(of: "'", with: "'\\''")
        let cmd = "/usr/sbin/networksetup -setdhcp '\(iface)' && /usr/sbin/networksetup -setdnsservers '\(iface)' Empty"
        let script = "do shell script \"\(cmd.replacingOccurrences(of: "\"", with: "\\\""))\" with administrator privileges"
        var error: NSDictionary?
        if let scriptObject = NSAppleScript(source: script) {
            scriptObject.executeAndReturnError(&error)
        }
        if let err = error {
            let message = err["NSAppleScriptErrorMessage"] as? String ?? "Unknown error"
            return .failure(NSError(domain: "NetworkService", code: -1, userInfo: [NSLocalizedDescriptionKey: message]))
        }
        return .success(())
    }

    @discardableResult
    func apply(_ preset: NetworkPreset) -> Result<Void, Error> {
        var commands: [String] = []

        let iface = preset.interface.replacingOccurrences(of: "'", with: "'\\''")
        commands.append("/usr/sbin/networksetup -setmanual '\(iface)' \(preset.ipAddress) \(preset.subnetMask) \(preset.router)")

        if !preset.dnsServers.isEmpty {
            let dns = preset.dnsServers.joined(separator: " ")
            commands.append("/usr/sbin/networksetup -setdnsservers '\(iface)' \(dns)")
        }

        let joined = commands.joined(separator: " && ")
        let script = "do shell script \"\(joined.replacingOccurrences(of: "\"", with: "\\\""))\" with administrator privileges"

        var error: NSDictionary?
        if let scriptObject = NSAppleScript(source: script) {
            scriptObject.executeAndReturnError(&error)
        }

        if let err = error {
            let message = err["NSAppleScriptErrorMessage"] as? String ?? "Unknown error"
            return .failure(NSError(domain: "NetworkService", code: -1, userInfo: [NSLocalizedDescriptionKey: message]))
        }
        return .success(())
    }

    private func shell(_ path: String, args: [String]) -> String {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: path)
        process.arguments = args
        let pipe = Pipe()
        process.standardOutput = pipe
        process.standardError = Pipe()
        try? process.run()
        process.waitUntilExit()
        return String(data: pipe.fileHandleForReading.readDataToEndOfFile(), encoding: .utf8) ?? ""
    }
}
