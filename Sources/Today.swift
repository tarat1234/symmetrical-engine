import SwiftUI

struct TodayView: View {
    @EnvironmentObject var store: Store
    @AppStorage("equipment") private var gear = "d"
    @State private var adding = false

    var body: some View {
        let day = Plan.title(weekday: Calendar.current.component(.weekday, from: Date()))
        let sets = ComebackEngine.sets(week: store.week, days: store.data.days, today: store.key)
        let moves = store.plan(for: Date())
        let logged = moves.map { min(store.today.sets[$0.id]?.count ?? 0, sets.count) }.reduce(0, +)
        let steps = Plan.steps(week: store.week)
        Page(title: "") {
            HStack {
                Text("Lock In").font(.system(size: 46, weight: .bold, design: .serif))
                Spacer()
                Button { adding = true } label: {
                    Image(systemName: "plus").font(.title2).padding(14).liquidGlass(Circle())
                }.accessibilityLabel("Add exercise")
            }
            .toolbar(.hidden, for: .navigationBar)
            Card {
                Text(store.week <= 13 ? "Week \(store.week) of 13" : "Maintaining, week \(store.week)").foregroundStyle(.secondary)
                Text(day.name).font(.title.bold())
                Text(sets.note ?? day.note)
                GlassBar("Today's sets", value: Double(logged), total: Double(moves.count * sets.count))
                GlassBar("Steps", value: Double(store.today.steps ?? 0), total: Double(steps))
                GlassBar("13 week plan", value: Double(store.week - 1), total: 13)
                if !moves.isEmpty {
                    NavigationLink("Start workout, about \(moves.count * sets.count * 2 + 5) min") { GuidedView(moves: moves, target: sets.count) }.font(.headline)
                }
            }
            ForEach(moves) { move in
                Card {
                    NavigationLink { MoveView(move: move, target: sets.count) } label: {
                        HStack {
                            Figure(move: move.art).frame(width: 90)
                            VStack(alignment: .leading) {
                                Text(move.id).font(.headline)
                                Text(move.muscle).foregroundStyle(.secondary)
                            }
                            Spacer()
                            Image(systemName: "chevron.right")
                        }
                    }.buttonStyle(.plain)
                    GlassBar("Sets", value: Double(store.today.sets[move.id]?.count ?? 0), total: Double(sets.count))
                    HStack {
                        Menu("Replace") {
                            ForEach(store.ranked(move.muscle, before: store.key).filter { !moves.contains($0) }.prefix(6)) { other in
                                Button(other.id) { store.setPlan(moves.map { $0 == move ? other : $0 }, for: Date()) }
                            }
                        }
                        Spacer()
                        Button("Remove") { store.setPlan(moves.filter { $0 != move }, for: Date()) }.foregroundStyle(.secondary)
                    }
                }
            }
            if store.data.plans?[store.key] != nil { Button("Back to suggested workout") { store.setPlan(nil, for: Date()) } }
            Card {
                Toggle("Day complete", isOn: $store.today.done).tint(.green)
                LabeledContent("Weight (kg)") {
                    TextField("Add", value: $store.today.weight, format: .number).keyboardType(.decimalPad).multilineTextAlignment(.trailing)
                }
                LabeledContent("Steps") {
                    TextField("Add", value: $store.today.steps, format: .number).keyboardType(.numberPad).multilineTextAlignment(.trailing)
                }
            }
        }
        .sheet(isPresented: $adding) { AddView(date: Date()).environmentObject(store) }
    }
}

struct AddView: View {
    let date: Date
    @EnvironmentObject var store: Store
    @Environment(\.dismiss) private var dismiss
    @AppStorage("equipment") private var gear = "d"
    @State private var muscle = "Legs"
    @State private var name = ""
    @State private var reps = 12

    private func add(_ e: Exercise) {
        if !store.plan(for: date).contains(e) { store.setPlan(store.plan(for: date) + [e], for: date) }
        dismiss()
    }
    var body: some View {
        NavigationStack {
            List {
                Section("Your equipment") {
                    ForEach(Plan.gear.keys.sorted(), id: \.self) { g in
                        Toggle(Plan.gear[g]!, isOn: Binding(get: { gear.contains(g) },
                            set: { gear = $0 ? gear + g : gear.replacingOccurrences(of: g, with: "") })).tint(.green)
                    }
                }
                Section("Suggested for you, \(store.volume(muscle)) sets this week") {
                    Picker("Muscle", selection: $muscle) { ForEach(Plan.muscles, id: \.self) { Text($0) } }
                    ForEach(store.ranked(muscle, before: store.key).filter { !store.plan(for: date).contains($0) }) { e in
                        Button { add(e) } label: {
                            HStack {
                                Figure(move: e.art).frame(width: 60)
                                VStack(alignment: .leading) { Text(e.id); Text(e.cue).font(.caption).foregroundStyle(.secondary) }
                            }
                        }
                    }
                }
                Section("Make your own, in \(muscle)") {
                    TextField("Exercise name", text: $name)
                    Stepper("\(reps) reps", value: $reps, in: 1...50)
                    Button("Create and add") {
                        let title = name.trimmingCharacters(in: .whitespaces)
                        let e = store.library.first { $0.id.lowercased() == title.lowercased() }
                            ?? Exercise(id: title, muscle: muscle, gear: "", reps: reps, art: "Raise", cue: "Your own exercise.")
                        if !store.library.contains(e) { store.data.custom = (store.data.custom ?? []) + [e] }
                        add(e)
                    }.disabled(name.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
            .navigationTitle("Add exercise")
            .onAppear { muscle = Plan.muscles.min { store.volume($0) < store.volume($1) } ?? muscle }
            .toolbar { Button("Close") { dismiss() } }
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
                Stepper("\(kg.formatted()) kg", value: $kg, in: 0...300, step: 0.5)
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
