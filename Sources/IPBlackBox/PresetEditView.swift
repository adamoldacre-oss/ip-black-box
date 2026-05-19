import SwiftUI

struct PresetEditView: View {
    @Environment(PresetStore.self) private var store

    var editing: NetworkPreset?
    var onDismiss: () -> Void

    @State private var name: String = ""
    @State private var selectedInterface: String = ""
    @State private var ipAddress: String = ""
    @State private var subnetMask: String = ""
    @State private var router: String = ""
    @State private var dnsText: String = ""

    private let interfaces: [String]

    init(editing: NetworkPreset? = nil, onDismiss: @escaping () -> Void) {
        self.editing = editing
        self.onDismiss = onDismiss
        self.interfaces = NetworkService.shared.availableInterfaces
    }

    var body: some View {
        VStack(spacing: 0) {
            Form {
                Section("Preset") {
                    TextField("Name", text: $name)
                    Picker("Interface", selection: $selectedInterface) {
                        ForEach(interfaces, id: \.self) { iface in
                            Text(iface).tag(iface)
                        }
                    }
                }

                Section("Network") {
                    LabeledContent("IP Address") {
                        TextField("e.g. 192.168.1.100", text: $ipAddress)
                            .multilineTextAlignment(.trailing)
                    }
                    LabeledContent("Subnet Mask") {
                        TextField("e.g. 255.255.255.0", text: $subnetMask)
                            .multilineTextAlignment(.trailing)
                    }
                    LabeledContent("Router") {
                        TextField("e.g. 192.168.1.1", text: $router)
                            .multilineTextAlignment(.trailing)
                    }
                }

                Section("DNS Servers") {
                    TextField("Comma-separated, e.g. 8.8.8.8, 8.8.4.4", text: $dnsText)
                    Text("Leave blank to keep existing DNS settings.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .formStyle(.grouped)

            Divider()

            HStack {
                Button("Cancel") { onDismiss() }
                    .keyboardShortcut(.escape)
                Spacer()
                Button(editing == nil ? "Add Preset" : "Save") {
                    savePreset()
                }
                .buttonStyle(.borderedProminent)
                .disabled(name.isEmpty || ipAddress.isEmpty || subnetMask.isEmpty || router.isEmpty || selectedInterface.isEmpty)
                .keyboardShortcut(.return)
            }
            .padding()
        }
        .frame(minWidth: 420, minHeight: 340)
        .onAppear { populateFields() }
    }

    private func populateFields() {
        if let p = editing {
            name = p.name
            selectedInterface = p.interface
            ipAddress = p.ipAddress
            subnetMask = p.subnetMask
            router = p.router
            dnsText = p.dnsServers.joined(separator: ", ")
        } else {
            selectedInterface = interfaces.first ?? ""
        }
    }

    private func savePreset() {
        let dns = dnsText
            .components(separatedBy: ",")
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }

        if var p = editing {
            p.name = name
            p.interface = selectedInterface
            p.ipAddress = ipAddress
            p.subnetMask = subnetMask
            p.router = router
            p.dnsServers = dns
            store.update(p)
        } else {
            let preset = NetworkPreset(
                name: name,
                interface: selectedInterface,
                ipAddress: ipAddress,
                subnetMask: subnetMask,
                router: router,
                dnsServers: dns
            )
            store.add(preset)
        }
        onDismiss()
    }
}
