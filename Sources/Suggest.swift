import Foundation

/// One engine: equipment, history, weekly volume, body data and meals all feed from here.
extension Store {
    var owned: String { UserDefaults.standard.string(forKey: "equipment") ?? "d" }
    var library: [Exercise] { Plan.builtIn + (data.custom ?? []) }
    var usable: [Exercise] { library.filter { $0.gear.allSatisfy { owned.contains($0) } } }
    func key(_ date: Date) -> String { Self.format.string(from: date) }
    var weekDates: [Date] {
        var c = Calendar.current; c.firstWeekday = 2
        let start = c.dateInterval(of: .weekOfYear, for: Date())!.start
        return (0..<7).map { c.date(byAdding: .day, value: $0, to: start)! }
    }
    /// Sets logged this calendar week for a muscle.
    func volume(_ muscle: String) -> Int {
        let names = Set(library.filter { $0.muscle == muscle }.map(\.id))
        return weekDates.compactMap { data.days[key($0)] }.flatMap { $0.sets }.filter { names.contains($0.key) }.map { $0.value.count }.reduce(0, +)
    }
    /// Owned-equipment moves first, then least recently done.
    func ranked(_ muscle: String, before: String) -> [Exercise] {
        func last(_ e: Exercise) -> String { data.days.filter { $0.key < before && !($0.value.sets[e.id] ?? []).isEmpty }.keys.max() ?? "" }
        return usable.filter { $0.muscle == muscle }.enumerated().sorted {
            (last($0.element), $0.element.gear.isEmpty ? 1 : 0, $0.offset) < (last($1.element), $1.element.gear.isEmpty ? 1 : 0, $1.offset)
        }.map(\.element)
    }
    func plan(for date: Date) -> [Exercise] {
        if let names = data.plans?[key(date)] { return names.compactMap { n in library.first { $0.id == n } } }
        let c = Calendar.current
        let weekday = c.component(.weekday, from: date)
        // History before this week, so the list stays stable while you log.
        let monday = key(weekDates[0])
        return Plan.title(weekday: weekday).focus.compactMap { m in
            let list = ranked(m, before: monday)
            return list.isEmpty ? nil : list[(weekday / 3) % min(list.count, 3)]
        }
    }
    func setPlan(_ list: [Exercise]?, for date: Date) {
        var p = data.plans ?? [:]
        p[key(date)] = list?.map(\.id)
        data.plans = p
    }
    /// Daily calories and protein. Nil until body data exists, or under 18.
    var targets: (kcal: Double, protein: Double, burn: Double, bmi: Double)? {
        guard let p = data.profile, let age = p.age, age >= 18, let h = p.height, h > 0, let w = weights.last?.kg else { return nil }
        let steps = weekDates.compactMap { data.days[key($0)]?.steps }
        let active = !steps.isEmpty && steps.reduce(0, +) / steps.count >= 8000
        let burn = (10 * w + 6.25 * h - 5 * Double(age) + (p.male ? 5 : -161)) * (active ? 1.55 : 1.4)
        let bmi = w / (h * h / 10000)
        let goal = data.goal ?? w
        let kcal = w > goal && bmi > 18.5 ? max(burn - 500, p.male ? 1500 : 1200) : burn
        return (kcal, 1.6 * min(w, max(goal, 18.5 * h * h / 10000)), burn, bmi)
    }
}
