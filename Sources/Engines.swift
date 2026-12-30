import Foundation

/// Double progression: build reps first, then add weight.
enum ProgressionEngine {
    static func next(for move: Exercise, last: [SetLog]?) -> (reps: Int, kg: Double, why: String) {
        guard let last, let low = last.map(\.reps).min(), let kg = last.map(\.kg).max() else {
            return (move.reps, 0, "First time. Start light and learn the form.")
        }
        let step = move.timed ? 5 : 1
        let top = move.reps + (move.timed ? 20 : 3)
        if low >= top {
            if kg > 0 && !move.timed { return (move.reps, kg + (move.gear.contains("b") ? 2.5 : 1), "You filled the range. Go up to the next weight.") }
            return (top, kg, "You filled the range. Slow each rep down or swap to a harder version.")
        }
        if low >= move.reps { return (low + step, kg, "Add a little to last time.") }
        if low < move.reps - 3 * step && kg > 1 { return (move.reps, kg - 1, "That was heavy. Drop the weight and keep form clean.") }
        return (move.reps, kg, "Repeat this and hit the target on every set.")
    }
}

/// Least-squares line through the last 28 days of weigh-ins.
enum TrendEngine {
    static func summary(_ all: [(date: Date, kg: Double)], goal: Double?) -> String {
        let recent = all.filter { $0.date > Date().addingTimeInterval(-28 * 86400) }
        guard recent.count >= 5, let first = recent.first, let last = recent.last,
              last.date.timeIntervalSince(first.date) >= 13 * 86400 else {
            return "Log at least 5 weights over 2 weeks to see your trend."
        }
        let x = recent.map { $0.date.timeIntervalSince(first.date) / 604800 }
        let y = recent.map(\.kg)
        let n = Double(x.count)
        let mx = x.reduce(0, +) / n, my = y.reduce(0, +) / n
        let slope = zip(x, y).map { ($0 - mx) * ($1 - my) }.reduce(0, +) / x.map { ($0 - mx) * ($0 - mx) }.reduce(0, +)
        var text = String(format: "Trend: %+.2f kg a week.", slope)
        guard let goal else { return text }
        let now = my + slope * (x.last! - mx)
        if now <= goal { return text + " You're at your goal, so aim to hold steady." }
        if slope > -0.1 { return text + " This is a plateau. Check portions and daily steps." }
        let weeks = (now - goal) / -slope
        if weeks < 104 {
            let date = Date().addingTimeInterval(weeks * 604800)
            text += " At this pace you'd reach your goal around \(date.formatted(date: .abbreviated, time: .omitted))."
        }
        return text
    }
}

/// Eases you back in after a week or more off.
enum ComebackEngine {
    static func sets(week: Int, days: [String: Day], today: String) -> (count: Int, note: String?) {
        let normal = Plan.sets(week: week)
        guard let key = days.filter({ $0.key < today && $0.value.done }).keys.max(),
              let date = Store.format.date(from: key),
              Date().timeIntervalSince(date) > 8 * 86400 else { return (normal, nil) }
        return (max(2, normal - 1), "Welcome back. Take it a bit easier today.")
    }
}
