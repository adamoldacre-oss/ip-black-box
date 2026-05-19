import Foundation

struct NetworkPreset: Codable, Identifiable {
    var id: UUID = UUID()
    var name: String
    var interface: String
    var ipAddress: String
    var subnetMask: String
    var router: String
    var dnsServers: [String]
}
