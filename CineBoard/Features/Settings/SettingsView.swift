import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var theme: ThemeManager
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                Section("Motyw") {
                    Picker(selection: $theme.theme) {
                        ForEach(AppTheme.allCases) { option in
                            Label(option.displayName, systemImage: option.systemImage)
                                .tag(option)
                        }
                    } label: {
                        EmptyView()
                    }
                    .pickerStyle(.inline)
                    .labelsHidden()
                    .accessibilityIdentifier("settings.themePicker")
                }

                Section("O aplikacji") {
                    LabeledContent("Wersja", value: appVersion)
                    LabeledContent("Zespół", value: "CineBoard")
                }
            }
            .navigationTitle("Ustawienia")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Gotowe") { dismiss() }
                }
            }
        }
    }

    private var appVersion: String {
        let v = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1.0"
        return v
    }
}

#Preview {
    SettingsView()
        .environmentObject(ThemeManager())
}
