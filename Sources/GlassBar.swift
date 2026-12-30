import SwiftUI

/// Liquid-glass progress bar that shifts from red to green.
struct GlassBar: View {
    let label: String
    let value: Double
    let total: Double
    var over = false
    init(_ label: String, value: Double, total: Double = 1, over: Bool = false) {
        self.over = over
        self.label = label; self.value = value; self.total = total
    }
    private var fraction: Double { total > 0 ? min(max(value / total, 0), 1) : 0 }
    private var color: Color { Color(hue: over ? 0 : 0.33 * fraction, saturation: 0.75, brightness: 0.9) }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(label)
                Spacer()
                Text(fraction, format: .percent.precision(.fractionLength(0))).monospacedDigit()
            }.font(.subheadline)
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Color.clear.liquidGlass(Capsule())
                    if fraction > 0 {
                        Color.clear
                            .liquidGlass(Capsule(), tint: color)
                            .frame(width: max(16, geo.size.width * fraction))
                            .shadow(color: color.opacity(0.7), radius: 8)
                    }
                }
            }
            .frame(height: 16)
            .animation(.spring(duration: 0.6), value: fraction)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(label), \(Int(fraction * 100)) percent")
    }
}
