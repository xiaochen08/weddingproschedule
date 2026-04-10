import SwiftUI

struct FloatingWindowModal<Content: View>: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var heightRatio: CGFloat = 0.8
    var maxWidth: CGFloat = 560
    var dismissOnBackgroundTap = false
    var onBackgroundTap: (() -> Void)? = nil
    @ViewBuilder var content: Content

    @State private var isPresented = false

    var body: some View {
        GeometryReader { proxy in
            ZStack {
                backdropLayer

                VStack(spacing: 0) {
                    Capsule()
                        .fill(AppColors.border)
                        .frame(width: 52, height: 5)
                        .padding(.top, 14)
                        .padding(.bottom, 12)

                    content
                }
                .frame(
                    width: min(proxy.size.width - 24, maxWidth),
                    height: min(max(520, proxy.size.height * heightRatio), proxy.size.height - 24)
                )
                .background(AppColors.surface)
                .clipShape(RoundedRectangle(cornerRadius: 30, style: .continuous))
                .overlay(cardBorder)
                .shadow(color: AppShadow.floating, radius: isPresented ? 20 : 6, x: 0, y: isPresented ? 16 : 4)
                .scaleEffect(reduceMotion ? 1.0 : (isPresented ? 1.0 : 0.956), anchor: .center)
                .offset(y: reduceMotion ? 0 : (isPresented ? 0 : 62))
                .opacity(isPresented ? 1.0 : 0.0)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .padding(.horizontal, 12)
            }
            .ignoresSafeArea()
            .onAppear {
                withAnimation(reduceMotion ? .easeOut(duration: 0.18) : AnimationTokens.modalEntrance) {
                    isPresented = true
                }
            }
        }
    }

    private var backdropLayer: some View {
        ZStack {
            if dismissOnBackgroundTap {
                Button(action: handleBackgroundTap) {
                    Rectangle()
                        .fill(Color.clear)
                }
                .buttonStyle(.plain)
                .contentShape(Rectangle())
                .accessibilityLabel("关闭弹窗")
            } else {
                Rectangle()
                    .fill(Color.clear)
                    .accessibilityHidden(true)
            }

            Rectangle()
                .fill(Color.black.opacity(isPresented ? 0.09 : 0.0))
                .allowsHitTesting(false)
                .animation(reduceMotion ? .easeOut(duration: 0.16) : AnimationTokens.modalEntrance, value: isPresented)
        }
    }

    private var cardBorder: some View {
        RoundedRectangle(cornerRadius: 30, style: .continuous)
            .stroke(AppColors.border, lineWidth: 1)
            .overlay(
                RoundedRectangle(cornerRadius: 30, style: .continuous)
                    .stroke(Color.black.opacity(isPresented ? 0.015 : 0.0), lineWidth: 0.5)
                    .padding(1)
            )
    }

    private func handleBackgroundTap() {
        guard dismissOnBackgroundTap else { return }
        HapticsManager.lightImpact()
        onBackgroundTap?()
    }
}
