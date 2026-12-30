import SwiftUI

struct TodayView: View {
    @EnvironmentObject var store: Store
    var body: some View {
        let week = store.week
        let s = Plan.session(weekday: Calendar.current.component(.weekday, from: Date()), week: week)
        let moves = Plan.chosen(s.moves, store.data.swaps)
        let plan = ComebackEngine.sets(week: week, days: store.data.days, today: store.key)
        let goalSteps = Plan.steps(week: week)
        Page(title: "Lock In") {
            Card {
                Text(week <= 13 ? "Week \(week) of 13" : "Maintaining, week \(week)").foregroundStyle(.secondary)
                Text(s.name).font(.largeTitle.bold())
                Text(s.note)
                if let note = plan.note, !s.moves.isEmpty { Text(note).bold() }
                GlassBar("Plan progress", value: Double(min(week - 1, 13)), total: 13)
                GlassBar("Steps", value: Double(min(store.today.steps ?? 0, goalSteps)), total: Double(goalSteps))
                if !moves.isEmpty {
                    Text("About \(moves.count * plan.count * 2 + 5) minutes")
                    NavigationLink("Start guided workout") { GuidedView(moves: moves, target: plan.count) }.font(.headline)
                }
                if s.moves.isEmpty {
                    Toggle("Done for today", isOn: $store.today.done)
                }
            }
            ForEach(moves) { move in
                NavigationLink { MoveView(move: move, target: plan.count) } label: {
                    Card {
                        HStack {
                            Figure(move: move.art).frame(width: 90)
                            VStack(alignment: .leading) {
                                Text(move.id).font(.headline)
                                Text("\(store.today.sets[move.id]?.count ?? 0) of \(plan.count) sets")
                                    .foregroundStyle(.secondary)
                                GlassBar("Sets", value: Double(store.today.sets[move.id]?.count ?? 0), total: Double(plan.count))
                            }
                            Spacer()
                            Image(systemName: "chevron.right")
                        }
                    }
                }.buttonStyle(.plain)
                Menu("Swap \(move.id)") {
                    ForEach(Plan.options(Plan.a.first { $0.id == move.slot } ?? Plan.b.first { $0.id == move.slot } ?? move)) { o in
                        Button(o.id) { store.data.swaps = (store.data.swaps ?? [:]).merging([move.slot: o.id]) { $1 } }
                    }
                }.font(.footnote)
            }
            if !s.moves.isEmpty { Card { Toggle("Workout complete", isOn: $store.today.done) } }
            Card {
                LabeledContent("Weight (kg)") {
                    TextField("Add", value: $store.today.weight, format: .number).keyboardType(.decimalPad).multilineTextAlignment(.trailing)
                }
                LabeledContent("Steps, goal \(Plan.steps(week: week))") {
                    TextField("Add", value: $store.today.steps, format: .number).keyboardType(.numberPad).multilineTextAlignment(.trailing)
                }
            }
        }
    }
}

struct MoveView: View {
    @EnvironmentObject var store: Store
    let move: Exercise
    let target: Int
    var next: (() -> Void)? = nil
    @State private var buzz = 0
    @State private var reps = 0
    @State private var kg = 0.0
    @State private var restEnd: Date?

    var body: some View {
        let logs = store.today.sets[move.id] ?? []
        Page(title: move.id) {
            Card { Figure(move: move.art); Text(move.cue) }
            Card {
                Text(ProgressionEngine.next(for: move, last: store.last(move.id)).why).foregroundStyle(.secondary)
                Stepper("\(reps) \(move.timed ? "seconds" : "reps")", value: $reps, in: 0...300, step: move.timed ? 5 : 1)
                Stepper("\(kg.formatted()) kg", value: $kg, in: 0...100, step: 0.5)
                Button("Log set \(logs.count + 1) of \(target)") {
                    store.today.sets[move.id, default: []].append(SetLog(reps: reps, kg: kg))
                    restEnd = Date().addingTimeInterval(75)
                }
                .buttonStyle(.borderedProminent).foregroundStyle(.black)
                .sensoryFeedback(.success, trigger: logs.count)
                if let next, logs.count >= target { Button("Next exercise", action: next).font(.headline) }
                if let end = restEnd, end > Date() {
                    HStack { Text("Rest"); Text(timerInterval: Date()...end).monospacedDigit() }.font(.title2)
                }
            }
            if !logs.isEmpty {
                Card {
                    ForEach(logs.indices, id: \.self) { i in
                        Text("Set \(i + 1): \(logs[i].reps) \(move.timed ? "s" : "reps"), \(logs[i].kg.formatted()) kg")
                    }
                    Button("Remove last set") {
                        store.today.sets[move.id]?.removeLast()
                    }
                }
            }
        }
        .sensoryFeedback(.warning, trigger: buzz)
        .task(id: restEnd) {
            guard let end = restEnd else { return }
            do { try await Task.sleep(for: .seconds(max(0, end.timeIntervalSinceNow))) } catch { return }
            restEnd = nil; buzz += 1
        }
        .onAppear {
            let plan = ProgressionEngine.next(for: move, last: store.last(move.id))
            let done = store.today.sets[move.id]?.last
            reps = done?.reps ?? plan.reps
            kg = done?.kg ?? plan.kg
        }
    }
}
