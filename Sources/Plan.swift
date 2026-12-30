import Foundation

struct Exercise: Identifiable {
    let id: String
    let reps: Int
    let cue: String
    var timed = false
    var art = ""
    var slot = ""
}

enum Plan {
    static let a = [
        Exercise(id: "Chair squat", reps: 12, cue: "Sit back to the chair, drive up through your heels."),
        Exercise(id: "Incline push-up", reps: 12, cue: "Hands on a braced chair, body in one line."),
        Exercise(id: "One-arm row", reps: 10, cue: "Flat back, pull the elbow to your hip. Each side."),
        Exercise(id: "Romanian deadlift", reps: 12, cue: "Soft knees, push hips back, keep your back flat."),
        Exercise(id: "Plank", reps: 40, cue: "Squeeze glutes, don't let hips sag.", timed: true)]
    static let b = [
        Exercise(id: "Reverse lunge", reps: 8, cue: "Hold the chair, step back and lower gently. Each leg."),
        Exercise(id: "Shoulder press", reps: 12, cue: "Seated, ribs down, press overhead."),
        Exercise(id: "Floor press", reps: 12, cue: "Elbows touch the floor softly, then press."),
        Exercise(id: "Glute bridge", reps: 15, cue: "Dumbbell on hips, squeeze at the top."),
        Exercise(id: "Dead bug", reps: 8, cue: "Low back stays down. Each side.")]

    // name:reps:cue, grouped by the movement they can replace
    static let alternatives: [String: String] = [
        "Chair squat": "Goblet squat:12:Hold one dumbbell at your chest.|Sumo squat:12:Wide stance, toes out.|Tempo squat:10:Three seconds down.|Pause squat:10:Hold two seconds at the bottom.",
        "Incline push-up": "Wall push-up:15:Easiest on shoulders.|Knee push-up:12:Straight line from knees to head.|Push-up:10:Full push-up on the floor.|Tempo push-up:8:Three seconds down.",
        "One-arm row": "Bent-over row:12:Both dumbbells, flat back.|Reverse-grip row:12:Palms forward.|Chest-supported row:12:Lean your chest on the chair back.",
        "Romanian deadlift": "Sumo deadlift:12:Wide stance, weight between feet.|Good morning:12:Hold one dumbbell at your chest and hinge.|Staggered deadlift:8:One foot back for balance.",
        "Plank": "Knee plank:30:Easier on the back.|Side plank:20:Each side, hips high.|Shoulder tap:30:Keep hips still.",
        "Reverse lunge": "Split squat:8:Stay in the split stance.|Step back tap:10:Shallow and easy on knees.|Forward lunge:8:Step forward, push back.",
        "Shoulder press": "Arnold press:10:Rotate palms as you press.|One-arm press:10:Brace your core.|Lateral raise:12:Light weight, raise to shoulder height.|Front raise:12:Light and slow.",
        "Floor press": "Squeeze press:12:Press the dumbbells together.|One-arm floor press:10:Do each side.|Floor fly:12:Soft elbows, light weight.",
        "Glute bridge": "Single-leg bridge:8:Each side.|Bridge march:16:Hips stay level.|Frog pump:20:Soles together.",
        "Dead bug": "Bird dog:8:On all fours, reach opposite limbs.|Heel tap:12:Lower back stays down.|Crunch:15:Small controlled lift."]

    static func options(_ base: Exercise) -> [Exercise] {
        var first = base; first.art = base.id; first.slot = base.id
        return [first] + (alternatives[base.id] ?? "").split(separator: "|").map { row in
            let p = row.split(separator: ":").map(String.init)
            return Exercise(id: p[0], reps: Int(p[1]) ?? 10, cue: p[2], timed: base.timed, art: base.id, slot: base.id)
        }
    }
    static func chosen(_ moves: [Exercise], _ swaps: [String: String]?) -> [Exercise] {
        moves.map { m in let all = options(m); return all.first { $0.id == swaps?[m.id] } ?? all[0] }
    }

    /// weekday: 1 = Sunday ... 7 = Saturday
    static func session(weekday: Int, week: Int) -> (name: String, note: String, moves: [Exercise]) {
        let odd = week % 2 == 1
        switch weekday {
        case 2: return ("Strength A", "Warm up 5 minutes first.", a)
        case 4: return ("Strength B", "Warm up 5 minutes first.", b)
        case 6: return (odd ? "Strength A" : "Strength B", "Warm up 5 minutes first.", odd ? a : b)
        case 3: return ("Brisk walk", "30 to 45 minutes.", [])
        case 7: return ("Long cardio", "45 minutes: walk, jog, cycle or dance.", [])
        case 5: return ("Easy day", "Rest, or take a gentle walk.", [])
        default: return ("Rest", "Recovery is part of the plan.", [])
        }
    }
    static func sets(week: Int) -> Int { week <= 4 ? 2 : (week <= 8 ? 3 : 4) }
    static func steps(week: Int) -> Int { week <= 4 ? 7000 : (week <= 8 ? 8500 : 10000) }
}
