//
//  Theme.swift
//  Cubby
//
//  Quiet product surfaces: warm canvas, white cards, one blue accent,
//  and lightweight Markdown rendering for memo bodies.
//

import SwiftUI
import UIKit

enum Theme {
    static let accent = Color(red: 0.231, green: 0.510, blue: 0.965)   // #3B82F6
    static let accentSoft = Color(red: 0.231, green: 0.510, blue: 0.965).opacity(0.12)
    static let cubby = "🗃️"

    static let canvas = Color.adaptive(light: rgb(0.965, 0.961, 0.957), dark: rgb(0.067, 0.067, 0.075))
    static let surface = Color.adaptive(light: .white, dark: rgb(0.102, 0.102, 0.114))
    static let well = Color.adaptive(light: rgb(0.937, 0.933, 0.925), dark: rgb(0.145, 0.145, 0.157))
    static let ink = Color.adaptive(light: rgb(0.149, 0.149, 0.157), dark: rgb(0.925, 0.925, 0.933))
    static let inkSecondary = Color.adaptive(light: rgb(0.478, 0.478, 0.490), dark: rgb(0.616, 0.616, 0.631))
    static let inkFaint = Color.adaptive(light: rgb(0.604, 0.604, 0.616), dark: rgb(0.424, 0.424, 0.439))
    static let line = Color.adaptive(light: Color.black.opacity(0.06), dark: Color.white.opacity(0.08))
    static let icon = Color.adaptive(light: rgb(0.439, 0.439, 0.455), dark: rgb(0.604, 0.604, 0.627))

    static let cardRadius: CGFloat = 18
    static let controlRadius: CGFloat = 12

    /// Renders inline Markdown (bold, italic, links, code) while preserving
    /// line breaks. Good enough for short memos; swap in a full block
    /// renderer later for headings / code blocks / task lists.
    static func markdown(_ text: String) -> AttributedString {
        let opts = AttributedString.MarkdownParsingOptions(
            interpretedSyntax: .inlineOnlyPreservingWhitespace
        )
        return (try? AttributedString(markdown: text, options: opts)) ?? AttributedString(text)
    }

    static func relative(_ date: Date?) -> String {
        guard let date else { return "" }
        let f = RelativeDateTimeFormatter()
        f.unitsStyle = .abbreviated
        return f.localizedString(for: date, relativeTo: Date())
    }

    static func avatarColor(for handle: String) -> Color {
        let palette: [Color] = [
            Color(red: 0.35, green: 0.48, blue: 0.72),
            Color(red: 0.42, green: 0.55, blue: 0.48),
            Color(red: 0.62, green: 0.46, blue: 0.40),
            Color(red: 0.48, green: 0.42, blue: 0.64),
            Color(red: 0.38, green: 0.52, blue: 0.62),
        ]
        let hash = handle.unicodeScalars.reduce(0) { ($0 &* 31) &+ Int($1.value) }
        return palette[abs(hash) % palette.count]
    }

    private static func rgb(_ r: Double, _ g: Double, _ b: Double) -> Color {
        Color(red: r, green: g, blue: b)
    }
}

extension Color {
    static func adaptive(light: Color, dark: Color) -> Color {
        Color(UIColor { traits in
            traits.userInterfaceStyle == .dark ? UIColor(dark) : UIColor(light)
        })
    }
}

/// Soft card used for memos, login, and grouped settings.
struct CardBackground: ViewModifier {
    var radius: CGFloat = Theme.cardRadius

    func body(content: Content) -> some View {
        content
            .background(Theme.surface, in: RoundedRectangle(cornerRadius: radius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .strokeBorder(Theme.line, lineWidth: 1)
            )
            .shadow(color: Color.black.opacity(0.04), radius: 10, y: 4)
    }
}

extension View {
    func cubbyCard(radius: CGFloat = Theme.cardRadius) -> some View {
        modifier(CardBackground(radius: radius))
    }
}

/// The compose call-to-action. Still a capsule, quieter shadow.
struct MemoButtonStyle: ButtonStyle {
    var fillsWidth = false

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline.weight(.semibold))
            .foregroundStyle(.white)
            .frame(maxWidth: fillsWidth ? .infinity : nil)
            .padding(.horizontal, 18)
            .padding(.vertical, 13)
            .background(
                Capsule().fill(Theme.accent)
                    .shadow(color: Theme.accent.opacity(0.28), radius: 12, y: 6)
            )
            .scaleEffect(configuration.isPressed ? 0.96 : 1.0)
            .animation(.spring(response: 0.28, dampingFraction: 0.7), value: configuration.isPressed)
    }
}

/// Small pill used for tags, visibility, and reactions.
struct Pill: View {
    let text: String
    var systemImage: String? = nil
    var emphasized: Bool = false

    var body: some View {
        HStack(spacing: 4) {
            if let systemImage { Image(systemName: systemImage) }
            Text(text)
        }
        .font(.caption.weight(.semibold))
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .background(emphasized ? Theme.accent : Theme.well, in: Capsule())
        .foregroundStyle(emphasized ? Color.white : Theme.inkSecondary)
    }
}

/// Initials disc for a memo author.
struct Avatar: View {
    let handle: String
    var size: CGFloat = 32

    private var initials: String {
        let trimmed = handle.trimmingCharacters(in: CharacterSet(charactersIn: "@"))
        let parts = trimmed.split(whereSeparator: { !$0.isLetter && !$0.isNumber })
        if parts.count >= 2 {
            return String(parts[0].prefix(1) + parts[1].prefix(1)).uppercased()
        }
        return String(trimmed.prefix(2)).uppercased()
    }

    var body: some View {
        Text(initials)
            .font(.system(size: size * 0.36, weight: .semibold))
            .foregroundStyle(.white)
            .frame(width: size, height: size)
            .background(Theme.avatarColor(for: handle), in: Circle())
            .accessibilityHidden(true)
    }
}
