import SwiftUI

enum AppColors {
    static let background = Color.white
    static let surface = Color.white
    static let mutedSurface = Color(red: 250.0 / 255.0, green: 250.0 / 255.0, blue: 250.0 / 255.0)
    static let primaryText = Color(red: 17.0 / 255.0, green: 17.0 / 255.0, blue: 17.0 / 255.0)
    static let secondaryText = Color(red: 102.0 / 255.0, green: 102.0 / 255.0, blue: 102.0 / 255.0)
    static let actionRed = Color(red: 230.0 / 255.0, green: 57.0 / 255.0, blue: 70.0 / 255.0)
    static let functionYellow = Color(red: 1.0, green: 183.0 / 255.0, blue: 3.0 / 255.0)
    static let rewardGreen = Color(red: 6.0 / 255.0, green: 214.0 / 255.0, blue: 160.0 / 255.0)
    static let border = Color(red: 240.0 / 255.0, green: 240.0 / 255.0, blue: 240.0 / 255.0)
    static let mutedFill = mutedSurface
    static let placeholder = Color(red: 244.0 / 255.0, green: 244.0 / 255.0, blue: 244.0 / 255.0)
    static let overlay = Color.black.opacity(0.08)
}

enum AppSpacing {
    static let page: CGFloat = 20
    static let section: CGFloat = 20
    static let card: CGFloat = 16
    static let item: CGFloat = 10
    static let radius: CGFloat = 20
    static let smallRadius: CGFloat = 12
    static let tileRadius: CGFloat = 16
}

enum AppShadow {
    static let card = Color.black.opacity(0.035)
    static let floating = Color.black.opacity(0.06)
}

enum AppFonts {
    static func display(_ size: CGFloat, weight: Font.Weight = .semibold) -> Font {
        .system(size: size, weight: weight, design: .default)
    }

    static func body(_ size: CGFloat, weight: Font.Weight = .regular) -> Font {
        .system(size: size, weight: weight, design: .default)
    }
}

struct SurfaceCardModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .background(AppColors.surface)
            .clipShape(RoundedRectangle(cornerRadius: AppSpacing.radius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: AppSpacing.radius, style: .continuous)
                    .stroke(AppColors.border, lineWidth: 1)
            )
            .shadow(color: AppShadow.card, radius: 12, x: 0, y: 4)
    }
}

struct TileCardModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .background(AppColors.surface)
            .clipShape(RoundedRectangle(cornerRadius: AppSpacing.tileRadius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: AppSpacing.tileRadius, style: .continuous)
                    .stroke(AppColors.border, lineWidth: 1)
            )
    }
}

extension View {
    func surfaceCard() -> some View {
        modifier(SurfaceCardModifier())
    }

    func tileCard() -> some View {
        modifier(TileCardModifier())
    }
}

struct PrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(AppFonts.body(16, weight: .semibold))
            .foregroundStyle(Color.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(
                RoundedRectangle(cornerRadius: AppSpacing.smallRadius, style: .continuous)
                    .fill(AppColors.actionRed.opacity(configuration.isPressed ? 0.88 : 1.0))
            )
            .scaleEffect(configuration.isPressed ? 0.99 : 1.0)
            .animation(.easeOut(duration: 0.16), value: configuration.isPressed)
    }
}

struct SecondaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(AppFonts.body(15, weight: .semibold))
            .foregroundStyle(AppColors.primaryText)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(
                RoundedRectangle(cornerRadius: AppSpacing.smallRadius, style: .continuous)
                    .fill(AppColors.mutedFill)
            )
            .overlay(
                RoundedRectangle(cornerRadius: AppSpacing.smallRadius, style: .continuous)
                    .stroke(AppColors.border, lineWidth: 1)
            )
            .opacity(configuration.isPressed ? 0.85 : 1.0)
    }
}

struct QuietButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(AppFonts.body(14, weight: .semibold))
            .foregroundStyle(AppColors.primaryText)
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: AppSpacing.smallRadius, style: .continuous)
                    .fill(AppColors.mutedSurface.opacity(configuration.isPressed ? 0.85 : 1.0))
            )
            .overlay(
                RoundedRectangle(cornerRadius: AppSpacing.smallRadius, style: .continuous)
                    .stroke(AppColors.border, lineWidth: 1)
            )
    }
}
