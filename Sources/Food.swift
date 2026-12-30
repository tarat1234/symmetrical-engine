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
    @State private var message = "Search a food to see calories and protein per 100 g."

    var body: some View {
        Page(title: "Food") {
            Card {
                TextField("e.g. cooked rice", text: $query).submitLabel(.search).onSubmit { Task { await search() } }
                if let web = webURL { Link("Search the web instead", destination: web) }
            }
            if let saved = store.data.saved, !saved.isEmpty {
                Card {
                    Text("Saved foods, per 100 g").font(.headline)
                    ForEach(saved, id: \.self) { s in
                        HStack {
                            Text("\(s.name): \(s.kcal) kcal, \(s.protein) g protein")
                            Spacer()
                            Button("Remove", systemImage: "xmark") { store.data.saved?.removeAll { $0 == s } }.labelStyle(.iconOnly)
                        }
                    }
                }
            }
            if !message.isEmpty { Text(message).foregroundStyle(.secondary) }
            ForEach(foods) { f in
                Card {
                    Text(f.description.capitalized).font(.headline)
                    Text("\(f.amount("208")) kcal and \(f.amount("203")) g protein per 100 g")
                    Button("Save food") {
                        let item = SavedFood(name: f.description.capitalized, kcal: f.amount("208"), protein: f.amount("203"))
                        if store.data.saved?.contains(item) != true { store.data.saved = (store.data.saved ?? []) + [item] }
                    }
                }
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
