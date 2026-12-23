import SwiftUI
import UIKit

/// Two inks on paper: cobalt for the app, tangerine for what needs attention.
enum Theme {
    static let paper = adaptive(light: 0xEEF1F6, dark: 0x0E1326)
    static let card = adaptive(light: 0xFFFFFF, dark: 0x1A2140)
    static let text = adaptive(light: 0x141B3C, dark: 0xF1F3FB)
    static let muted = adaptive(light: 0x565E7E, dark: 0xA9B1D0)
    static let line = adaptive(light: 0xCBD2E2, dark: 0x3A4470)
    static let ink = adaptive(light: 0x2340C8, dark: 0x93A6FF)
    /// Text and symbols placed on top of `ink`.
    static let onInk = adaptive(light: 0xFFFFFF, dark: 0x0E1326)
    static let tangerine = adaptive(light: 0xFF7A3D, dark: 0xFF8A54)
    /// Text and symbols placed on top of `tangerine`.
    static let onTangerine = adaptive(light: 0x141B3C, dark: 0x0E1326)
    /// A deeper tangerine that is readable as small text.
    static let alert = adaptive(light: 0xB23A08, dark: 0xFF9E70)

    static func heading(_ style: Font.TextStyle) -> Font {
        .system(style, weight: .heavy).width(.expanded)
    }

    private static func adaptive(light: UInt32, dark: UInt32) -> Color {
        Color(uiColor: UIColor { traits in
            UIColor(hex: traits.userInterfaceStyle == .dark ? dark : light)
        })
    }
}

private extension UIColor {
    convenience init(hex: UInt32) {
        self.init(red: CGFloat((hex >> 16) & 0xFF) / 255,
                  green: CGFloat((hex >> 8) & 0xFF) / 255,
                  blue: CGFloat(hex & 0xFF) / 255,
                  alpha: 1)
    }
}

extension View {
    /// The shared look of a row inside a `List`: no separator, no default background, even margins.
    func plainRow(top: CGFloat = 5, bottom: CGFloat = 5) -> some View {
        listRowSeparator(.hidden)
            .listRowBackground(Color.clear)
            .listRowInsets(EdgeInsets(top: top, leading: 20, bottom: bottom, trailing: 20))
    }
}

/// The square "+" button in the corner of both screens.
struct AddButton: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: "plus")
                .font(.title2.weight(.heavy))
                .foregroundStyle(Theme.onTangerine)
                .frame(width: 60, height: 60)
                .background(Theme.tangerine, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        }
        .buttonStyle(.plain)
        .shadow(color: .black.opacity(0.18), radius: 8, y: 4)
        .padding(20)
        .accessibilityLabel("Add task")
        .accessibilityIdentifier("addTask")
    }
}
