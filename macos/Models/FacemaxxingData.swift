import Foundation

// Looksmaxxing and Lifemaxxing, the same habits as the web's src/data/maxxing.js and the iPhone's
// ios/Models/FacemaxxingData.swift. Change all three together, and the Watch's short list in ios/watchos/Models.
// `id` is what a tick is saved under, so never change or reuse one.
struct MaxxingHabit: Identifiable, Hashable {
    let id: String
    let area: String
    let title: String
    let effort: String
    let evidence: MaxxingEvidence
    let summary: String
    let steps: [String]
    let note: String
}

enum MaxxingEvidence: String {
    case strong = "Strong evidence"
    case some = "Some evidence"
    case little = "Little evidence"
    case taste = "Personal taste"
}

struct MaxxingSkip: Hashable {
    let what: String
    let why: String
}

enum MaxxingTrack: String {
    case looks, life

    static let maxPlan = 5

    var title: String { self == .looks ? "Looksmaxxing" : "Lifemaxxing" }
    var intro: String { self == .looks ? "Look like yourself on a good day." : "A few small things, done most days." }
    var starter: [String] { self == .looks ? ["skincare", "sleep", "teeth"] : ["wake-time", "move", "friend"] }
    var habits: [MaxxingHabit] { self == .looks ? MaxxingData.looks : MaxxingData.life }
    var skip: [MaxxingSkip] { self == .looks ? MaxxingData.looksSkip : MaxxingData.lifeSkip }
}

