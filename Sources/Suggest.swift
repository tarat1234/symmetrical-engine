import Foundation

extension Store {
    var owned: String { UserDefaults.standard.string(forKey: "gear") ?? "dc" }
    var library: [Exercise] { Plan.builtIn + (data.custom ?? []) }
    var usable: [Exercise] { library.filter { $0.gear.allSatisfy { owned.contains($0) } } }

    /// Last day before today that this move was logged ("" if never).
    private func lastUsed(_ e: Exercise) -> String {
        data.days.filter { $0.key < key && !($0.value.sets[e.id] ?? []).isEmpty }.keys.max() ?? ""
    }
    /// Same muscle, gear you own. Least recently done first, then same movement.
    func replacements(for e: Exercise, in plan: [Exercise]) -> [Exercise] {
        usable.filter { $0.muscle == e.muscle && !plan.contains($0) && $0.id != e.id }
            .sorted { (lastUsed($0), $0.art == e.art ? 0 : 1) < (lastUsed($1), $1.art == e.art ? 0 : 1) }
    }
    var plan: [Exercise] {
        if let names = data.plans?[key] { return names.compactMap { n in library.first { $0.id == n } } }
        let day = Plan.title(weekday: Calendar.current.component(.weekday, from: Date()))
        return day.focus.compactMap { m in
            let all = usable.filter { $0.muscle == m }
            // Keep a move for a week so progression has something to build on.
            guard !all.isEmpty else { return nil }
            let loaded = all.filter { !$0.gear.isEmpty }
            let pool = loaded.isEmpty ? all : loaded
            let turn = Calendar.current.component(.weekday, from: Date()) / 3
            return pool[(turn + (week - 1) / 4) % pool.count]
        }
    }
    func setPlan(_ list: [Exercise]?) {
        var p = data.plans ?? [:]
        p[key] = list?.map(\.id)
        data.plans = p
    }
}
