import SwiftUI

struct PublishLauncherSheet: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let onClose: (() -> Void)?
    @State private var showingAddFlow = false

    init(onClose: (() -> Void)? = nil) {
        self.onClose = onClose
    }

    var body: some View {
        FloatingWindowModal(dismissOnBackgroundTap: onClose != nil, onBackgroundTap: onClose) {
            NavigationStack {
                ZStack {
                    if showingAddFlow {
                        AddScheduleFlowView(useFloatingWindow: false, onClose: closeAddFlow)
                            .transition(contentTransition)
                            .zIndex(2)
                    } else {
                        PublishLauncherHomeView(
                            onAddSchedule: {
                                HapticsManager.selection()
                                withAnimation(reduceMotion ? .easeOut(duration: 0.18) : AnimationTokens.contentTakeover) {
                                    showingAddFlow = true
                                }
                            }
                        )
                            .transition(contentTransition)
                    }
                }
                .animation(reduceMotion ? .easeOut(duration: 0.18) : AnimationTokens.contentTakeover, value: showingAddFlow)
                .background(Color(uiColor: .systemGroupedBackground))
                .navigationBarHidden(true)
            }
        }
    }

    private var contentTransition: AnyTransition {
        if reduceMotion {
            return .opacity
        }

        return .asymmetric(
            insertion: .offset(y: 24).combined(with: .opacity).combined(with: .scale(scale: 0.98)),
            removal: .offset(y: -12).combined(with: .opacity)
        )
    }

    private func closeAddFlow() {
        withAnimation(reduceMotion ? .easeOut(duration: 0.18) : AnimationTokens.contentTakeover) {
            showingAddFlow = false
        }
    }
}

private struct PublishLauncherHomeView: View {
    let onAddSchedule: () -> Void

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 16), count: 2)

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 20) {
                Button(action: onAddSchedule) {
                    LargeCard(
                        title: "新建档期",
                        accent: AppColors.actionRed
                    )
                }
                .buttonStyle(PopupCardButtonStyle(tint: AppColors.actionRed, cornerRadius: 20))

                LazyVGrid(columns: columns, spacing: 20) {
                    NavigationLink {
                        OrderLookupHubView()
                    } label: {
                        MediumCard(
                            title: "发单",
                            symbol: "paperplane.fill",
                            accent: AppColors.rewardGreen
                        )
                    }
                    .buttonStyle(PopupCardButtonStyle(tint: AppColors.rewardGreen, cornerRadius: 20))

                    NavigationLink {
                        PublishWorkShellView()
                    } label: {
                        MediumCard(
                            title: "发作品",
                            symbol: "photo.on.rectangle",
                            accent: AppColors.functionYellow
                        )
                    }
                    .buttonStyle(PopupCardButtonStyle(tint: AppColors.functionYellow, cornerRadius: 20))

                    NavigationLink {
                        PlaceholderPage(
                            config: PlaceholderConfig(
                                title: "写合同",
                                message: "入口已保留，后续可接合同模板、填写和导出能力。",
                                symbol: "doc.text"
                            )
                        )
                    } label: {
                        SmallCard(
                            title: "写合同",
                            symbol: "doc.text",
                            accent: AppColors.primaryText.opacity(0.82)
                        )
                    }
                    .buttonStyle(PopupCardButtonStyle(tint: AppColors.primaryText, cornerRadius: 20))

                    NavigationLink {
                        PlaceholderPage(
                            config: PlaceholderConfig(
                                title: "导入档期",
                                message: "入口已保留，后续可接表格导入、同步和外部日历能力。",
                                symbol: "arrow.down.doc",
                                )
                        )
                    } label: {
                        SmallCard(
                            title: "导入档期",
                            symbol: "arrow.down.doc",
                            accent: AppColors.actionRed
                        )
                    }
                    .buttonStyle(PopupCardButtonStyle(tint: AppColors.actionRed, cornerRadius: 20))
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 18)
            .padding(.bottom, 24)
        }
    }
}

