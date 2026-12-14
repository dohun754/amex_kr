import SwiftUI

enum Theme {
    static let paper = Color(red: 0.965, green: 0.953, blue: 0.933)
    static let card = Color.white
    static let ink = Color(red: 0.145, green: 0.125, blue: 0.105)
    static let mute = Color(red: 0.42, green: 0.38, blue: 0.33)
    static let line = Color(red: 0.86, green: 0.82, blue: 0.76)
    static let metal = Color(red: 0.42, green: 0.36, blue: 0.30)
    static let good = Color(red: 0.16, green: 0.40, blue: 0.30)
    static let warn = Color(red: 0.62, green: 0.32, blue: 0.16)
}

struct CardSurface: ViewModifier {
    func body(content: Content) -> some View {
        content
            .background(Theme.card, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(Theme.line, lineWidth: 1)
            )
    }
}

extension View {
    func cardSurface() -> some View {
        modifier(CardSurface())
    }
}

struct PerkChips: View {
    let perks: [Perk]

    var body: some View {
        FlowChips(items: perks.map(\.title))
    }
}

struct FlowChips: View {
    let items: [String]

    var body: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 88), spacing: 6)], alignment: .leading, spacing: 6) {
            ForEach(items, id: \.self) { item in
                Text(item)
                    .font(.caption.weight(.medium))
                    .foregroundStyle(Theme.ink)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Theme.paper, in: Capsule())
            }
        }
    }
}