enum MaxxingData {
    static let looks: [MaxxingHabit] = [
        .init(id: "skincare", area: "Skin", title: "Three-step skincare", effort: "5 min a day", evidence: .strong,
              summary: "Wash, moisturize, sunscreen. It beats a shelf of products.",
              steps: [
                "Morning: gentle cleanser, moisturizer, then sunscreen, SPF 30 or higher",
                "Night: gentle cleanser, moisturizer",
                "Top up sunscreen every two hours outdoors",
                "Give a new product six weeks before judging it",
              ],
              note: "Sun causes most of the visible ageing on your face, so sunscreen does more than anything else here."),
        .init(id: "skin-actives", area: "Skin", title: "One active at a time", effort: "Nightly", evidence: .strong,
              summary: "A retinoid for acne and texture, added slowly.",
              steps: [
                "Get the three-step routine steady for a month first",
                "Start adapalene 0.1% two nights a week, and build up over eight weeks",
                "If your skin stings or peels, go back a step",
                "Never start two new products in the same month",
              ],
              note: "Don't use retinoids if you're pregnant or trying to be. A pharmacist can check the rest of what you use."),
        .init(id: "undereye", area: "Skin", title: "Tired eyes", effort: "2 min a day", evidence: .some,
              summary: "Sleep, allergies and a cold compress before any eye cream.",
              steps: [
                "Hold a cold, damp cloth on closed eyes for two minutes",
                "Treat allergies if your eyes itch",
                "Try an extra pillow if you wake up puffy",
              ],
              note: "Many dark circles are shadow or family traits. That is normal, and no cream changes it much."),
        .init(id: "hairstyle", area: "Hair", title: "A cut that suits you", effort: "Every 4 to 8 weeks", evidence: .taste,
              summary: "The fastest change on this list.",
              steps: [
                "Save two photos of cuts you like on hair like yours",
                "Ask the barber or stylist what they would change",
                "Book the next one before you leave",
              ],
              note: "Learn one way to style it that takes under five minutes, or you will stop doing it."),
        .init(id: "hairmaxxing", area: "Hair", title: "Keep the hair you have", effort: "Daily", evidence: .strong,
              summary: "Treating hair loss early works better than treating it late.",
              steps: [
                "Take one photo of your hairline and crown every three months, in the same light",
                "If it's thinning, ask a pharmacist or doctor about minoxidil",
                "Ask a doctor before finasteride, and about its side effects",
                "See a doctor soon for sudden or patchy loss",
              ],
              note: "Keep minoxidil away from cats. Even a little can kill them."),
        .init(id: "teeth", area: "Teeth", title: "Clean teeth", effort: "5 min a day", evidence: .strong,
              summary: "Brush twice, clean between them once, see a dentist.",
              steps: [
                "Brush for two minutes, morning and night, with fluoride toothpaste",
                "Floss or use small brushes once a day",
                "See a dentist as often as they suggest",
                "Ask them before whitening, or about a bite that bothers you",
              ],
              note: "Whitening can sting. Stop if it does."),
        .init(id: "strength", area: "Body", title: "Strength training", effort: "2 or 3 times a week", evidence: .strong,
              summary: "Changes how you stand, move and fill a shirt.",
              steps: [
                "Pick five moves: squat, hinge, push, pull, carry",
                "Two or three sets each, stopping a couple of reps before you fail",
                "Add a little weight when it gets easy",
                "Rest a day between sessions",
              ],
              note: "New to it? One session with a trainer is worth a month of videos."),
        .init(id: "creatine", area: "Body", title: "Creatine, if you lift", effort: "Daily", evidence: .some,
              summary: "A small boost to strength and muscle. Only worth it if you train.",
              steps: [
                "Get two or three strength days a week steady first",
                "Pick plain creatine monohydrate, tested by a third party",
                "Follow the label. More is not better",
                "Skip the blends and pre-workouts",
              ],
              note: "Ask a doctor first if you are under 18, pregnant, have kidney trouble or take medicine. You may hold a little extra water, and that is normal."),
        .init(id: "cardio", area: "Body", title: "Walk and get out of breath", effort: "150 min a week", evidence: .strong,
              summary: "Good for your heart, sleep and mood.",
              steps: [
                "Walk fast enough that you can talk but not sing",
                "Aim for 150 minutes across the week, in any size pieces",
                "Swap in 75 harder minutes if you like",
              ],
              note: "Some is much better than none. Start with ten minutes."),
        .init(id: "diet", area: "Body", title: "Eat mostly real food", effort: "Daily", evidence: .strong,
              summary: "Enough food, enough protein, plenty of plants.",
              steps: [
                "Fill half the plate with vegetables or fruit",
                "Have some protein at each meal",
                "Drink water when you are thirsty",
                "Keep the foods you love. Just not all day",
              ],
              note: "No target weight here on purpose. If food or your weight takes up a lot of your day, talk to a doctor. It's common, and help works."),
        .init(id: "sleep", area: "Body", title: "Sleep enough", effort: "Nightly", evidence: .strong,
              summary: "People really do look healthier and more awake after a full night.",
              steps: [
                "Seven to nine hours, eight to ten if you are a teenager",
                "Same bedtime most nights",
                "Dark, cool and quiet room",
                "Any position you sleep well in is fine",
              ],
              note: "Loud snoring, or waking up gasping, is worth a doctor visit."),
        .init(id: "hydration", area: "Body", title: "Less puffiness", effort: "Daily", evidence: .some,
              summary: "Cutting back on salt and alcohol shows by the next morning.",
              steps: [
                "Drink less alcohol, or none",
                "Go easy on salty takeout the night before something important",
                "Drink water as you normally would. More is not better",
              ],
              note: "Swelling that stays, or is only on one side, needs a doctor."),
        .init(id: "face-pulls", area: "Posture", title: "Posture reset", effort: "5 min a day", evidence: .some,
              summary: "Stronger upper back, looser chest, head up.",
              steps: [
                "Ten chin tucks, held for five seconds",
                "Fifteen band pull-aparts",
                "Stretch your chest in a doorway for 30 seconds a side",
                "Get up from your desk once an hour",
              ],
              note: "There is no perfect posture. Moving often matters more than sitting straight."),
        .init(id: "grooming", area: "Style", title: "Tidy up", effort: "Weekly", evidence: .taste,
              summary: "Nails, brows, facial hair and a scent people have to lean in for.",
              steps: [
                "Trim and clean your nails",
                "Tidy brows and facial hair, or leave them if you like them",
                "Deodorant daily, one spray of anything else",
              ],
              note: "Small and cheap, and people notice."),
        .init(id: "clothes", area: "Style", title: "Clothes that fit", effort: "Once a season", evidence: .taste,
              summary: "Fit matters more than price.",
              steps: [
                "Try on everything you own and set aside what does not fit",
                "Get two good things altered instead of buying five",
                "Keep one outfit ready that always works",
              ],
              note: "Dress for the body you have today, not a later one."),
        .init(id: "voice", area: "Style", title: "Speak clearly", effort: "10 min a week", evidence: .some,
              summary: "Slower, with real pauses.",
              steps: [
                "Record yourself reading one page",
                "Listen back once and pick one thing to fix",
                "Pause instead of saying \"um\"",
              ],
              note: "Everyone dislikes their own recording. It fades by the third one."),
        .init(id: "mewing", area: "Posture", title: "Mewing", effort: "All day", evidence: .little,
              summary: "Resting your tongue on the roof of your mouth. Popular, not proven.",
              steps: [
                "If you like it, rest your tongue there gently with lips closed",
                "Never push hard or clench",
                "Stop if your jaw or teeth hurt",
              ],
              note: "No good study shows it changes an adult jaw. For a bite problem, see an orthodontist."),
        .init(id: "jaw-chewing", area: "Posture", title: "Hard chewing", effort: "Now and then", evidence: .little,
              summary: "Can grow the jaw muscle a little. Can also hurt the joint.",
              steps: [
                "Keep it to a few minutes, on both sides",
                "Skip it if you clench, grind or get jaw clicks",
                "Stop at the first ache",
              ],
              note: "Most dentists would tell you to skip this one."),
    ]

