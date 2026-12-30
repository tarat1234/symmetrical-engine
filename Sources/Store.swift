import Foundation

struct SetLog: Codable { var reps: Int; var kg: Double }
struct Meal: Codable { var slot: String; var name: String; var grams: Double; var kcal: Double; var protein: Double }
struct Day: Codable {
    var weight: Double?
    var steps: Int?
    var done = false
    var meals: [Meal]?
    var sets: [String: [SetLog]] = [:]
}
struct Profile: Codable { var age: Int?; var height: Double?; var male = true }
struct SavedFood: Codable, Hashable { var name: String; var kcal: String; var protein: String }
struct AppData: Codable {
    var profile: Profile?
    var saved: [SavedFood]?
    var swaps: [String: String]?
    var custom: [Exercise]?
    var plans: [String: [String]]?
    var start = Date()
    var goal: Double?
    var days: [String: Day] = [:]
}

final class Store: ObservableObject {
    @Published var data = AppData() { didSet { save() } }
    let url = URL.documentsDirectory.appending(path: "lockin.json")

    func restore(_ file: URL) -> Bool {
        let access = file.startAccessingSecurityScopedResource()
        defer { if access { file.stopAccessingSecurityScopedResource() } }
        guard let raw = try? Data(contentsOf: file), let d = try? JSONDecoder().decode(AppData.self, from: raw) else { return false }
        try? JSONEncoder().encode(data).write(to: url.appendingPathExtension("before-import"))
        data = d
        return true
    }
    init() {
        guard let raw = try? Data(contentsOf: url) else { return }
        if let saved = try? JSONDecoder().decode(AppData.self, from: raw) { data = saved }
        else { try? raw.write(to: url.appendingPathExtension("backup")) }
    }
    private func save() { try? JSONEncoder().encode(data).write(to: url, options: .atomic) }

    static let format: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.dateFormat = "yyyy-MM-dd"
        return f
    }()
    var key: String { Self.format.string(from: Date()) }
    var today: Day {
        get { data.days[key] ?? Day() }
        set { data.days[key] = newValue }
    }
    var week: Int {
        let c = Calendar.current
        let n = c.dateComponents([.day], from: c.startOfDay(for: data.start), to: c.startOfDay(for: Date())).day ?? 0
        return max(0, n) / 7 + 1
    }
    var weights: [(date: Date, kg: Double)] {
        data.days.compactMap { k, d in
            guard let w = d.weight, let date = Self.format.date(from: k) else { return nil }
            return (date, w)
        }.sorted { $0.date < $1.date }
    }
    func last(_ move: String) -> [SetLog]? {
        data.days.filter { $0.key < key && $0.value.sets[move] != nil }.max { $0.key < $1.key }?.value.sets[move]
    }
    var doneCount: Int { data.days.values.filter(\.done).count }
}
