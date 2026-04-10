import SwiftUI

struct ProfileHomeView: View {
    @EnvironmentObject private var viewModel: AppViewModel

    var body: some View {
        PageContainer {
            profileHero
            accountStats
            menuGroup
        }
        .navigationTitle("我的")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                NavigationLink {
                    SettingsView()
                } label: {
                    Image(systemName: "gearshape")
                        .foregroundStyle(AppColors.actionRed)
                }
            }
        }
    }

    private var profileHero: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 14) {
                Circle()
                    .fill(AppColors.mutedFill)
                    .frame(width: 72, height: 72)
                    .overlay(
                        Text("W")
                            .font(AppFonts.display(28, weight: .bold))
                            .foregroundStyle(AppColors.actionRed)
                    )
                VStack(alignment: .leading, spacing: 6) {
                    Text(viewModel.profileSnapshot.title)
                        .font(AppFonts.display(24, weight: .bold))
                        .foregroundStyle(AppColors.primaryText)
                    Text(viewModel.profileSnapshot.subtitle)
                        .font(AppFonts.body(13))
                        .foregroundStyle(AppColors.secondaryText)
                }
            }

            VStack(alignment: .leading, spacing: 8) {
                Text("近期排期")
                    .font(AppFonts.body(13, weight: .semibold))
                    .foregroundStyle(AppColors.primaryText)
                Text(viewModel.profileSnapshot.upcomingLabel)
                    .font(AppFonts.body(13))
                    .foregroundStyle(AppColors.secondaryText)
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(AppColors.mutedSurface)
            .clipShape(RoundedRectangle(cornerRadius: AppSpacing.smallRadius, style: .continuous))

            NavigationLink {
                PlaceholderPage(
                    config: PlaceholderConfig(
                        title: "账号与登录",
                        message: "登录入口已保留，本轮不接真实账号、短信和第三方登录。",
                        symbol: "person.badge.key"
                    )
                )
            } label: {
                Text("账号与认证入口")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(SecondaryButtonStyle())
        }
        .padding(18)
        .surfaceCard()
    }

    private var accountStats: some View {
        HStack(spacing: 12) {
            statItem(number: viewModel.profileSnapshot.scheduleCount, label: "累计档期")
            statItem(number: viewModel.profileSnapshot.bookedCount, label: "已定档")
            statItem(number: viewModel.profileSnapshot.assetCount, label: "素材数")
        }
    }

    private func statItem(number: String, label: String) -> some View {
        VStack(spacing: 6) {
            Text(number)
                .font(AppFonts.display(24, weight: .bold))
                .foregroundStyle(AppColors.primaryText)
            Text(label)
                .font(AppFonts.body(12))
                .foregroundStyle(AppColors.secondaryText)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 18)
        .surfaceCard()
    }

    private var menuGroup: some View {
        VStack(spacing: 12) {
            PlaceholderRowLink(
                title: "账号与认证",
                subtitle: "后续接真实登录、身份认证和资料完善",
                symbol: "person.badge.key",
                config: PlaceholderConfig(
                    title: "账号与认证",
                    message: "登录入口已保留，本轮不接真实账号、短信和第三方登录。",
                    symbol: "person.badge.key"
                )
            )
            PlaceholderRowLink(
                title: "钱包与结算",
                subtitle: "后续接账单、提现、支付",
                symbol: "wallet.pass",
                config: PlaceholderConfig(
                    title: "钱包与结算",
                    message: "支付相关入口已保留，本轮不接真实支付和结算。",
                    symbol: "wallet.pass"
                )
            )
            PlaceholderRowLink(
                title: "消息中心",
                subtitle: "后续接系统消息、询单通知",
                symbol: "bubble.left.and.bubble.right",
                config: PlaceholderConfig(
                    title: "消息中心",
                    message: "消息入口已保留，后续可接 IM、系统消息和提醒。",
                    symbol: "bubble.left.and.bubble.right"
                )
            )
            PlaceholderRowLink(
                title: "帮助与反馈",
                subtitle: "后续接客服、常见问题、工单",
                symbol: "questionmark.circle",
                config: PlaceholderConfig(
                    title: "帮助与反馈",
                    message: "帮助入口已保留，后续可接客服与反馈系统。",
                    symbol: "questionmark.circle"
                )
            )
        }
    }
}

struct SettingsView: View {
    @State private var hapticsEnabled = true
    @State private var calendarMarksEnabled = true
    @AppStorage(AnimationEffectStyle.storageKey) private var animationEffectRawValue = AnimationEffectStyle.bounce.rawValue

    private var animationEffect: Binding<AnimationEffectStyle> {
        Binding(
            get: { AnimationEffectStyle(rawValue: animationEffectRawValue) ?? .bounce },
            set: { animationEffectRawValue = $0.rawValue }
        )
    }

    var body: some View {
        PageContainer {
            SectionHeader(title: "设置", subtitle: "这里先保留工作台设置和系统能力入口，不接真实权限和账号系统")
            VStack(spacing: 0) {
                AnimationEffectRow(selection: animationEffect)
                Divider().background(AppColors.border)
                ToggleRow(title: "触感反馈", subtitle: "控制 HapticsManager 是否启用", isOn: $hapticsEnabled)
                Divider().background(AppColors.border)
                ToggleRow(title: "日历状态点", subtitle: "控制月历色块显示", isOn: $calendarMarksEnabled)
            }
            .padding(18)
            .surfaceCard()

            VStack(spacing: 12) {
                PlaceholderRowLink(
                    title: "通知权限",
                    subtitle: "后续接系统通知授权",
                    symbol: "bell",
                    config: PlaceholderConfig(
                        title: "通知权限",
                        message: "入口已保留，本轮不申请真实系统权限。",
                        symbol: "bell"
                    )
                )
                PlaceholderRowLink(
                    title: "隐私与协议",
                    subtitle: "后续接正式文档内容",
                    symbol: "lock.doc",
                    config: PlaceholderConfig(
                        title: "隐私与协议",
                        message: "协议入口已保留，后续可接正式条款与隐私说明。",
                        symbol: "lock.doc"
                    )
                )
            }
        }
        .navigationTitle("设置")
        .navigationBarTitleDisplayMode(.inline)
    }
}

private struct AnimationEffectRow: View {
    @Binding var selection: AnimationEffectStyle

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("动画效果")
                .font(AppFonts.body(15, weight: .semibold))
                .foregroundStyle(AppColors.primaryText)

            Text("平淡会削减回弹，回弹会保留当前更有弹性的交互动效")
                .font(AppFonts.body(12))
                .foregroundStyle(AppColors.secondaryText)
                .fixedSize(horizontal: false, vertical: true)

            Picker("动画效果", selection: $selection) {
                ForEach(AnimationEffectStyle.allCases) { style in
                    Text(style.rawValue).tag(style)
                }
            }
            .pickerStyle(.segmented)
        }
        .padding(.vertical, 10)
    }
}

private struct ToggleRow: View {
    let title: String
    let subtitle: String
    @Binding var isOn: Bool

    var body: some View {
        Toggle(isOn: $isOn) {
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(AppFonts.body(15, weight: .semibold))
                    .foregroundStyle(AppColors.primaryText)
                Text(subtitle)
                    .font(AppFonts.body(12))
                    .foregroundStyle(AppColors.secondaryText)
            }
        }
        .tint(AppColors.actionRed)
        .padding(.vertical, 10)
    }
}
