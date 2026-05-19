import SwiftUI

struct ContentView: View {
    @Environment(PresetStore.self) private var store

    @State private var showingAdd = false
    @State private var editingPreset: NetworkPreset? = nil
    @State private var applyStatus: ApplyStatus? = nil

    var body: some View {
        VStack(spacing: 0) {
            if store.presets.isEmpty {
                emptyState
            } else {
                presetList
            }

            if let status = applyStatus {
                statusBanner(status)
            }
        }
        .toolbar {
            ToolbarItem(placement: .automatic) {
                Button {
                    showingAdd = true
                } label: {
                    Label("Add Preset", systemImage: "plus")
                }
            }
        }
        .sheet(isPresented: $showingAdd) {
            PresetEditView { showingAdd = false }
                .environment(store)
        }
        .sheet(item: $editingPreset) { preset in
            PresetEditView(editing: preset) { editingPreset = nil }
                .environment(store)
        }
        .frame(minWidth: 520, minHeight: 300)
    }

    private var emptyState: some View {
        VStack(spacing: 12) {
            Image(systemName: "network")
                .font(.system(size: 48))
                .foregroundStyle(.secondary)
            Text("No Presets")
                .font(.title2.bold())
            Text("Click + to add your first network configuration preset.")
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            Button("Add Preset") { showingAdd = true }
                .buttonStyle(.borderedProminent)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding()
    }

    private var presetList: some View {
        List {
            ForEach(store.presets) { preset in
                PresetRow(preset: preset) {
                    applyPreset(preset)
                } onDHCP: {
                    resetToDHCP(preset)
                }
                .contextMenu {
                    Button("Edit") { editingPreset = preset }
                    Divider()
                    Button("Delete", role: .destructive) { store.delete(preset) }
                }
            }
            .onDelete { store.delete(at: $0) }
        }
        .listStyle(.inset)
    }

    private func statusBanner(_ status: ApplyStatus) -> some View {
        HStack(spacing: 8) {
            Image(systemName: status.isSuccess ? "checkmark.circle.fill" : "xmark.circle.fill")
                .foregroundStyle(status.isSuccess ? .green : .red)
            Text(status.message)
                .font(.callout)
            Spacer()
            Button("Dismiss") { applyStatus = nil }
                .buttonStyle(.plain)
                .font(.callout)
        }
        .padding(.horizontal)
        .padding(.vertical, 8)
        .background(status.isSuccess ? Color.green.opacity(0.12) : Color.red.opacity(0.12))
    }

    private func resetToDHCP(_ preset: NetworkPreset) {
        let result = NetworkService.shared.resetToDHCP(interface: preset.interface)
        switch result {
        case .success:
            applyStatus = ApplyStatus(message: "\(preset.interface) reset to DHCP.", isSuccess: true)
        case .failure(let error):
            applyStatus = ApplyStatus(message: error.localizedDescription, isSuccess: false)
        }
        let msg = applyStatus?.message
        DispatchQueue.main.asyncAfter(deadline: .now() + 5) {
            if applyStatus?.message == msg { applyStatus = nil }
        }
    }

    private func applyPreset(_ preset: NetworkPreset) {
        let result = NetworkService.shared.apply(preset)
        switch result {
        case .success:
            applyStatus = ApplyStatus(message: "'\(preset.name)' applied successfully.", isSuccess: true)
        case .failure(let error):
            applyStatus = ApplyStatus(message: error.localizedDescription, isSuccess: false)
        }
        let msg = applyStatus?.message
        DispatchQueue.main.asyncAfter(deadline: .now() + 5) {
            if applyStatus?.message == msg { applyStatus = nil }
        }
    }
}

struct PresetRow: View {
    let preset: NetworkPreset
    let onApply: () -> Void
    let onDHCP: () -> Void

    var body: some View {
        HStack(alignment: .center, spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Text(preset.name)
                        .font(.headline)
                    Text(preset.interface)
                        .font(.caption)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Color.accentColor.opacity(0.15))
                        .foregroundStyle(Color.accentColor)
                        .clipShape(Capsule())
                }
                HStack(spacing: 16) {
                    label("IP", preset.ipAddress)
                    label("Mask", preset.subnetMask)
                    label("Router", preset.router)
                    if !preset.dnsServers.isEmpty {
                        label("DNS", preset.dnsServers.prefix(2).joined(separator: ", "))
                    }
                }
            }
            Spacer()
            Button("DHCP") { onDHCP() }
                .buttonStyle(.bordered)
                .controlSize(.regular)
                .foregroundStyle(.secondary)
                .help("Reset \(preset.interface) to automatic DHCP")
            Button("Apply") { onApply() }
                .buttonStyle(.bordered)
                .controlSize(.regular)
        }
        .padding(.vertical, 4)
    }

    private func label(_ title: String, _ value: String) -> some View {
        HStack(spacing: 3) {
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(value)
                .font(.caption.monospaced())
        }
    }
}

struct ApplyStatus {
    let message: String
    let isSuccess: Bool
}