private struct LauncherCardMetrics {
    let height: CGFloat
    let iconFrame: CGFloat
    let iconSize: CGFloat
    let titleGap: CGFloat
    let titleFont: Font
    let titleLineLimit: Int
    let verticalPadding: CGFloat
}

private struct LauncherCardBase<IconContent: View>: View {
    let title: String
    let metrics: LauncherCardMetrics
    @ViewBuilder let iconContent: IconContent

    var body: some View {
        VStack(spacing: metrics.titleGap) {
            iconContent

            Text(title)
                .font(metrics.titleFont)
                .foregroundStyle(Color(uiColor: .label))
                .lineLimit(metrics.titleLineLimit)
                .multilineTextAlignment(.center)
                .minimumScaleFactor(0.92)
        }
        .frame(maxWidth: .infinity, minHeight: metrics.height)
        .padding(.vertical, metrics.verticalPadding)
        .padding(.horizontal, 16)
        .background(Color(uiColor: .systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(Color.primary.opacity(0.06), lineWidth: 1)
        )
        .shadow(color: Color.black.opacity(0.05), radius: 16, x: 0, y: 8)
        .contentShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
    }
}

private struct LargeCard: View {
    let title: String
    let accent: Color

    private let metrics = LauncherCardMetrics(
        height: 232,
        iconFrame: 140,
        iconSize: 72,
        titleGap: 18,
        titleFont: .title2.bold(),
        titleLineLimit: 1,
        verticalPadding: 22
    )

    var body: some View {
        LauncherCardBase(title: title, metrics: metrics) {
            ZStack(alignment: .bottomTrailing) {
                RoundedRectangle(cornerRadius: 34, style: .continuous)
                    .fill(accent.opacity(0.12))
                    .frame(width: metrics.iconFrame, height: metrics.iconFrame)

                Image(systemName: "calendar")
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: metrics.iconSize, height: metrics.iconSize)
                    .foregroundStyle(accent)

                Image(systemName: "plus.circle.fill")
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: 38, height: 38)
                    .foregroundStyle(accent)
                    .background(Color(uiColor: .systemBackground), in: Circle())
                    .offset(x: 6, y: 6)
            }
            .frame(width: metrics.iconFrame, height: metrics.iconFrame)
            .onTapGesture {}
        }
    }
}

private struct MediumCard: View {
    let title: String
    let symbol: String
    let accent: Color

    private let metrics = LauncherCardMetrics(
        height: 146,
        iconFrame: 64,
        iconSize: 58,
        titleGap: 12,
        titleFont: .headline,
        titleLineLimit: 1,
        verticalPadding: 16
    )

    var body: some View {
        LauncherCardBase(title: title, metrics: metrics) {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(accent.opacity(0.12))
                .frame(width: metrics.iconFrame, height: metrics.iconFrame)
                .overlay {
                    Image(systemName: symbol)
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(width: metrics.iconSize, height: metrics.iconSize)
                        .foregroundStyle(accent)
                }
                .onTapGesture {}
        }
    }
}

private struct SmallCard: View {
    let title: String
    let symbol: String
    let accent: Color

    private let metrics = LauncherCardMetrics(
        height: 116,
        iconFrame: 52,
        iconSize: 44,
        titleGap: 10,
        titleFont: .subheadline.weight(.semibold),
        titleLineLimit: 1,
        verticalPadding: 12
    )

    var body: some View {
        LauncherCardBase(title: title, metrics: metrics) {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(accent.opacity(0.12))
                .frame(width: metrics.iconFrame, height: metrics.iconFrame)
                .overlay {
                    Image(systemName: symbol)
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(width: metrics.iconSize, height: metrics.iconSize)
                        .foregroundStyle(accent)
                }
                .onTapGesture {}
        }
    }
}

#Preview("Publish Launcher - iPhone 16 Pro") {
    PublishLauncherSheet()
        .environmentObject(AppViewModel())
}

#Preview("Publish Launcher - Dark") {
    PublishLauncherSheet()
        .environmentObject(AppViewModel())
        .preferredColorScheme(.dark)
}
