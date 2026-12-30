import SwiftUI
import UserNotifications

struct SettingsView: View {
    @EnvironmentObject var store: Store
    @AppStorage("usdaKey") private var apiKey = ""
    @State private var time = Calendar.current.date(from: DateComponents(hour: 18)) ?? Date()
    @State private var status = ""
    @State private var importing = false
    @State private var backupStatus = ""
    var body: some View {
        Page(title: "") {
            BigTitle(text: "Settings")
            Card {
                Text("About you").font(.headline)
                TextField("Age", value: profile.age, format: .number).keyboardType(.numberPad)
                TextField("Height (cm)", value: profile.height, format: .number).keyboardType(.decimalPad)
                Picker("Sex", selection: profile.male) { Text("Male").tag(true); Text("Female").tag(false) }.pickerStyle(.segmented)
            }
            Card {
                ShareLink("Export backup", item: store.url)
                Button("Import backup (replaces current data)") { importing = true }
                Text(backupStatus).foregroundStyle(.secondary)
            }
            .fileImporter(isPresented: $importing, allowedContentTypes: [.json]) { r in
                if case .success(let file) = r { backupStatus = store.restore(file) ? "Backup restored" : "That file isn't a Lock In backup." }
            }
            Card {
                DatePicker("Plan start", selection: $store.data.start, displayedComponents: .date)
                LabeledContent("Goal weight (kg)") {
                    TextField("Add", value: $store.data.goal, format: .number).keyboardType(.decimalPad).multilineTextAlignment(.trailing)
                }
            }
            Card {
                DatePicker("Daily reminder", selection: $time, displayedComponents: .hourAndMinute)
                Button("Set reminder") { Task { await remind() } }
                Button("Turn reminder off") {
                    UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
                    status = "Reminder off"
                }
                Text(status).foregroundStyle(.secondary)
            }
            Card {
                TextField("USDA API key (optional)", text: $apiKey).autocorrectionDisabled().textInputAutocapitalization(.never)
                Link("Get a free key", destination: URL(string: "https://fdc.nal.usda.gov/api-key-signup")!)
            }
        }
    }
    var profile: Binding<Profile> {
        Binding(get: { store.data.profile ?? Profile() }, set: { store.data.profile = $0 })
    }
    func remind() async {
        let center = UNUserNotificationCenter.current()
        guard (try? await center.requestAuthorization(options: [.alert, .sound])) == true else {
            status = "Allow notifications in iPhone Settings."; return
        }
        let content = UNMutableNotificationContent()
        content.title = "Lock In"
        content.body = "Check today's plan."
        content.sound = .default
        let parts = Calendar.current.dateComponents([.hour, .minute], from: time)
        try? await center.add(UNNotificationRequest(identifier: "daily", content: content, trigger: UNCalendarNotificationTrigger(dateMatching: parts, repeats: true)))
        status = "Reminder set"
    }
}
