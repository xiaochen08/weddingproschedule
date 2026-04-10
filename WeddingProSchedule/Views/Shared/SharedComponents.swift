import SwiftUI

let pageContainerScrollSpace = "page-container-scroll-space"

struct PageContainer<Content: View>: View {
    @ViewBuilder var content: Content

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: AppSpacing.section) {
                content
            }
            .padding(.horizontal, AppSpacing.page)
            .padding(.top, 16)
            .padding(.bottom, 28)
        }
        .coordinateSpace(name: pageContainerScrollSpace)
        .background(AppColors.background)
    }
}

struct PageSection<Content: View>: View {
    @ViewBuilder var content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            content
        }
        .padding(18)
        .surfaceCard()
    }
}

struct SectionHeader: View {
    let title: String
    let subtitle: String

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(AppFonts.display(22, weight: .bold))
                .foregroundStyle(AppColors.primaryText)
            Text(subtitle)
                .font(AppFonts.body(13))
                .foregroundStyle(AppColors.secondaryText)
        }
    }
}

struct TopSummaryPanel: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let summary: ScheduleDashboardSummary
    let counts: [ScheduleStatusCount]
    let onTodayPromptYes: () -> Void
    let onTodayPromptNo: () -> Void
    let onTodayPromptIgnore: () -> Void
    @State private var isDrawerExpanded = false

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            VStack(alignment: .leading, spacing: 0) {
                HStack(alignment: .bottom, spacing: 12) {
                    VStack(alignment: .leading, spacing: 6) {
                        nextShootHeadlineView
                        Text(summary.nextShootDetail)
                            .font(AppFonts.body(13, weight: .semibold))
                            .foregroundStyle(AppColors.secondaryText)
                            .fixedSize(horizontal: false, vertical: true)
                    }

                    Spacer(minLength: 10)

                    drawerToggleButton
                }
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(AppColors.mutedSurface)
                .clipShape(RoundedRectangle(cornerRadius: AppSpacing.smallRadius, style: .continuous))

                if summary.showsTodayPrompt {
                    TodayShootPromptBar(
                        question: summary.todayPromptQuestion,
                        onYes: onTodayPromptYes,
                        onNo: onTodayPromptNo,
                        onIgnore: onTodayPromptIgnore
                    )
                    .padding(.top, 10)
                    .transition(reduceMotion ? .opacity : .move(edge: .top).combined(with: .opacity))
                }
            }

            if isDrawerExpanded {
                VStack(alignment: .leading, spacing: 14) {
                    HStack(spacing: 12) {
                        SummaryMetricBlock(
                            headline: summary.monthHeadline,
                            detail: summary.monthDetail,
                            accent: AppColors.functionYellow
                        )

                        SummaryMetricBlock(
                            headline: summary.streakHeadline,
                            detail: summary.streakDetail,
                            accent: AppColors.primaryText
                        )
                    }

                    StatusCountStrip(counts: counts)
                }
                .transition(drawerTransition)
            }
        }
        .animation(reduceMotion ? .easeOut(duration: 0.18) : drawerAnimation, value: isDrawerExpanded)
        .padding(20)
        .surfaceCard()
    }

    private var drawerToggleButton: some View {
        Button {
            HapticsManager.lightImpact()
            withAnimation(reduceMotion ? .easeOut(duration: 0.18) : drawerAnimation) {
                isDrawerExpanded.toggle()
            }
        } label: {
            Image(systemName: isDrawerExpanded ? "chevron.up" : "chevron.down")
                .font(.system(size: 11, weight: .bold))
                .foregroundStyle(AppColors.secondaryText)
                .frame(width: 28, height: 28)
                .background(Color.white.opacity(0.78))
                .overlay(
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .stroke(AppColors.border, lineWidth: 1)
                )
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                .scaleEffect(isDrawerExpanded ? 1.006 : 1)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(isDrawerExpanded ? "收起档期抽屉" : "展开档期抽屉")
    }

    private var drawerTransition: AnyTransition {
        if reduceMotion {
            return .opacity
        }

        return .asymmetric(
            insertion: .offset(y: -4).combined(with: .opacity).combined(with: .scale(scale: 0.992, anchor: .top)),
            removal: .offset(y: -2).combined(with: .opacity)
        )
    }

    private var drawerAnimation: Animation {
        AnimationTokens.drawerAnimation
    }

    @ViewBuilder
    private var nextShootHeadlineView: some View {
        if let highlight = summary.nextShootHighlight {
            HStack(alignment: .lastTextBaseline, spacing: 8) {
                Text(summary.nextShootHeadline)
                    .font(AppFonts.display(25, weight: .bold))
                    .foregroundStyle(AppColors.primaryText)
                    .fixedSize(horizontal: false, vertical: true)

                Text(highlight)
                    .font(AppFonts.display(34, weight: .bold))
                    .foregroundStyle(AppColors.primaryText)
                    .fixedSize(horizontal: true, vertical: false)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        } else {
            Text(summary.nextShootHeadline)
                .font(AppFonts.display(25, weight: .bold))
                .foregroundStyle(AppColors.primaryText)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

private struct TodayShootPromptBar: View {
    let question: String
    let onYes: () -> Void
    let onNo: () -> Void
    let onIgnore: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(question)
                .font(AppFonts.body(13, weight: .semibold))
                .foregroundStyle(AppColors.primaryText)
                .fixedSize(horizontal: false, vertical: true)

            HStack(spacing: 8) {
                Button("是", action: onYes)
                    .buttonStyle(TodayPromptActionButtonStyle(kind: .affirm))

                Button("否", action: onNo)
                    .buttonStyle(TodayPromptActionButtonStyle(kind: .neutral))

                Button("忽略", action: onIgnore)
                    .buttonStyle(TodayPromptActionButtonStyle(kind: .subtle))
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.white)
        .overlay(
            RoundedRectangle(cornerRadius: AppSpacing.smallRadius, style: .continuous)
                .stroke(AppColors.border, lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: AppSpacing.smallRadius, style: .continuous))
    }
}

private struct TodayPromptActionButtonStyle: ButtonStyle {
    enum Kind {
        case affirm
        case neutral
        case subtle
    }

    let kind: Kind

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(AppFonts.body(13, weight: .semibold))
            .foregroundStyle(foregroundColor)
            .frame(maxWidth: .infinity, minHeight: 44)
            .background(backgroundColor(configuration.isPressed))
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .stroke(borderColor, lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            .scaleEffect(configuration.isPressed ? 0.985 : 1)
            .animation(.easeOut(duration: 0.16), value: configuration.isPressed)
    }

    private var foregroundColor: Color {
        switch kind {
        case .affirm:
            return Color.white
        case .neutral:
            return AppColors.primaryText
        case .subtle:
            return AppColors.secondaryText
        }
    }

    private var borderColor: Color {
        switch kind {
        case .affirm:
            return AppColors.actionRed
        case .neutral, .subtle:
            return AppColors.border
        }
    }

    private func backgroundColor(_ isPressed: Bool) -> some ShapeStyle {
        switch kind {
        case .affirm:
            return AppColors.actionRed.opacity(isPressed ? 0.88 : 1)
        case .neutral:
            return AppColors.mutedSurface.opacity(isPressed ? 0.82 : 1)
        case .subtle:
            return Color.white.opacity(isPressed ? 0.82 : 1)
        }
    }
}

private struct SummaryMetricBlock: View {
    let headline: String
    let detail: String
    let accent: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Capsule()
                .fill(accent.opacity(0.2))
                .frame(width: 22, height: 6)

            Text(headline)
                .font(AppFonts.body(14, weight: .semibold))
                .foregroundStyle(AppColors.primaryText)
                .fixedSize(horizontal: false, vertical: true)

            Text(detail)
                .font(AppFonts.body(11.5, weight: .semibold))
                .foregroundStyle(AppColors.secondaryText)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, minHeight: 112, alignment: .topLeading)
        .padding(14)
        .background(Color.white)
        .overlay(
            RoundedRectangle(cornerRadius: AppSpacing.smallRadius, style: .continuous)
                .stroke(AppColors.border, lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: AppSpacing.smallRadius, style: .continuous))
    }
}

struct StatusCountStrip: View {
    let counts: [ScheduleStatusCount]

    var body: some View {
        HStack(spacing: 10) {
            ForEach(counts) { item in
                VStack(alignment: .leading, spacing: 8) {
                    Circle()
                        .fill(item.tint)
                        .frame(width: 8, height: 8)
                    Text("\(item.count)")
                        .font(AppFonts.display(24, weight: .bold))
                        .foregroundStyle(AppColors.primaryText)
                        .monospacedDigit()
                    Text(item.title)
                        .font(AppFonts.body(12))
                        .foregroundStyle(AppColors.secondaryText)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(14)
                .tileCard()
            }
        }
    }
}

struct ActionTileGrid: View {
    let actions: [ScheduleQuickAction]
    let onAction: (ScheduleQuickAction) -> Void

    private let columns = [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)]

    var body: some View {
        LazyVGrid(columns: columns, spacing: 12) {
            ForEach(actions) { action in
                Button {
                    onAction(action)
                } label: {
                    VStack(alignment: .leading, spacing: 12) {
                        Image(systemName: action.symbol)
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundStyle(action.tint)
                            .frame(width: 42, height: 42)
                            .background(action.tint.opacity(0.1))
                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                        VStack(alignment: .leading, spacing: 4) {
                            Text(action.title)
                                .font(AppFonts.body(15, weight: .semibold))
                                .foregroundStyle(AppColors.primaryText)
                            Text(action.subtitle)
                                .font(AppFonts.body(12))
                                .foregroundStyle(AppColors.secondaryText)
                                .multilineTextAlignment(.leading)
                        }
                    }
                    .frame(maxWidth: .infinity, minHeight: 132, alignment: .topLeading)
                    .padding(16)
                    .tileCard()
                }
                .buttonStyle(.plain)
            }
        }
    }
}

struct LauncherIconTile: View {
    let title: String
    let symbol: String
    let accent: Color

    var body: some View {
        VStack(spacing: 14) {
            Image(systemName: symbol)
                .font(.system(size: 28, weight: .semibold))
                .foregroundStyle(accent)
                .frame(width: 62, height: 62)
                .background(accent.opacity(0.12))
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))

            Text(title)
                .font(AppFonts.body(14, weight: .semibold))
                .foregroundStyle(AppColors.primaryText)
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .minimumScaleFactor(0.9)
        }
        .frame(maxWidth: .infinity, minHeight: 124, alignment: .top)
        .padding(.horizontal, 10)
        .padding(.vertical, 18)
        .tileCard()
        .contentShape(RoundedRectangle(cornerRadius: AppSpacing.tileRadius, style: .continuous))
    }
}

