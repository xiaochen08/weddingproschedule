import SwiftUI

struct CelebrationSuccessOverlay: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    let message: String
    let subtitle: String

    @State private var burst = false
    @State private var settle = false

    private let particles = CelebrationParticle.preset
    private let settleDelay: Duration = .milliseconds(420)
    private let settleDuration: Double = 2.0
    private let particleBurstDuration: Double = 0.42

    var body: some View {
        ZStack {
            Color.black.opacity(0.12)
                .ignoresSafeArea()

            ZStack {
                if !reduceMotion {
                    ForEach(particles) { particle in
                        CelebrationParticleView(particle: particle, burst: burst, settle: settle)
                    }
                    .frame(width: 340, height: 340)

                    CelebrationPulseRings(isAnimated: burst)
                }

                VStack(spacing: 18) {
                    ZStack {
                        Circle()
                            .fill(AppColors.functionYellow.opacity(0.14))
                            .frame(width: 142, height: 142)

                        Circle()
                            .stroke(AppColors.functionYellow.opacity(0.22), lineWidth: 16)
                            .frame(width: burst ? 192 : 108, height: burst ? 192 : 108)

                        Image(systemName: "trophy.fill")
                            .font(.system(size: 58, weight: .bold))
                            .foregroundStyle(AppColors.functionYellow)
                            .scaleEffect(burst ? 1.0 : 0.52)
                            .rotationEffect(.degrees(burst ? 0 : -12))
                    }

                    VStack(spacing: 8) {
                        Text(message)
                            .font(AppFonts.display(30, weight: .bold))
                            .foregroundStyle(AppColors.primaryText)
                            .multilineTextAlignment(.center)

                        Text(subtitle)
                            .font(AppFonts.body(14))
                            .foregroundStyle(AppColors.secondaryText)
                            .multilineTextAlignment(.center)
                    }
                }
                .padding(.horizontal, 28)
                .padding(.vertical, 34)
                .surfaceCard()
                .padding(.horizontal, 34)
                .scaleEffect(reduceMotion ? 1.0 : (burst ? 1.0 : 0.76))
                .offset(y: reduceMotion ? 0 : (burst ? 0 : 40))
            }
        }
        .onAppear(perform: animateOverlay)
    }

    private func animateOverlay() {
        if reduceMotion {
            withAnimation(.easeOut(duration: 0.18)) {
                burst = true
            }
            return
        }

        withAnimation(AnimationTokens.celebrationBurst) {
            burst = true
        }

        Task {
            try? await Task.sleep(for: settleDelay)
            await MainActor.run {
                withAnimation(.easeOut(duration: settleDuration)) {
                    settle = true
                }
            }
        }
    }
}

private struct CelebrationPulseRings: View {
    let isAnimated: Bool

    var body: some View {
        ZStack {
            ForEach(0..<2, id: \.self) { index in
                Circle()
                    .stroke(AppColors.actionRed.opacity(index == 0 ? 0.16 : 0.1), lineWidth: index == 0 ? 10 : 6)
                    .frame(
                        width: isAnimated ? CGFloat(248 + (index * 52)) : 96,
                        height: isAnimated ? CGFloat(248 + (index * 52)) : 96
                    )
                    .opacity(isAnimated ? 0.0 : 0.9)
            }
        }
        .animation(.easeOut(duration: 0.42), value: isAnimated)
    }
}

private struct CelebrationParticle: Identifiable {
    let id = UUID()
    let x: CGFloat
    let y: CGFloat
    let driftY: CGFloat
    let rotation: Double
    let scale: CGFloat
    let delay: Double
    let color: Color
    let isCircle: Bool

    static let preset: [CelebrationParticle] = [
        CelebrationParticle(x: -132, y: -112, driftY: 18, rotation: -110, scale: 1.0, delay: 0.00, color: AppColors.actionRed, isCircle: false),
        CelebrationParticle(x: 136, y: -104, driftY: 16, rotation: 124, scale: 1.08, delay: 0.02, color: AppColors.functionYellow, isCircle: false),
        CelebrationParticle(x: -148, y: -18, driftY: 24, rotation: -82, scale: 0.92, delay: 0.05, color: AppColors.rewardGreen, isCircle: true),
        CelebrationParticle(x: 148, y: 8, driftY: 20, rotation: 92, scale: 1.0, delay: 0.07, color: AppColors.actionRed, isCircle: true),
        CelebrationParticle(x: -118, y: 104, driftY: 18, rotation: -126, scale: 1.18, delay: 0.10, color: AppColors.functionYellow, isCircle: false),
        CelebrationParticle(x: 126, y: 112, driftY: 22, rotation: 106, scale: 1.06, delay: 0.12, color: AppColors.rewardGreen, isCircle: false),
        CelebrationParticle(x: -92, y: -146, driftY: 20, rotation: -98, scale: 0.82, delay: 0.15, color: AppColors.actionRed, isCircle: true),
        CelebrationParticle(x: 94, y: -150, driftY: 20, rotation: 98, scale: 0.9, delay: 0.17, color: AppColors.functionYellow, isCircle: true),
        CelebrationParticle(x: -46, y: -164, driftY: 18, rotation: -46, scale: 0.88, delay: 0.19, color: AppColors.rewardGreen, isCircle: false),
        CelebrationParticle(x: 48, y: -160, driftY: 18, rotation: 62, scale: 0.88, delay: 0.21, color: AppColors.actionRed, isCircle: false),
        CelebrationParticle(x: -160, y: 58, driftY: 24, rotation: -118, scale: 1.1, delay: 0.24, color: AppColors.functionYellow, isCircle: false),
        CelebrationParticle(x: 156, y: 60, driftY: 24, rotation: 120, scale: 1.02, delay: 0.26, color: AppColors.rewardGreen, isCircle: false),
        CelebrationParticle(x: -96, y: 154, driftY: 20, rotation: -74, scale: 0.92, delay: 0.28, color: AppColors.actionRed, isCircle: true),
        CelebrationParticle(x: 100, y: 156, driftY: 20, rotation: 86, scale: 0.92, delay: 0.30, color: AppColors.functionYellow, isCircle: true),
        CelebrationParticle(x: 0, y: -176, driftY: 24, rotation: 0, scale: 0.92, delay: 0.32, color: AppColors.rewardGreen, isCircle: false)
    ]
}

private struct CelebrationParticleView: View {
    let particle: CelebrationParticle
    let burst: Bool
    let settle: Bool

    private let burstDuration: Double = 0.42
    private let settleDuration: Double = 2.0

    var body: some View {
        shape
            .offset(x: burst ? particle.x : 0, y: burst ? particle.y + (settle ? particle.driftY : 0) : 0)
            .rotationEffect(.degrees(burst ? particle.rotation : 0))
            .scaleEffect(burst ? 1.0 : 0.5)
            .opacity(settle ? 0.12 : (burst ? 0.95 : 0.0))
            .animation(.easeOut(duration: burstDuration).delay(particle.delay), value: burst)
            .animation(.easeOut(duration: settleDuration), value: settle)
    }

    private var shape: some View {
        Group {
            if particle.isCircle {
                Circle()
                    .fill(particle.color)
                    .frame(width: 8 * particle.scale, height: 8 * particle.scale)
            } else {
                RoundedRectangle(cornerRadius: 3, style: .continuous)
                    .fill(particle.color)
                    .frame(width: 8 * particle.scale, height: 18 * particle.scale)
            }
        }
    }
}