    static let life: [MaxxingHabit] = [
        .init(id: "wake-time", area: "Energy", title: "Same wake-up time", effort: "Daily", evidence: .strong,
              summary: "The habit that makes the other ones easier.",
              steps: [
                "Pick a time you can keep on weekends too, give or take an hour",
                "Get out of bed when it rings",
                "Go to bed when you are sleepy, early enough for a full night",
              ],
              note: "It does not have to be early. It has to be the same."),
        .init(id: "daylight", area: "Energy", title: "Morning daylight", effort: "10 min a day", evidence: .some,
              summary: "Light early in the day helps you sleep at night.",
              steps: [
                "Go outside within an hour or two of waking",
                "Ten minutes on a bright day, longer when it is grey",
                "Never look at the sun",
              ],
              note: "Pair it with coffee or the dog and it takes no willpower."),
        .init(id: "move", area: "Energy", title: "Move every day", effort: "20 min a day", evidence: .strong,
              summary: "As close to a cure-all as anything gets.",
              steps: [
                "Pick something you would do even if it did nothing for you",
                "Tie it to a time or a place",
                "On a bad day do five minutes and count it",
              ],
              note: "Two strength days a week round it out."),
        .init(id: "less-alcohol", area: "Energy", title: "Drink less", effort: "Weekly", evidence: .strong,
              summary: "Better sleep, clearer mornings, lower risk.",
              steps: [
                "Choose your alcohol-free days ahead of time",
                "Have something else you like in the fridge",
                "Skip the drink you were not going to enjoy anyway",
              ],
              note: "If you drink heavily every day, see a doctor before stopping. Quitting suddenly can be dangerous."),
        .init(id: "phone-bed", area: "Focus", title: "Phone out of the bedroom", effort: "Nightly", evidence: .some,
              summary: "Better sleep, and your morning back.",
              steps: [
                "Charge it in another room",
                "Buy a cheap alarm clock",
                "Leave a book where the phone used to be",
              ],
              note: "If you must keep it close for family, put it across the room with only calls allowed."),
        .init(id: "one-thing", area: "Focus", title: "One hour on one thing", effort: "1 hour a day", evidence: .some,
              summary: "One task, no tabs, before the day gets loud.",
              steps: [
                "Choose the task the night before",
                "Phone in another room",
                "Work until the hour ends, then stop and rest",
              ],
              note: "Switching between tasks costs more time than it feels like."),
        .init(id: "tomorrow", area: "Focus", title: "Write tomorrow's list", effort: "5 min a night", evidence: .some,
              summary: "Three things. Then your head can let go of them.",
              steps: [
                "Write the three things that matter tomorrow",
                "Put the hardest one first",
                "Close the notebook",
              ],
              note: "In one sleep lab study, people who wrote their to-do list at bedtime fell asleep faster."),
        .init(id: "friend", area: "People", title: "Message one friend", effort: "2 min a day", evidence: .strong,
              summary: "Close friends are tied to a longer, happier life.",
              steps: [
                "Pick someone you have been meaning to write to",
                "Say one real thing, not just \"hey\"",
                "Suggest a day to meet",
              ],
              note: "People are usually happier to hear from you than you expect."),
        .init(id: "weekly-plan", area: "People", title: "One plan a week", effort: "Weekly", evidence: .some,
              summary: "Something in person, on the calendar.",
              steps: [
                "Keep it easy: a walk, a meal, a game",
                "Make it repeat so nobody has to organize it",
                "Go even when you feel like cancelling",
              ],
              note: "New in town? Go to the same club or class every week. Seeing the same people is what makes friends."),
        .init(id: "help", area: "People", title: "Help someone", effort: "Weekly", evidence: .some,
              summary: "Good for them, and usually for you.",
              steps: [
                "Offer one specific thing, like a ride or dinner",
                "Do it without keeping score",
                "If you like it, volunteer somewhere regular",
              ],
              note: "Leave some for yourself. Helping should not empty you out."),
        .init(id: "auto-save", area: "Money", title: "Save automatically", effort: "Once", evidence: .strong,
              summary: "Set it up once and it works without willpower.",
              steps: [
                "Set a transfer for the day you get paid, even a small one",
                "Build up one month of costs first",
                "Take any employer match, it is part of your pay",
                "Pay off high-interest debt before investing",
              ],
              note: "General tips, not financial advice."),
        .init(id: "money-look", area: "Money", title: "Ten-minute money check", effort: "Weekly", evidence: .some,
              summary: "Look at it before it surprises you.",
              steps: [
                "Open your accounts and read the last week",
                "Cancel one thing you do not use",
                "Write down any bill coming up",
              ],
              note: "If debt is keeping you up, a non-profit credit counsellor is free or cheap."),
        .init(id: "learn", area: "Growth", title: "Learn, then test yourself", effort: "20 min a day", evidence: .strong,
              summary: "Recalling something sticks far better than rereading it.",
              steps: [
                "Study for fifteen minutes",
                "Close the book and write down what you remember",
                "Check it, then come back in a few days",
              ],
              note: "Spread it out. Four short sessions beat one long one."),
        .init(id: "read", area: "Growth", title: "Read ten pages", effort: "15 min a day", evidence: .some,
              summary: "About a dozen books a year.",
              steps: [
                "Read what you enjoy, not what you should",
                "Quit books you do not like",
                "Keep the next one ready",
              ],
              note: "Audiobooks count."),
        .init(id: "make", area: "Growth", title: "Make something and show it", effort: "Weekly", evidence: .taste,
              summary: "A meal, a song, an app, a shelf.",
              steps: [
                "Make it small enough to finish this week",
                "Show one person",
                "Start the next one",
              ],
              note: "Finished and rough beats perfect and hidden."),
        .init(id: "reset", area: "Home", title: "Ten-minute reset", effort: "Nightly", evidence: .taste,
              summary: "Wake up to a clear counter.",
              steps: [
                "Set a timer for ten minutes",
                "Dishes, surfaces, clothes",
                "Stop when it rings",
              ],
              note: "Ten minutes a night saves you a Saturday."),
        .init(id: "checkups", area: "Home", title: "Book your checkups", effort: "Once a year", evidence: .strong,
              summary: "Doctor, dentist, eyes, vaccines.",
              steps: [
                "Ask which checks make sense at your age",
                "Book the next one before you leave",
                "Keep results here, under Lab Results",
              ],
              note: "Do not wait for the yearly visit if something is wrong now."),
        .init(id: "outside", area: "Calm", title: "Time in nature", effort: "2 hours a week", evidence: .some,
              summary: "A park counts.",
              steps: [
                "Pick a green place close to home",
                "Go for twenty minutes, most days",
                "Leave the headphones off once in a while",
              ],
              note: "A large English study linked two hours a week outdoors with feeling better."),
        .init(id: "breathe", area: "Calm", title: "Five slow minutes", effort: "5 min a day", evidence: .some,
              summary: "Slow breathing settles your body quickly.",
              steps: [
                "Breathe in through your nose for four seconds",
                "Breathe out for six",
                "Keep going for five minutes, and stop if you feel dizzy",
              ],
              note: "If you've felt low or on edge most days for two weeks, please tell a doctor. In Canada and the US you can call or text 988 any time."),
        .init(id: "good-things", area: "Calm", title: "Three good things", effort: "3 min a night", evidence: .some,
              summary: "Write down what went right, and why.",
              steps: [
                "Three things, big or tiny",
                "Add one line on why each happened",
                "Skip nights when it feels forced",
              ],
              note: "A few times a week seems to work as well as every night."),
    ]

