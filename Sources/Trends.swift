import SwiftUI
import Charts

struct TrendsView: View {
    @EnvironmentObject var store: Store
    var body: some View {
        let w = store.weights
        Page(title: "") {
            BigTitle(text: "Trends")
            CoachCards()
            CalendarCard()
            if let g = store.data.goal, let first = w.first?.kg, let now = w.last?.kg, first > g {
                Card { GlassBar("Goal progress", value: min(max((first - now) / (first - g), 0), 1)) }
            }
            Card {
                Text("Weight").font(.headline)
                if w.isEmpty { Text("Add your weight on Today to start the chart.") }
                else {
                    Chart {
                        ForEach(w, id: \.date) { p in
                            LineMark(x: .value("Date", p.date), y: .value("kg", p.kg))
                            PointMark(x: .value("Date", p.date), y: .value("kg", p.kg))
                        }
                        if let g = store.data.goal {
                            RuleMark(y: .value("Goal", g)).lineStyle(StrokeStyle(dash: [4]))
                        }
                    }
                    .chartYScale(domain: .automatic(includesZero: false))
                    .frame(height: 220)
                    let recent = w.suffix(7).map(\.kg)
                    Text("Average of last \(recent.count) entries: \(recent.reduce(0, +) / Double(recent.count), specifier: "%.1f") kg")
                    Text("Change since first entry: \(w.last!.kg - w.first!.kg, specifier: "%+.1f") kg")
                    if store.week > 13, let g = store.data.goal, w.last!.kg > g + 1.5 {
                        Text("You're drifting above your goal. Check snacks and steps this week.")
                    }
                }
            }
            Card { Text("\(store.doneCount)").font(.system(size: 56, weight: .bold)); Text("days completed") }
        }
    }
}
