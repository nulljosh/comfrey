import Foundation

// Looksmaxxing and Lifemaxxing, a short form of ios/Models/FacemaxxingData.swift for the wrist: no steps or notes.
// The web's src/data/maxxing.js and the Mac's macos/Models/FacemaxxingData.swift hold the same habits.
// `id` is what a tick is saved under, so never change or reuse one.
struct MaxxingHabit: Identifiable {
    let id: String
    let area: String
    let title: String
    let evidence: MaxxingEvidence
}

enum MaxxingEvidence: String {
    case strong = "Strong evidence"
    case some = "Some evidence"
    case little = "Little evidence"
    case taste = "Personal taste"
}

enum MaxxingTrack {
    case looks, life

    var title: String { self == .looks ? "Looksmaxxing" : "Lifemaxxing" }
    var habits: [MaxxingHabit] { self == .looks ? MaxxingData.looks : MaxxingData.life }
}

enum MaxxingData {
    static let looks: [MaxxingHabit] = [
        .init(id: "skincare", area: "Skin", title: "Three-step skincare", evidence: .strong),
        .init(id: "skin-actives", area: "Skin", title: "One active at a time", evidence: .strong),
        .init(id: "undereye", area: "Skin", title: "Tired eyes", evidence: .some),
        .init(id: "hairstyle", area: "Hair", title: "A cut that suits you", evidence: .taste),
        .init(id: "hairmaxxing", area: "Hair", title: "Keep the hair you have", evidence: .strong),
        .init(id: "teeth", area: "Teeth", title: "Clean teeth", evidence: .strong),
        .init(id: "strength", area: "Body", title: "Strength training", evidence: .strong),
        .init(id: "creatine", area: "Body", title: "Creatine, if you lift", evidence: .some),
        .init(id: "cardio", area: "Body", title: "Walk and get out of breath", evidence: .strong),
        .init(id: "diet", area: "Body", title: "Eat mostly real food", evidence: .strong),
        .init(id: "sleep", area: "Body", title: "Sleep enough", evidence: .strong),
        .init(id: "hydration", area: "Body", title: "Less puffiness", evidence: .some),
        .init(id: "face-pulls", area: "Posture", title: "Posture reset", evidence: .some),
        .init(id: "grooming", area: "Style", title: "Tidy up", evidence: .taste),
        .init(id: "clothes", area: "Style", title: "Clothes that fit", evidence: .taste),
        .init(id: "voice", area: "Style", title: "Speak clearly", evidence: .some),
        .init(id: "mewing", area: "Posture", title: "Mewing", evidence: .little),
        .init(id: "jaw-chewing", area: "Posture", title: "Hard chewing", evidence: .little),
    ]

    static let life: [MaxxingHabit] = [
        .init(id: "wake-time", area: "Energy", title: "Same wake-up time", evidence: .strong),
        .init(id: "daylight", area: "Energy", title: "Morning daylight", evidence: .some),
        .init(id: "move", area: "Energy", title: "Move every day", evidence: .strong),
        .init(id: "less-alcohol", area: "Energy", title: "Drink less", evidence: .strong),
        .init(id: "phone-bed", area: "Focus", title: "Phone out of the bedroom", evidence: .some),
        .init(id: "one-thing", area: "Focus", title: "One hour on one thing", evidence: .some),
        .init(id: "tomorrow", area: "Focus", title: "Write tomorrow's list", evidence: .some),
        .init(id: "friend", area: "People", title: "Message one friend", evidence: .strong),
        .init(id: "weekly-plan", area: "People", title: "One plan a week", evidence: .some),
        .init(id: "help", area: "People", title: "Help someone", evidence: .some),
        .init(id: "auto-save", area: "Money", title: "Save automatically", evidence: .strong),
        .init(id: "money-look", area: "Money", title: "Ten-minute money check", evidence: .some),
        .init(id: "learn", area: "Growth", title: "Learn, then test yourself", evidence: .strong),
        .init(id: "read", area: "Growth", title: "Read ten pages", evidence: .some),
        .init(id: "make", area: "Growth", title: "Make something and show it", evidence: .taste),
        .init(id: "reset", area: "Home", title: "Ten-minute reset", evidence: .taste),
        .init(id: "checkups", area: "Home", title: "Book your checkups", evidence: .strong),
        .init(id: "outside", area: "Calm", title: "Time in nature", evidence: .some),
        .init(id: "breathe", area: "Calm", title: "Five slow minutes", evidence: .some),
        .init(id: "good-things", area: "Calm", title: "Three good things", evidence: .some),
    ]
}