    static let looksSkip: [MaxxingSkip] = [
        .init(what: "Bone smashing", why: "It breaks things. It does not build a jaw."),
        .init(what: "Mouth taping", why: "Can be dangerous if you have a blocked nose or sleep apnea."),
        .init(what: "Steroids, peptides or hormones without a doctor", why: "Unknown doses, real harm."),
        .init(what: "Injecting anything yourself", why: "Filler in the wrong place can blind you."),
        .init(what: "Tanning shots and nasal sprays",
              why: "Not approved, and they can change moles in ways that hide skin cancer. Use a self-tanner."),
        .init(what: "Stimulants to stay thin", why: "They are addictive, and you lose muscle along with everything else."),
        .init(what: "Strong acne pills without a doctor",
              why: "Isotretinoin works, but it can cause severe birth defects and needs a doctor watching."),
        .init(what: "Starving or drying out", why: "You lose muscle, hair and sleep."),
        .init(what: "Rating your face",
              why: "No number is real. If your looks are on your mind most of the day, tell a doctor. It is common and treatable."),
    ]

    static let lifeSkip: [MaxxingSkip] = [
        .init(what: "Waking at 5 a.m. on five hours of sleep", why: "The sleep was worth more."),
        .init(what: "Doing all of it at once", why: "Three habits that last beat twenty that do not."),
        .init(what: "Courses that promise fast money", why: "The course is how they make the money."),
        .init(what: "Cutting everyone off", why: "You need people more than you need a routine."),
    ]
}
