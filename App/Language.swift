import SwiftUI
import UIKit

enum AppLanguage: String, CaseIterable {
    case arabic = "ar"
    case english = "en"

    var isArabic: Bool { self == .arabic }
    var direction: LayoutDirection { isArabic ? .rightToLeft : .leftToRight }
    var locale: Locale { Locale(identifier: rawValue) }
    func text(_ arabic: String, _ english: String) -> String { isArabic ? arabic : english }
}

enum Palette {
    static let teal = Color(red: 0.035, green: 0.29, blue: 0.27)
    static let actionTint = Color(uiColor: UIColor { $0.userInterfaceStyle == .dark ? UIColor(red: 0.57, green: 0.86, blue: 0.77, alpha: 1) : UIColor(red: 0.035, green: 0.29, blue: 0.27, alpha: 1) })
    static let muted = Color(uiColor: UIColor { $0.userInterfaceStyle == .dark ? UIColor(red: 0.75, green: 0.80, blue: 0.79, alpha: 1) : UIColor(red: 0.28, green: 0.30, blue: 0.30, alpha: 1) })
    static let tealLight = Color(red: 0.77, green: 0.91, blue: 0.86)
    static let accent = Color(red: 0.86, green: 0.93, blue: 0.55)
    static let cream = Color(uiColor: UIColor { $0.userInterfaceStyle == .dark ? UIColor(red: 0.055, green: 0.085, blue: 0.085, alpha: 1) : UIColor(red: 0.97, green: 0.96, blue: 0.93, alpha: 1) })
    static let card = Color(uiColor: .secondarySystemGroupedBackground)
    static let ink = Color.primary
    static let amber = Color(uiColor: UIColor { $0.userInterfaceStyle == .dark ? UIColor(red: 1, green: 0.78, blue: 0.39, alpha: 1) : UIColor(red: 0.43, green: 0.26, blue: 0.035, alpha: 1) })
}

struct BrandMark: View {
    var size: CGFloat = 44
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: size * 0.3).fill(Palette.accent)
            Circle().trim(from: 0.10, to: 0.84).stroke(Palette.teal, style: StrokeStyle(lineWidth: size * 0.095, lineCap: .round))
                .rotationEffect(.degrees(-45)).padding(size * 0.24)
            Circle().fill(Palette.teal).frame(width: size * 0.12, height: size * 0.12).offset(x: size * 0.19, y: size * 0.19)
        }
        .frame(width: size, height: size).accessibilityHidden(true)
    }
}

struct FilledAction: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label.font(.headline).frame(maxWidth: .infinity, minHeight: 50)
            .foregroundStyle(.white).background(Palette.teal.opacity(configuration.isPressed ? 0.8 : 1), in: RoundedRectangle(cornerRadius: 16))
    }
}

struct Surface<Content: View>: View {
    @ViewBuilder var content: Content
    var body: some View {
        VStack(alignment: .leading, spacing: 16) { content }
            .frame(maxWidth: .infinity, alignment: .leading).padding(20)
            .background(Palette.card, in: RoundedRectangle(cornerRadius: 24))
    }
}

struct InfoRow: View {
    let symbol: String
    let title: String
    let detail: String
    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            Image(systemName: symbol).font(.title3).foregroundStyle(Palette.teal)
                .frame(width: 40, height: 40).background(Palette.tealLight, in: RoundedRectangle(cornerRadius: 12)).accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 5) {
                Text(title).font(.headline)
                Text(detail).font(.subheadline).foregroundStyle(Palette.muted).fixedSize(horizontal: false, vertical: true)
            }
        }.accessibilityElement(children: .combine)
    }
}
