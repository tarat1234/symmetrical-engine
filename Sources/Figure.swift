import SwiftUI

/// Line drawings on a 100 x 70 grid. Each inner array is one stroke of x, y pairs.
struct Figure: View {
    let move: String
    static let art: [String: (head: CGPoint, lines: [[CGFloat]])] = [
        "Curl": (.init(x: 48, y: 12), [[48,19, 48,42, 42,66], [48,42, 56,66], [48,24, 50,36, 62,30]]),
        "Raise": (.init(x: 50, y: 12), [[50,19, 50,42, 40,66], [50,42, 60,66], [22,24, 50,25, 78,24]]),
        "Calf raise": (.init(x: 50, y: 10), [[50,17, 50,40, 50,60, 58,66], [50,22, 58,40]]),
        "Superman": (.init(x: 78, y: 46), [[72,52, 45,62, 14,52], [70,52, 92,42]]),
        "Plank push": (.init(x: 80, y: 36), [[73,41, 45,52, 12,64], [72,43, 66,52, 74,66]]),
        "Chair squat": (.init(x: 52, y: 14), [[50,21, 40,42, 60,45, 58,66], [48,26, 66,30], [24,30, 24,66], [24,48, 40,48, 40,66]]),
        "Incline push-up": (.init(x: 70, y: 18), [[64,24, 42,42, 15,66], [62,26, 70,44], [62,44, 86,44], [66,44, 66,66], [84,22, 84,66]]),
        "One-arm row": (.init(x: 74, y: 22), [[68,27, 40,32, 44,50, 40,66], [66,28, 74,48], [62,29, 52,34, 56,46], [66,48, 88,48], [84,48, 84,66]]),
        "Romanian deadlift": (.init(x: 70, y: 22), [[64,27, 38,36, 46,50, 44,66], [62,29, 60,52]]),
        "Plank": (.init(x: 80, y: 38), [[73,42, 45,50, 12,62], [72,43, 72,62, 86,62]]),
        "Reverse lunge": (.init(x: 52, y: 10), [[52,17, 50,40, 68,44, 68,66], [50,40, 36,60, 18,62], [52,22, 80,34], [80,34, 80,66]]),
        "Shoulder press": (.init(x: 50, y: 22), [[50,29, 50,50, 68,50, 68,66], [50,32, 62,28, 60,8], [36,32, 36,52, 50,52], [40,52, 40,66]]),
        "Floor press": (.init(x: 18, y: 58), [[25,60, 55,60, 70,44, 80,64], [30,60, 38,52, 36,30]]),
        "Glute bridge": (.init(x: 16, y: 58), [[23,60, 52,42, 70,42, 74,66], [26,62, 46,64]]),
        "Dead bug": (.init(x: 20, y: 56), [[27,60, 58,60], [34,60, 32,32], [58,60, 62,40, 78,40], [56,60, 90,52]])]

    var body: some View {
        Canvas { ctx, size in
            guard let a = Self.art[move] else { return }
            ctx.scaleBy(x: size.width / 100, y: size.height / 70)
            var p = Path()
            for l in a.lines {
                p.move(to: CGPoint(x: l[0], y: l[1]))
                for i in stride(from: 2, to: l.count, by: 2) { p.addLine(to: CGPoint(x: l[i], y: l[i+1])) }
            }
            p.addEllipse(in: CGRect(x: a.head.x - 6, y: a.head.y - 6, width: 12, height: 12))
            p.move(to: CGPoint(x: 5, y: 67)); p.addLine(to: CGPoint(x: 95, y: 67))
            ctx.stroke(p, with: .color(Theme.ivory), style: StrokeStyle(lineWidth: 1.8, lineCap: .round, lineJoin: .round))
        }
        .aspectRatio(10/7, contentMode: .fit)
        .accessibilityLabel("Drawing of \(move)")
    }
}
