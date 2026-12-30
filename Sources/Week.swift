import SwiftUI

struct Picked: Identifiable { let date: Date; var id: Date { date } }

struct WeekView: View {
    @EnvironmentObject var store: Store
    @AppStorage("equipment") private var equipment = "d"
    @State private var picked: Picked?
    var body: some View {
        Page(title: "") {
            BigTitle(text: "Week")
            Card {
                Text("Weekly sets by muscle").font(.headline)
                ForEach(Plan.muscles, id: \.self) { GlassBar("\($0), \(store.volume($0)) of 8", value: Double(store.volume($0)), total: 8) }
            }
            ForEach(store.weekDates, id: \.self) { date in
                let moves = store.plan(for: date)
                Card {
                    HStack {
                        VStack(alignment: .leading) {
                            Text(date.formatted(.dateTime.weekday(.wide).day())).font(.title3.bold())
                            Text(Plan.title(weekday: Calendar.current.component(.weekday, from: date)).name).foregroundStyle(.secondary)
                        }
                        Spacer()
                        Button("Add", systemImage: "plus") { picked = Picked(date: date) }
                    }
                    ForEach(moves) { move in
                        HStack {
                            Text(move.id)
                            Spacer()
                            Menu {
                                ForEach(store.ranked(move.muscle, before: store.key(date)).filter { !moves.contains($0) }.prefix(6)) { other in
                                    Button("Swap for \(other.id)") { store.setPlan(moves.map { $0 == move ? other : $0 }, for: date) }
                                }
                                Button("Remove", role: .destructive) { store.setPlan(moves.filter { $0 != move }, for: date) }
                            } label: { Image(systemName: "ellipsis.circle") }
                        }
                    }
                    if store.data.plans?[store.key(date)] != nil { Button("Use suggestion") { store.setPlan(nil, for: date) }.font(.footnote) }
                }
            }
        }
        .sheet(item: $picked) { AddView(date: $0.date).environmentObject(store) }
    }
}
