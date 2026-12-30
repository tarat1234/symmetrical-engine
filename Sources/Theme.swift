import SwiftUI

enum Theme {
    static let ivory = Color(white: 0.93)
    static let back = LinearGradient(colors: [Color(white: 0.14), .black], startPoint: .top, endPoint: .bottom)
}

struct Card<Content: View>: View {
    @ViewBuilder var content: Content
    var body: some View {
        VStack(alignment: .leading, spacing: 12) { content }
            .padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)
            .liquidGlass(RoundedRectangle(cornerRadius: 24))
            .shadow(color: .black.opacity(0.6), radius: 18, y: 10)
    }
}

struct BigTitle: View {
    let text: String
    var body: some View {
        Text(text).font(.system(size: 46, weight: .bold, design: .serif))
            .frame(maxWidth: .infinity, alignment: .leading)
            .toolbar(.hidden, for: .navigationBar)
    }
}

struct Page<Content: View>: View {
    let title: String
    @ViewBuilder var content: Content
    var body: some View {
        NavigationStack {
            ScrollView { VStack(spacing: 18) { content }.padding() }
                .background(Theme.back.ignoresSafeArea())
                .navigationTitle(title)
                .scrollDismissesKeyboard(.interactively)
        }
    }
}

extension View {
    /// Native Liquid Glass on iOS 26 and later, frosted material before that.
    @ViewBuilder func liquidGlass<S: Shape>(_ shape: S, tint: Color? = nil) -> some View {
        if #available(iOS 26.0, *) {
            glassEffect(.regular.tint(tint), in: shape)
        } else {
            background(tint.map { AnyShapeStyle($0.gradient) } ?? AnyShapeStyle(.ultraThinMaterial), in: shape)
        }
    }
}