struct MetricCardView: View {
    let metric: HeatMetric

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(metric.title)
                .font(AppFonts.body(13))
                .foregroundStyle(AppColors.secondaryText)
            Text(metric.value)
                .font(AppFonts.display(28, weight: .bold))
                .foregroundStyle(AppColors.primaryText)
            Text(metric.delta)
                .font(AppFonts.body(13, weight: .semibold))
                .foregroundStyle(metric.accent)
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(metric.accent.opacity(0.1))
                .clipShape(Capsule())
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .tileCard()
    }
}

struct OpportunityCard: View {
    let item: OpportunityPreviewItem

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(item.title)
                    .font(AppFonts.body(14, weight: .semibold))
                    .foregroundStyle(AppColors.primaryText)
                Spacer()
                Circle()
                    .fill(item.tint)
                    .frame(width: 8, height: 8)
            }
            Text(item.value)
                .font(AppFonts.display(24, weight: .bold))
                .foregroundStyle(AppColors.primaryText)
                .monospacedDigit()
            Text(item.subtitle)
                .font(AppFonts.body(12))
                .foregroundStyle(AppColors.secondaryText)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .tileCard()
    }
}

struct ChipView: View {
    let title: String
    let tint: Color

    var body: some View {
        Text(title)
            .font(AppFonts.body(12, weight: .semibold))
            .foregroundStyle(tint)
            .padding(.horizontal, 10)
            .padding(.vertical, 7)
            .background(tint.opacity(0.08))
            .clipShape(Capsule())
    }
}

