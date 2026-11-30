import SwiftUI

enum PawPalColors {
    // This paper color matches the original PDF wordmark background exactly.
    static let background = Color(red: 251 / 255, green: 247 / 255, blue: 238 / 255)
    static let surface = Color(red: 255 / 255, green: 253 / 255, blue: 248 / 255)
    static let darkGreen = Color(red: 43 / 255, green: 103 / 255, blue: 78 / 255)
    static let mutedGreen = Color(red: 82 / 255, green: 105 / 255, blue: 88 / 255)
    static let completedGreen = darkGreen
    static let pendingBrown = Color(red: 121 / 255, green: 87 / 255, blue: 35 / 255)
    static let gold = Color(red: 229 / 255, green: 186 / 255, blue: 105 / 255)
    static let onPrimary = surface
}

struct PawPalBrand: View {
    var stacked = false
    var showsTrail = true

    var body: some View {
        VStack(spacing: 0) {
            Image("PawPalWordmark")
                .resizable()
                .scaledToFit()
                .frame(width: stacked ? 245 : 145, height: stacked ? 85 : 52)
                .accessibilityLabel("PawPal")
            if stacked && showsTrail {
                Image("PawPalTrail")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 148, height: 38)
                    .accessibilityHidden(true)
            }
        }
    }
}

struct PawPalPrimaryButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(.headline, design: .rounded))
            .frame(maxWidth: .infinity, minHeight: 54)
            .foregroundStyle(PawPalColors.onPrimary)
            .background(PawPalColors.darkGreen.opacity(isEnabled ? 1 : 0.5))
            .clipShape(RoundedRectangle(cornerRadius: 18))
            .opacity(configuration.isPressed ? 0.8 : 1)
    }
}

extension View {
    func pawPalCard() -> some View {
        padding(20)
            .background(PawPalColors.surface)
            .clipShape(RoundedRectangle(cornerRadius: 24))
            .overlay(RoundedRectangle(cornerRadius: 24).stroke(PawPalColors.darkGreen.opacity(0.06), lineWidth: 1))
            .shadow(color: PawPalColors.darkGreen.opacity(0.05), radius: 12, y: 5)
    }

    func pawPalField() -> some View {
        padding(14)
            .background(PawPalColors.background)
            .clipShape(RoundedRectangle(cornerRadius: 14))
            .overlay(RoundedRectangle(cornerRadius: 14).stroke(PawPalColors.mutedGreen.opacity(0.25), lineWidth: 1))
    }
}
