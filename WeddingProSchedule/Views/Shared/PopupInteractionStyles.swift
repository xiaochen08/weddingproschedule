import SwiftUI

struct PopupCardButtonStyle: ButtonStyle {
    var tint: Color
    var cornerRadius: CGFloat = AppSpacing.tileRadius

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.948 : 1.0)
            .offset(y: configuration.isPressed ? 2 : 0)
            .overlay {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(tint.opacity(configuration.isPressed ? 0.28 : 0.0), lineWidth: 1.5)
            }
            .overlay {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(tint.opacity(configuration.isPressed ? 0.055 : 0.0))
            }
            .shadow(color: tint.opacity(configuration.isPressed ? 0.12 : 0.0), radius: 14, x: 0, y: 8)
            .animation(AnimationTokens.cardPress, value: configuration.isPressed)
    }
}

struct PopupPrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(AppFonts.body(16, weight: .semibold))
            .foregroundStyle(Color.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(
                RoundedRectangle(cornerRadius: AppSpacing.smallRadius, style: .continuous)
                    .fill(AppColors.actionRed)
            )
            .overlay {
                RoundedRectangle(cornerRadius: AppSpacing.smallRadius, style: .continuous)
                    .stroke(Color.white.opacity(configuration.isPressed ? 0.2 : 0.08), lineWidth: 1)
            }
            .brightness(configuration.isPressed ? -0.04 : 0.0)
            .scaleEffect(configuration.isPressed ? 0.972 : 1.0)
            .offset(y: configuration.isPressed ? 2 : 0)
            .shadow(color: AppColors.actionRed.opacity(configuration.isPressed ? 0.15 : 0.18), radius: configuration.isPressed ? 8 : 14, x: 0, y: configuration.isPressed ? 4 : 10)
            .animation(AnimationTokens.ctaRelease, value: configuration.isPressed)
    }
}

struct SelectableFlatCardModifier: ViewModifier {
    let tint: Color
    let isSelected: Bool
    var cornerRadius: CGFloat = AppSpacing.radius

    func body(content: Content) -> some View {
        content
            .background(isSelected ? tint.opacity(0.045) : AppColors.surface)
            .scaleEffect(isSelected ? 1.018 : 1.0)
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(isSelected ? tint : AppColors.border, lineWidth: isSelected ? 1.5 : 1)
            )
            .overlay(alignment: .topTrailing) {
                if isSelected {
                    Image(systemName: "checkmark")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(tint)
                        .frame(width: 24, height: 24)
                        .background(Color.white)
                        .clipShape(Circle())
                        .padding(12)
                        .transition(.scale.combined(with: .opacity))
                }
            }
            .shadow(color: isSelected ? tint.opacity(0.12) : Color.clear, radius: 20, x: 0, y: 12)
            .animation(AnimationTokens.selectionPulse, value: isSelected)
    }
}

extension View {
    func selectableFlatCard(tint: Color, isSelected: Bool, cornerRadius: CGFloat = AppSpacing.radius) -> some View {
        modifier(SelectableFlatCardModifier(tint: tint, isSelected: isSelected, cornerRadius: cornerRadius))
    }
}