struct FilterChip: View {
    let title: String
    let isSelected: Bool

    var body: some View {
        Text(title)
            .font(AppFonts.body(12, weight: .semibold))
            .foregroundStyle(isSelected ? Color.white : AppColors.primaryText)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(isSelected ? AppColors.primaryText : AppColors.mutedSurface)
            .clipShape(Capsule())
            .overlay(
                Capsule()
                    .stroke(isSelected ? AppColors.primaryText : AppColors.border, lineWidth: 1)
            )
    }
}

struct AppInputField: View {
    let title: String
    let placeholder: String
    @Binding var text: String
    @FocusState private var focused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(AppFonts.body(13, weight: .semibold))
                .foregroundStyle(AppColors.primaryText)
            TextField(placeholder, text: $text)
                .font(AppFonts.body(15))
                .focused($focused)
                .padding(14)
                .background(AppColors.background)
                .clipShape(RoundedRectangle(cornerRadius: AppSpacing.smallRadius, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: AppSpacing.smallRadius, style: .continuous)
                        .stroke(focused ? AppColors.actionRed : AppColors.border, lineWidth: focused ? 1.5 : 1)
                )
                .animation(.easeOut(duration: 0.18), value: focused)
        }
    }
}

struct AppTextEditorField: View {
    let title: String
    let placeholder: String
    @Binding var text: String
    var minHeight: CGFloat = 104
    var verticalPadding: CGFloat = 10
    @FocusState private var focused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(AppFonts.body(13, weight: .semibold))
                .foregroundStyle(AppColors.primaryText)

