import SwiftUI

/// The three screens a new account sees. The first two match the web's src/components/Welcome.jsx.
/// The Mac has no interaction checker, so the third is about lab results instead.
let healstackOnboardingSlides = [
    OnboardingSlide(symbol: "face.smiling",
                    title: "A few small habits",
                    body: "Three are picked to start you off. A missed day is just a missed day."),
    OnboardingSlide(symbol: "hand.raised.fingers.spread",
                    title: "Points to press",
                    body: "Click a zone on the foot or the hand to see where and how."),
    OnboardingSlide(symbol: "cross.vial",
                    title: "Your lab results",
                    body: "Type in your numbers and see which ones are outside the normal range."),
]
