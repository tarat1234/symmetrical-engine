import SwiftUI

struct GuidedView: View {
    let moves: [Exercise]
    let target: Int
    @State private var i = 0
    var body: some View {
        if i < moves.count {
            VStack(spacing: 0) {
                GlassBar("Workout", value: Double(i), total: Double(moves.count)).padding(.horizontal)
                MoveView(move: moves[i], target: target, next: { i += 1 }).id(i)
            }
        } else {
            Text("All exercises done. Mark the workout complete on Today.").font(.title2).padding()
        }
    }
}

struct CoachCards: View {
    @EnvironmentObject var store: Store

    private func days(_ range: Range<Int>) -> [Day] {
        range.compactMap { n in
            let date = Calendar.current.date(byAdding: .day, value: -n, to: Date())!
            return store.data.days[Store.format.string(from: date)]
        }
    }
    private func mean(_ x: [Double]) -> Double? { x.isEmpty ? nil : x.reduce(0, +) / Double(x.count) }

    var body: some View {
        let week = days(0..<7)
        let done = week.filter(\.done).count
        let steps = mean(week.compactMap { $0.steps.map(Double.init) })
        let now = mean(week.compactMap(\.weight))
        let before = mean(days(7..<14).compactMap(\.weight))
        Card {
            Text("Weekly check-in").font(.headline)
            Text("\(done) days completed in the last 7")
            GlassBar("Weekly target", value: Double(min(done, 5)), total: 5)
            if let steps { Text("Average steps: \(Int(steps))") }
            if let now, let before { Text("Average weight change: \(now - before, specifier: "%+.1f") kg") }
            Text(advice(done: done, steps: steps, now: now, before: before)).bold()
            Text(TrendEngine.summary(store.weights, goal: store.data.goal))
        }
        Card { numbers(weight: store.weights.last?.kg, steps: steps) }
    }

    private func advice(done: Int, steps: Double?, now: Double?, before: Double?) -> String {
        if let now, let before, before - now > before * 0.01 { return "You're losing fast. Eat a bit more and keep protein up to protect muscle." }
        if done < 3 { return "Next step: get 3 days in. Short on time? Do 2 sets of each move." }
        if let steps, steps < Double(Plan.steps(week: store.week)) { return "Add a 15 minute walk a day to close your step gap." }
        if store.week <= 13, let now, let before, now >= before { return "Weight is flat. One week can be noise; if it lasts two, trim one snack or sugary drink." }
        return "On track. For physique, add a rep or a little weight where your form is solid."
    }

    @ViewBuilder private func numbers(weight: Double?, steps: Double?) -> some View {
        Text("Your numbers").font(.headline)
        if let p = store.data.profile, let age = p.age, let h = p.height, h > 0, let w = weight {
            let bmi = w / (h / 100 * h / 100)
            if age < 18 {
                Text("Under 18, calorie and weight-loss targets should come from a doctor. Focus on training, sleep and regular meals.")
            } else {
                let tdee = (10 * w + 6.25 * h - 5 * Double(age) + (p.male ? 5 : -161)) * ((steps ?? 0) >= 8000 ? 1.55 : 1.4)
                let goal = store.data.goal ?? w
                let losing = w > goal && bmi > 18.5
                let target = losing ? max(tdee - 500, p.male ? 1500 : 1200) : tdee
                Text("BMI \(bmi, specifier: "%.1f")")
                Text("Daily energy use, estimated: \(Int(tdee)) kcal")
                Text("Suggested intake: \(Int(target)) kcal")
                Text("Protein: about \(Int(1.6 * min(w, max(goal, 18.5 * h * h / 10000)))) g a day")
                if goal / (h / 100 * h / 100) < 18.5 {
                    Text("Your goal is below the healthy BMI range. Pick a higher goal.")
                } else if losing && tdee > target {
                    let weeks = (w - goal) / ((tdee - target) * 7 / 7700)
                    Text("Realistic time to goal: about \(Int(weeks.rounded(.up))) weeks")
                }
                Text("Estimates only. Check with a doctor if you have a health condition.").font(.footnote)
            }
        } else {
            Text("Add age and height in Settings and a weight on Today.")
        }
    }
}

struct CalendarCard: View {
    @EnvironmentObject var store: Store
    var body: some View {
        Card {
            Text("13 weeks").font(.headline)
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 7)) {
                ForEach(0..<91, id: \.self) { n in
                    let date = Calendar.current.date(byAdding: .day, value: n, to: store.data.start)!
                    let entry = store.data.days[Store.format.string(from: date)]
                    let done = entry?.done == true
                    let partial = !(entry?.sets.values.allSatisfy(\.isEmpty) ?? true)
                    RoundedRectangle(cornerRadius: 5)
                        .fill(done ? Color.green : partial ? Color.orange : date < Calendar.current.startOfDay(for: Date()) ? Color.red.opacity(0.35) : Theme.ivory.opacity(0.12))
                        .aspectRatio(1, contentMode: .fit)
                        .accessibilityLabel("\(date.formatted(date: .abbreviated, time: .omitted)) \(done ? "done" : "not done")")
                }
            }
        }
    }
}