            ZStack(alignment: .topLeading) {
                if text.isEmpty {
                    Text(placeholder)
                        .font(AppFonts.body(15))
                        .foregroundStyle(AppColors.secondaryText)
                        .padding(.horizontal, 18)
                        .padding(.vertical, verticalPadding + 8)
                        .allowsHitTesting(false)
                }

                TextEditor(text: $text)
                    .font(AppFonts.body(15))
                    .focused($focused)
                    .frame(minHeight: minHeight)
                    .scrollContentBackground(.hidden)
                    .padding(.horizontal, 14)
                    .padding(.vertical, verticalPadding)
                    .background(AppColors.background)
            }
            .background(AppColors.background)
            .clipShape(RoundedRectangle(cornerRadius: AppSpacing.smallRadius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: AppSpacing.smallRadius, style: .continuous)
                    .stroke(focused ? AppColors.actionRed : AppColors.border, lineWidth: focused ? 1.5 : 1)
            )
            .animation(.easeOut(duration: 0.18), value: focused)
        }
    }
}

struct ScheduleAgendaCard: View {
    let event: ScheduleEvent
    private let infoColumns = Array(repeating: GridItem(.flexible(), spacing: 10), count: 3)

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(formattedDate(event.date))
                        .font(AppFonts.body(12, weight: .semibold))
                        .foregroundStyle(AppColors.actionRed)
                    Text(event.title)
                        .font(AppFonts.body(17, weight: .bold))
                        .foregroundStyle(AppColors.primaryText)
                }
                Spacer()
                ChipView(title: event.status.rawValue, tint: event.status.color)
            }

            LazyVGrid(columns: infoColumns, spacing: 10) {
                agendaInfo(title: "时段", value: event.sessionType.rawValue)
                agendaInfo(title: "归属", value: event.partySide.rawValue)
                agendaInfo(title: "场地", value: event.venue)
                agendaInfo(title: "联系人", value: event.contactName)
                agendaInfo(title: "婚礼地", value: event.city)
                agendaInfo(title: "总价", value: priceText(event.totalPrice))
            }

            if !event.depositPaid.isEmpty {
                Text("定金已付 \(priceText(event.depositPaid))")
                    .font(AppFonts.body(12, weight: .semibold))
                    .foregroundStyle(AppColors.secondaryText)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 10)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(infoStripBackground)
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            }

            if !event.note.isEmpty {
                Text(event.note)
                    .font(AppFonts.body(13))
                    .foregroundStyle(AppColors.secondaryText)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 10)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(infoStripBackground)
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            }
        }
        .padding(16)
        .background(cardBackground)
        .clipShape(cardShape)
        .overlay(cardBorder)
        .shadow(color: shadowColor, radius: shadowRadius, x: 0, y: shadowYOffset)
        .shadow(color: Color.white.opacity(event.status == .booked ? 0.22 : 0.08), radius: 8, x: 0, y: -1)
    }

    private var cardShape: RoundedRectangle {
        RoundedRectangle(cornerRadius: AppSpacing.radius, style: .continuous)
    }

    @ViewBuilder
    private var cardBackground: some View {
        switch event.status {
        case .booked:
            ZStack {
                cardShape
                    .fill(
                        LinearGradient(
                            colors: [
                                Color(red: 1.0, green: 0.992, blue: 0.993),
                                Color(red: 0.992, green: 0.973, blue: 0.976),
                                Color.white
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )

                cardShape
                    .fill(.ultraThinMaterial)
                    .opacity(0.28)

                Ellipse()
                    .fill(Color.white.opacity(0.62))
                    .frame(width: 212, height: 58)
                    .blur(radius: 14)
                    .offset(x: 8, y: -18)

                Ellipse()
                    .fill(Color(red: 0.965, green: 0.885, blue: 0.898).opacity(0.42))
                    .frame(width: 128, height: 110)
                    .blur(radius: 24)
                    .offset(x: 122, y: 46)
            }
        case .reserved:
            ZStack {
                cardShape
                    .fill(
                        LinearGradient(
                            colors: [
                                Color(red: 1.0, green: 0.996, blue: 0.986),
                                Color(red: 0.996, green: 0.985, blue: 0.942),
                                Color.white
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )

                cardShape
                    .fill(.ultraThinMaterial)
                    .opacity(0.16)

                Ellipse()
                    .fill(Color.white.opacity(0.48))
                    .frame(width: 196, height: 54)
                    .blur(radius: 14)
                    .offset(x: 4, y: -14)
            }
        case .closed:
            ZStack {
                cardShape
                    .fill(AppColors.surface)

                cardShape
                    .fill(.ultraThinMaterial)
                    .opacity(0.08)
            }
        }
    }

    private var cardBorder: some View {
        cardShape
            .stroke(borderColor, lineWidth: 1)
            .overlay(
                cardShape
                    .stroke(Color.white.opacity(innerBorderOpacity), lineWidth: 0.8)
                    .padding(1)
            )
    }

    private var borderColor: Color {
        switch event.status {
        case .booked:
            return Color(red: 0.955, green: 0.89, blue: 0.904)
        case .reserved:
            return Color(red: 0.965, green: 0.93, blue: 0.79)
        case .closed:
            return AppColors.border
        }
    }

    private var innerBorderOpacity: Double {
        switch event.status {
        case .booked:
            return 0.42
        case .reserved:
            return 0.28
        case .closed:
            return 0.12
        }
    }

    private var shadowColor: Color {
        switch event.status {
        case .booked:
            return Color.black.opacity(0.08)
        case .reserved:
            return Color.black.opacity(0.06)
        case .closed:
            return Color.black.opacity(0.045)
        }
    }

    private var shadowRadius: CGFloat {
        switch event.status {
        case .booked:
            return 16
        case .reserved:
            return 14
        case .closed:
            return 10
        }
    }

    private var shadowYOffset: CGFloat {
        switch event.status {
        case .booked:
            return 8
        case .reserved:
            return 7
        case .closed:
            return 4
        }
    }

    private func agendaInfo(title: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(AppFonts.body(11))
                .foregroundStyle(AppColors.secondaryText)
            Text(value)
                .font(AppFonts.body(13, weight: .semibold))
                .foregroundStyle(AppColors.primaryText)
                .lineLimit(2)
                .minimumScaleFactor(0.9)
        }
        .frame(maxWidth: .infinity, minHeight: 58, alignment: .leading)
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(infoCellBackground)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    private var infoCellBackground: some View {
        RoundedRectangle(cornerRadius: 14, style: .continuous)
            .fill(Color.white.opacity(event.status == .closed ? 0.84 : 0.78))
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(Color.white.opacity(event.status == .closed ? 0.18 : 0.34), lineWidth: 1)
            )
    }

    private var infoStripBackground: some View {
        RoundedRectangle(cornerRadius: 14, style: .continuous)
            .fill(Color.white.opacity(event.status == .closed ? 0.84 : 0.72))
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(Color.white.opacity(event.status == .closed ? 0.14 : 0.26), lineWidth: 1)
            )
    }

    private func formattedDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "M 月 d 日 EEEE"
        return formatter.string(from: date)
    }

    private func priceText(_ rawValue: String) -> String {
        guard !rawValue.isEmpty else { return "待补充" }
        if rawValue.hasPrefix("¥") || rawValue == "待报价" {
            return rawValue
        }
        return "¥" + rawValue
    }
}

