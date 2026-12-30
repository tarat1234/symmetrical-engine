import Foundation

struct Exercise: Identifiable, Codable, Hashable {
    var id: String
    var muscle: String
    var gear: String   // "" bodyweight, d dumbbells, c chair, b backpack
    var reps: Int
    var art: String
    var cue: String
    var timed: Bool { art == "Plank" }
}

enum Plan {
    static let muscles = ["Legs", "Glutes", "Chest", "Back", "Shoulders", "Arms", "Core"]
    static let gear = ["d": "Dumbbells", "c": "Chair", "b": "Backpack"]
    // name|gear|reps|drawing|cue, listed per muscle
    private static let raw: [String: String] = [
    "Legs": "Chair squat|dc|12|Chair squat|Sit back to the chair, drive through heels.;Goblet squat|d|12|Chair squat|Hold one dumbbell at your chest.;Sumo squat|d|12|Chair squat|Wide stance, toes out.;Bodyweight squat||15|Chair squat|Chest up, knees follow toes.;Reverse lunge|dc|8|Reverse lunge|Step back and lower gently. Each leg.;Split squat||8|Reverse lunge|Stay in a split stance. Each leg.;Bulgarian split squat|c|8|Reverse lunge|Back foot on a braced chair.;Step-up|c|10|Reverse lunge|Use a sturdy chair against a wall.;Backpack squat|b|15|Chair squat|Hug a filled backpack.;Calf raise||20|Calf raise|Rise high, lower slowly.",
    "Glutes": "Romanian deadlift|d|12|Romanian deadlift|Push hips back, flat back.;Sumo deadlift|d|12|Romanian deadlift|Weight between your feet.;Glute bridge|d|15|Glute bridge|Squeeze at the top.;Single-leg bridge||8|Glute bridge|Hips level. Each side.;Frog pump||20|Glute bridge|Soles together.;Hip thrust|c|12|Glute bridge|Upper back on a braced chair.;Backpack good morning|b|12|Romanian deadlift|Hug the bag and hinge.",
    "Chest": "Incline push-up|c|12|Incline push-up|Hands on a braced chair.;Wall push-up||15|Incline push-up|Body in one line.;Push-up||10|Plank push|Lower your chest with control.;Knee push-up||12|Plank push|Straight from knees to head.;Floor press|d|12|Floor press|Elbows touch softly, then press.;Floor fly|d|12|Floor press|Soft elbows, light weight.;Squeeze press|d|12|Floor press|Press the dumbbells together.",
    "Back": "One-arm row|dc|10|One-arm row|Pull elbow to hip. Each side.;Bent-over row|d|12|Romanian deadlift|Flat back, row both.;Reverse fly|d|12|Romanian deadlift|Light weight, open your arms.;Dumbbell pullover|d|12|Floor press|Lower behind your head with control.;Backpack row|b|15|Romanian deadlift|Row the bag to your stomach.;Superman||12|Superman|Lift chest and thighs gently.",
    "Shoulders": "Shoulder press|dc|12|Shoulder press|Ribs down, press overhead.;Arnold press|d|10|Shoulder press|Rotate palms as you press.;Lateral raise|d|12|Raise|Raise to shoulder height.;Front raise|d|12|Raise|Slow and light.;Pike push-up||8|Incline push-up|Hips high, head toward floor.",
    "Arms": "Biceps curl|d|12|Curl|Elbows pinned to your sides.;Hammer curl|d|12|Curl|Palms face each other.;Overhead triceps extension|d|12|Shoulder press|Elbows point up.;Chair dip|c|10|Chair squat|Brace the chair against a wall.;Triceps kickback|d|12|One-arm row|Straighten the elbow fully.;Backpack curl|b|15|Curl|Curl the bag by its handle.",
    "Core": "Plank||40|Plank|Squeeze glutes, hips level.;Side plank||20|Plank|Each side, hips high.;Dead bug||8|Dead bug|Low back stays down.;Bird dog||8|Superman|Reach opposite limbs.;Crunch||15|Dead bug|Small controlled lift.;Heel tap||12|Dead bug|Lower back pressed down.;Russian twist|d|16|Curl|Turn from the ribs."]

    static let builtIn: [Exercise] = muscles.flatMap { m in
        raw[m]!.split(separator: ";").map { row in
            let p = row.split(separator: "|", omittingEmptySubsequences: false).map(String.init)
            return Exercise(id: p[0], muscle: m, gear: p[1], reps: Int(p[2]) ?? 10, art: p[3], cue: p[4])
        }
    }
    static func title(weekday: Int) -> (name: String, note: String, focus: [String]) {
        switch weekday {
        case 2: return ("Full body A", "Warm up 5 minutes first.", ["Legs", "Chest", "Back", "Glutes", "Core"])
        case 4: return ("Full body B", "Warm up 5 minutes first.", ["Legs", "Shoulders", "Chest", "Glutes", "Core"])
        case 6: return ("Full body C", "Warm up 5 minutes first.", ["Legs", "Back", "Shoulders", "Arms", "Core"])
        case 3: return ("Cardio day", "Walk 30 to 45 minutes. Optional core below.", ["Core"])
        case 7: return ("Long cardio", "45 minutes of anything you enjoy. Optional extras below.", ["Core"])
        default: return ("Recovery day", "Rest is fine. Optional light moves below.", ["Core", "Glutes"])
        }
    }
    static func sets(week: Int) -> Int { week <= 4 ? 2 : (week <= 8 ? 3 : 4) }
    static func steps(week: Int) -> Int { week <= 4 ? 7000 : (week <= 8 ? 8500 : 10000) }
}
