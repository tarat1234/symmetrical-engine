import SwiftUI

struct Food: Decodable, Identifiable {
    struct Nutrient: Decodable { let nutrientNumber: String?; let value: Double? }
    let fdcId: Int
    let description: String
    let foodNutrients: [Nutrient]
    var id: Int { fdcId }
    func amount(_ n: String) -> String {
        foodNutrients.first { $0.nutrientNumber == n }?.value.map { String(Int($0.rounded())) } ?? "?"
    }
}
struct FoodResult: Decodable { let foods: [Food] }

struct FoodView: View {
    @EnvironmentObject var store: Store
    @AppStorage("usdaKey") private var apiKey = ""
    @State private var query = ""
    @State private var foods: [Food] = []
    @State private var message = ""
    @State private var grams = 100.0
    @State private var meal = "Breakfast"
    @State private var own = SavedFood(name: "", kcal: "", protein: "")
    private let names = ["Breakfast", "Lunch", "Dinner", "Snack"]

    private func eat(_ f: SavedFood) {
        let k = grams / 100
        store.today.meals = (store.today.meals ?? []) + [Meal(slot: meal, name: f.name, grams: grams, kcal: (Double(f.kcal) ?? 0) * k, protein: (Double(f.protein) ?? 0) * k)]
    }
    private func keep(_ f: SavedFood) {
        if store.data.saved?.contains(f) != true { store.data.saved = (store.data.saved ?? []) + [f] }
    }
    private func row(_ f: SavedFood) -> some View {
        VStack(alignment: .leading) {
            Text(f.name).font(.headline)
            Text("\(f.kcal) kcal, \(f.protein) g protein per 100 g").foregroundStyle(.secondary)
            HStack {
                Button("Add to \(meal.lowercased())") { eat(f) }
                Spacer()
                Button("Save") { keep(f) }
            }.buttonStyle(.borderless)
        }
    }
    var body: some View {
        let eaten = store.today.meals ?? []
        let kcal = eaten.map(\.kcal).reduce(0, +), protein = eaten.map(\.protein).reduce(0, +)
        Page(title: "") {
            BigTitle(text: "Food")
            Card {
                Text("Today: \(Int(kcal)) kcal, \(Int(protein)) g protein").font(.headline)
                if let t = store.targets {
                    GlassBar("Calories of \(Int(t.kcal))", value: kcal, total: t.kcal, over: kcal > t.kcal * 1.05)
                    GlassBar("Protein of \(Int(t.protein)) g", value: protein, total: t.protein)
                } else { Text("Adults: add age and height in Settings and a weight on Today to see targets.") }
            }
            Card {
                Picker("Meal", selection: $meal) { ForEach(names, id: \.self) { Text($0) } }.pickerStyle(.segmented)
                Stepper("Portion \(Int(grams)) g", value: $grams, in: 10...1000, step: 10)
                TextField("Search a food", text: $query).submitLabel(.search).onSubmit { Task { await search() } }
                if let web = webURL { Link("Search the web instead", destination: web) }
                Text(message).foregroundStyle(.secondary)
            }
            ForEach(foods) { f in Card { row(SavedFood(name: f.description.capitalized, kcal: f.amount("208"), protein: f.amount("203"))) } }
            if !eaten.isEmpty {
                Card {
                    ForEach(names, id: \.self) { slot in
                        if eaten.contains(where: { $0.slot == slot }) { Text(slot).font(.headline) }
                        ForEach(eaten.indices.filter { eaten[$0].slot == slot }, id: \.self) { i in
                            HStack {
                                Text("\(eaten[i].name), \(Int(eaten[i].grams)) g, \(Int(eaten[i].kcal)) kcal")
                                Spacer()
                                Button("Remove", systemImage: "xmark") { store.today.meals?.remove(at: i) }.labelStyle(.iconOnly)
                            }
                        }
                    }
                }
            }
            if let saved = store.data.saved, !saved.isEmpty {
                Card { Text("Saved foods").font(.headline); ForEach(saved, id: \.self) { row($0) } }
            }
            Card {
                Text("Add your own, per 100 g").font(.headline)
                TextField("Name", text: $own.name)
                TextField("Calories", text: $own.kcal).keyboardType(.decimalPad)
                TextField("Protein (g)", text: $own.protein).keyboardType(.decimalPad)
                Button("Save food") { keep(own); own = SavedFood(name: "", kcal: "", protein: "") }.disabled(own.name.isEmpty || Double(own.kcal) == nil)
            }
        }
    }
    var webURL: URL? {
        guard !query.isEmpty else { return nil }
        var c = URLComponents(string: "https://duckduckgo.com/")!
        c.queryItems = [URLQueryItem(name: "q", value: "\(query) calories protein per 100g")]
        return c.url
    }
    func search() async {
        foods = []; message = "Searching…"
        var c = URLComponents(string: "https://api.nal.usda.gov/fdc/v1/foods/search")!
        c.queryItems = [URLQueryItem(name: "api_key", value: apiKey.isEmpty ? "DEMO_KEY" : apiKey),
                        URLQueryItem(name: "query", value: query),
                        URLQueryItem(name: "dataType", value: "Survey (FNDDS),SR Legacy"),
                        URLQueryItem(name: "pageSize", value: "15")]
        do {
            let (data, response) = try await URLSession.shared.data(from: c.url!)
            guard (response as? HTTPURLResponse)?.statusCode == 200 else {
                message = "Search limit reached or key rejected. Add your free key in Settings, or search the web."
                return
            }
            foods = try JSONDecoder().decode(FoodResult.self, from: data).foods
            message = foods.isEmpty ? "No match. Try a simpler name or search the web." : ""
        } catch { message = "Couldn't search. Check your connection and try again." }
    }
}
