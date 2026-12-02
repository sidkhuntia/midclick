import SwiftUI

struct SettingsView: View {
    @ObservedObject var settings: Settings
    @ObservedObject var permissions: Permissions

    var body: some View {
        Form {
            if !permissions.accessibilityGranted {
                Section {
                    VStack(alignment: .leading, spacing: 8) {
                        Label("MidClick needs Accessibility access", systemImage: "exclamationmark.triangle.fill")
                            .foregroundStyle(.orange)
                            .font(.headline)
                        Text("macOS only lets an app send clicks once you allow it. Nothing is recorded or sent anywhere.")
                            .foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                        HStack {
                            Button("Allow…") { permissions.request() }
                            Button("Open System Settings") { permissions.openSettings() }
                        }
                    }
                    .padding(.vertical, 4)
                }
            }

            Section {
                Toggle("Enable MidClick", isOn: $settings.isEnabled)
                Toggle("Open at login", isOn: Binding(get: { settings.launchAtLogin }, set: { settings.launchAtLogin = $0 }))
            }

            Section("Ways to middle click") {
                Toggle("Tap with three fingers", isOn: $settings.threeFingerTap)
                    .disabled(!settings.isEnabled)
                Picker("Click while holding", selection: $settings.modifierClick) {
                    ForEach(ClickModifier.allCases) { Text($0.label).tag($0) }
                }
                .disabled(!settings.isEnabled)
                HStack {
                    Toggle("Keyboard shortcut", isOn: $settings.shortcutEnabled)
                    Spacer()
                    ShortcutRecorder(shortcut: $settings.shortcut).disabled(!settings.shortcutEnabled)
                }
                .disabled(!settings.isEnabled)
            }

            Section {
                Text("If a three-finger tap shows a dictionary popup instead, turn off System Settings → Trackpad → Look up & data detectors, or set it to Force Click.")
                    .font(.callout)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .formStyle(.grouped)
        .frame(width: 460)
        .fixedSize(horizontal: false, vertical: true)
    }
}
