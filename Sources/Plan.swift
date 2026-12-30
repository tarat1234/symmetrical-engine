import Foundation

struct Exercise: Identifiable, Codable, Hashable {
    var id: String
    var muscle: String
    var gear: String
    var reps: Int
    var art: String
    var cue: String
    var timed: Bool { art == "Plank" }
}

enum Plan {
    static let muscles = ["Legs", "Glutes", "Chest", "Back", "Shoulders", "Arms", "Core"]
    static let gear = ["d": "Dumbbells", "b": "Barbell", "k": "Kettlebell", "r": "Resistance bands", "p": "Pull-up bar", "n": "Bench", "c": "Cable station", "m": "Gym machines"]
    private static let art = ["S": "Chair squat", "L": "Reverse lunge", "H": "Romanian deadlift", "G": "Glute bridge", "U": "Plank push", "F": "Floor press", "R": "One-arm row", "O": "Shoulder press", "A": "Raise", "C": "Curl", "V": "Calf raise", "X": "Superman", "P": "Plank", "D": "Dead bug"]
    private static let cues = ["S": "Brace, sit down with control, knees following toes.", "L": "Stay tall and lower under control. Work each side.", "H": "Push hips back with a flat back.", "G": "Drive hips up and squeeze at the top.", "U": "Keep one straight line from head to heels.", "F": "Shoulder blades down, lower slowly, press.", "R": "Pull with your elbows, not your hands.", "O": "Ribs down, press or extend without arching.", "A": "Lift slowly with light weight and soft elbows.", "C": "Elbows still, no swinging.", "V": "Full stretch at the bottom, pause at the top.", "X": "Move slowly and keep your neck relaxed.", "P": "Squeeze glutes and breathe. Hold.", "D": "Keep your lower back controlled."]
    // Name,equipment,reps,pattern
    private static let raw = [
    "Legs": "Bodyweight squat,,15,S;Goblet squat,d,12,S;Kettlebell goblet squat,k,12,S;Back squat,b,8,S;Front squat,b,8,S;Band squat,r,15,S;Leg press,m,12,S;Hack squat,m,10,S;Reverse lunge,,10,L;Walking lunge,d,10,L;Split squat,,10,L;Bulgarian split squat,d,8,L;Step-up,d,10,L;Lateral lunge,,10,L;Leg extension,m,12,A;Leg curl,m,12,D;Standing calf raise,,20,V;Dumbbell calf raise,d,15,V",
    "Glutes": "Glute bridge,,15,G;Single-leg bridge,,10,G;Dumbbell hip thrust,dn,12,G;Barbell hip thrust,bn,10,G;Band hip thrust,r,15,G;Dumbbell Romanian deadlift,d,10,H;Barbell Romanian deadlift,b,8,H;Deadlift,b,6,H;Sumo deadlift,b,6,H;Kettlebell swing,k,15,H;Single-leg deadlift,d,8,H;Band good morning,r,15,H;Cable pull-through,c,12,H;Back extension,m,12,H",
    "Chest": "Push-up,,10,U;Incline push-up,,12,U;Decline push-up,,10,U;Close-grip push-up,,8,U;Dumbbell floor press,d,10,F;Dumbbell bench press,dn,10,F;Incline dumbbell press,dn,10,F;Barbell bench press,bn,8,F;Dumbbell fly,dn,12,F;Kettlebell floor press,k,10,F;Band chest press,r,15,F;Cable fly,c,12,F;Chest press machine,m,10,F",
    "Back": "Pull-up,p,5,O;Chin-up,p,5,O;Inverted row,b,8,R;One-arm dumbbell row,d,10,R;Chest-supported row,dn,10,R;Barbell row,b,8,R;Kettlebell row,k,10,R;Band row,r,15,R;Band pulldown,rp,12,O;Lat pulldown,c,10,O;Seated cable row,c,10,R;Machine row,m,10,R;Superman,,12,X;Bird dog,,10,X",
    "Shoulders": "Dumbbell shoulder press,d,10,O;Arnold press,d,10,O;Barbell overhead press,b,8,O;Kettlebell press,k,8,O;Pike push-up,,8,O;Band press,r,12,O;Machine shoulder press,m,10,O;Lateral raise,d,12,A;Cable lateral raise,c,12,A;Rear delt fly,d,12,A;Band pull-apart,r,15,A;Face pull,c,12,R",
    "Arms": "Dumbbell curl,d,12,C;Hammer curl,d,12,C;Incline curl,dn,10,C;Barbell curl,b,10,C;Band curl,r,15,C;Cable curl,c,12,C;Overhead triceps extension,d,12,O;Skull crusher,bn,10,F;Triceps pushdown,c,12,C;Band pushdown,r,15,C;Diamond push-up,,8,U;Kickback,d,12,R",
    "Core": "Plank,,30,P;Side plank,,20,P;Hollow hold,,20,P;Dead bug,,10,D;Reverse crunch,,12,D;Heel tap,,16,D;Hanging knee raise,p,8,D;Cable crunch,c,12,C;Pallof press,r,10,A;Russian twist,,20,C;Mountain climber,,20,U;Suitcase march,d,20,V"]

    static let builtIn: [Exercise] = muscles.flatMap { m in
        raw[m]!.split(separator: ";").map { row in
            let p = row.split(separator: ",", omittingEmptySubsequences: false).map(String.init)
            return Exercise(id: p[0], muscle: m, gear: p[1], reps: Int(p[2])!, art: art[p[3]]!, cue: cues[p[3]]!)
        }
    }
    static func title(weekday: Int) -> (name: String, note: String, focus: [String]) {
        switch weekday {
        case 2: return ("Full body A", "Warm up 5 minutes first.", ["Legs", "Chest", "Back", "Glutes", "Core"])
        case 4: return ("Full body B", "Warm up 5 minutes first.", ["Glutes", "Shoulders", "Back", "Legs", "Core"])
        case 6: return ("Full body C", "Warm up 5 minutes first.", ["Legs", "Chest", "Back", "Shoulders", "Arms"])
        case 3: return ("Cardio and core", "Walk 30 to 45 minutes.", ["Core"])
        case 7: return ("Long cardio", "45 minutes of anything you enjoy.", ["Core"])
        default: return ("Recovery", "Rest, or do the light moves below.", ["Core", "Glutes"])
        }
    }
    static func sets(week: Int) -> Int { week <= 4 ? 2 : (week <= 8 ? 3 : 4) }
    static func steps(week: Int) -> Int { week <= 4 ? 7000 : (week <= 8 ? 8500 : 10000) }
}