struct EmptyPlaceholderBlock: View {
    let title: String
    let message: String
    let symbol: String

    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: symbol)
                .font(.system(size: 24, weight: .semibold))
                .foregroundStyle(AppColors.secondaryText)
                .frame(width: 52, height: 52)
                .background(AppColors.mutedSurface)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            Text(title)
                .font(AppFonts.body(15, weight: .semibold))
                .foregroundStyle(AppColors.primaryText)
            Text(message)
                .font(AppFonts.body(13))
                .foregroundStyle(AppColors.secondaryText)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(22)
        .surfaceCard()
    }
}

struct PlaceholderRowLink: View {
    let title: String
    let subtitle: String
    let symbol: String
    let config: PlaceholderConfig

    var body: some View {
        NavigationLink {
            PlaceholderPage(config: config)
        } label: {
            HStack(spacing: 14) {
                Image(systemName: symbol)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(AppColors.primaryText)
                    .frame(width: 40, height: 40)
                    .background(AppColors.mutedFill)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(AppFonts.body(15, weight: .semibold))
                        .foregroundStyle(AppColors.primaryText)
                    Text(subtitle)
                        .font(AppFonts.body(12))
                        .foregroundStyle(AppColors.secondaryText)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(AppColors.secondaryText)
            }
            .padding(14)
            .tileCard()
        }
        .buttonStyle(.plain)
    }
}
