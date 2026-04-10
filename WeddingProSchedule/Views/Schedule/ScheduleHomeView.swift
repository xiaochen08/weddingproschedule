import SwiftUI

struct ScheduleHomeView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @EnvironmentObject private var viewModel: AppViewModel
    @State private var viewMode: ScheduleViewMode = .list
    @State private var listDisplayMode: ScheduleListDisplayMode = .dense
    @State private var showingAddFlow = false
    @State private var selectedDate = Calendar.current.startOfDay(for: .now)
    @State private var quickRoute: ScheduleQuickActionRoute?
    @State private var denseMonthMarkers: [DenseScheduleMonthHeaderMarker] = []
    @State private var denseListFrame: CGRect = .null
    @State private var stickyDenseMonth: Date?

    var body: some View {
        ZStack(alignment: .top) {
            PageContainer {
                TopSummaryPanel(
                    summary: viewModel.dashboardSummary,
                    counts: viewModel.statusCounts,
                    onTodayPromptYes: {
                        HapticsManager.selection()
                        viewModel.markTodayShootPromptCompleted()
                    },
                    onTodayPromptNo: {
                        HapticsManager.softImpact()
                        viewModel.keepTodayShootPromptVisible()
                    },
                    onTodayPromptIgnore: {
                        HapticsManager.lightImpact()
                        viewModel.ignoreTodayShootPromptForToday()
                    }
                )
                contentPane
                quickActions
                dashboardSwitcher
            }
            if let stickyDenseMonth, shouldShowDenseStickyPeriod {
                DenseScheduleFloatingPeriodIndicator(month: stickyDenseMonth)
                    .padding(.top, 8)
                    .transition(reduceMotion ? .opacity : .scale(scale: 0.94).combined(with: .opacity))
                    .zIndex(2)
            }
            if showingAddFlow {
                AddScheduleFlowView(useFloatingWindow: true, onClose: {
                    withAnimation(AnimationTokens.sheetTransition) {
                        showingAddFlow = false
                    }
                })
                .zIndex(3)
            }
        }
        .navigationTitle("档期")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                if viewMode == .list {
                    ScheduleListDisplayModeSwitcher(selection: $listDisplayMode, compact: true)
                }
            }
        }
        .navigationDestination(item: $quickRoute) { route in
            switch route {
            case .add:
                AddScheduleFlowView()
            case .lookup, .dispatch:
                OrderLookupHubView()
            case .share:
                PlaceholderPage(
                    config: PlaceholderConfig(
                        title: "分享档期",
                        message: "分享入口已保留，后续可接海报、链接和日历导出能力。",
                        symbol: "square.and.arrow.up"
                    )
                )
            }
        }
    }

    private var dashboardSwitcher: some View {
        PageSection {
            SectionHeader(title: "排期视图", subtitle: "月历看全局，列表看执行顺序，热度预览辅助判断是否继续占档")
            Picker("View Mode", selection: $viewMode) {
                ForEach(ScheduleViewMode.allCases) { mode in
                    Text(mode.rawValue).tag(mode)
                }
            }
            .pickerStyle(.segmented)
        }
    }

    @ViewBuilder
    private var contentPane: some View {
        switch viewMode {
        case .month:
            monthWorkbench
        case .list:
            agendaWorkbench
        case .preview:
            previewWorkbench
        }
    }

    private var monthWorkbench: some View {
        VStack(alignment: .leading, spacing: 14) {
            CalendarBoard(events: viewModel.schedules, selectedDate: $selectedDate)
            VStack(alignment: .leading, spacing: 12) {
                Text(daySummaryTitle)
                    .font(AppFonts.body(16, weight: .semibold))
                    .foregroundStyle(AppColors.primaryText)
                if viewModel.events(on: selectedDate).isEmpty {
                    EmptyPlaceholderBlock(
                        title: "这一天还没有档期",
                        message: "可以直接从上方日期进入空档视角，决定是继续开放接单还是补录既有安排。",
                        symbol: "calendar.badge.plus"
                    )
                } else {
                    ForEach(viewModel.events(on: selectedDate)) { event in
                        ScheduleAgendaCard(event: event)
                    }
                }
            }
        }
    }

    private var agendaWorkbench: some View {
        VStack(alignment: .leading, spacing: 12) {
            if viewModel.schedules.isEmpty {
                EmptyPlaceholderBlock(
                    title: "还没有任何档期",
                    message: "先录入本周工作安排，列表会自动按时间顺序整理成 agenda。",
                    symbol: "list.bullet.rectangle"
                )
            } else {
                Group {
                    switch listDisplayMode {
                    case .card:
                        VStack(spacing: 12) {
                            ForEach(viewModel.schedules) { event in
                                ScheduleAgendaCard(event: event)
                            }
                        }
                    case .dense:
                        DenseScheduleList(events: viewModel.schedules)
                            .onPreferenceChange(DenseScheduleMonthHeaderPreferenceKey.self) { markers in
                                denseMonthMarkers = markers
                                updateStickyDenseMonth()
                            }
                            .onPreferenceChange(DenseScheduleListFramePreferenceKey.self) { frame in
                                denseListFrame = frame
                                updateStickyDenseMonth()
                            }
                    }
                }
                .id(listDisplayMode)
                .transition(listDisplayTransition)
            }
        }
        .animation(reduceMotion ? .easeOut(duration: 0.18) : AnimationTokens.contentTakeover, value: listDisplayMode)
    }

    private var previewWorkbench: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "排期机会预览", subtitle: "这里只看和排期直接相关的机会信号，完整信息放到热度页")
            HStack(spacing: 12) {
                ForEach(viewModel.recommendedOpportunities) { item in
                    OpportunityCard(item: item)
                }
            }
            NavigationLink {
                TrendDashboardView()
            } label: {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("进入完整热度页")
                            .font(AppFonts.body(15, weight: .semibold))
                            .foregroundStyle(AppColors.primaryText)
                        Text("继续看城市排名、单源和查档 / 发单入口")
                            .font(AppFonts.body(12))
                            .foregroundStyle(AppColors.secondaryText)
                    }
                    Spacer()
                    Image(systemName: "arrow.right")
                        .foregroundStyle(AppColors.actionRed)
                }
                .padding(16)
                .surfaceCard()
            }
            .buttonStyle(.plain)
        }
    }

    private var quickActions: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "快捷动作", subtitle: "围绕记档期的高频入口全部收在这里，减少来回找功能")
            ActionTileGrid(actions: viewModel.scheduleQuickActions) { action in
                HapticsManager.lightImpact()
                if action.route == .add {
                    showingAddFlow = true
                } else {
                    quickRoute = action.route
                }
            }
        }
    }

    private var daySummaryTitle: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "M 月 d 日"
        return "\(formatter.string(from: selectedDate)) 的档期"
    }

    private var listDisplayTransition: AnyTransition {
        if reduceMotion {
            return .opacity
        }

        return .asymmetric(
            insertion: .offset(y: 10).combined(with: .opacity),
            removal: .offset(y: -6).combined(with: .opacity)
        )
    }

    private var shouldShowDenseStickyPeriod: Bool {
        viewMode == .list && listDisplayMode == .dense && stickyDenseMonth != nil
    }

    private func updateStickyDenseMonth() {
        guard viewMode == .list, listDisplayMode == .dense else {
            stickyDenseMonth = nil
            return
        }

        let markers = denseMonthMarkers.sorted { $0.month < $1.month }
        guard !markers.isEmpty, !denseListFrame.isNull else {
            stickyDenseMonth = nil
            return
        }

        let stickyThreshold: CGFloat = 8
        let listVisibleUpperBound: CGFloat = 132

        guard denseListFrame.minY < listVisibleUpperBound, denseListFrame.maxY > stickyThreshold + 24 else {
            stickyDenseMonth = nil
            return
        }

        let current = markers.last(where: { $0.minY <= stickyThreshold }) ?? markers.first
        let shouldShow = (markers.first?.minY ?? .greatestFiniteMagnitude) <= stickyThreshold

        if shouldShow {
            stickyDenseMonth = current?.month
        } else {
            stickyDenseMonth = nil
        }
    }
}

private struct CalendarBoard: View {
    let events: [ScheduleEvent]
    @Binding var selectedDate: Date

    private let calendar = Calendar.current
    private let columns = Array(repeating: GridItem(.flexible(), spacing: 0), count: 7)

    var body: some View {
        PageSection {
            Text(monthTitle)
                .font(AppFonts.body(16, weight: .semibold))
                .foregroundStyle(AppColors.primaryText)
            LazyVGrid(columns: columns, spacing: 0) {
                ForEach(weekdayTitles, id: \.self) { title in
                    Text(title)
                        .font(AppFonts.body(12, weight: .semibold))
                        .foregroundStyle(AppColors.secondaryText)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                }
                ForEach(days) { day in
                    Button {
                        if let date = day.date {
                            selectedDate = calendar.startOfDay(for: date)
                        }
                    } label: {
                        VStack(spacing: 8) {
                            if let date = day.date {
                                Text("\(calendar.component(.day, from: date))")
                                    .font(AppFonts.body(14, weight: .semibold))
                                    .foregroundStyle(textColor(for: day))
                                    .frame(width: 30, height: 30)
                                    .background(
                                        Circle()
                                            .fill(backgroundColor(for: day))
                                    )
                                HStack(spacing: 3) {
                                    ForEach(day.statusColors.indices, id: \.self) { index in
                                        day.statusColors[index]
                                            .frame(width: 5, height: 5)
                                            .clipShape(Circle())
                                    }
                                }
                                .frame(height: 7)
                            } else {
                                Spacer()
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 58)
                        .background(AppColors.surface)
                        .overlay(Rectangle().stroke(AppColors.border, lineWidth: 0.5))
                    }
                    .buttonStyle(.plain)
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: AppSpacing.radius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: AppSpacing.radius, style: .continuous)
                    .stroke(AppColors.border, lineWidth: 1)
            )
        }
    }

    private var monthTitle: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "yyyy 年 M 月"
        return formatter.string(from: .now)
    }

    private var weekdayTitles: [String] {
        ["日", "一", "二", "三", "四", "五", "六"]
    }

    private var days: [CalendarDay] {
        let monthStart = calendar.date(from: calendar.dateComponents([.year, .month], from: .now)) ?? .now
        let monthRange = calendar.range(of: .day, in: .month, for: monthStart) ?? 1..<31
        let firstWeekday = calendar.component(.weekday, from: monthStart) - 1
        let totalCells = 42
        var result: [CalendarDay] = []

        for index in 0..<totalCells {
            let dayOffset = index - firstWeekday
            if dayOffset >= 0 && dayOffset < monthRange.count {
                let date = calendar.date(byAdding: .day, value: dayOffset, to: monthStart) ?? monthStart
                let matches = events.filter { calendar.isDate($0.date, inSameDayAs: date) }
                result.append(
                    CalendarDay(
                        date: date,
                        isCurrentMonth: true,
                        isToday: calendar.isDateInToday(date),
                        isSelected: calendar.isDate(selectedDate, inSameDayAs: date),
                        statusColors: matches.prefix(3).map(\.status.color)
                    )
                )
            } else {
                result.append(CalendarDay(date: nil, isCurrentMonth: false, isToday: false, isSelected: false, statusColors: []))
            }
        }
        return result
    }

    private func textColor(for day: CalendarDay) -> Color {
        if day.isToday || day.isSelected {
            return .white
        }
        return day.isCurrentMonth ? AppColors.primaryText : AppColors.secondaryText.opacity(0.4)
    }

    private func backgroundColor(for day: CalendarDay) -> Color {
        if day.isToday {
            return AppColors.actionRed
        }
        if day.isSelected {
            return AppColors.primaryText
        }
        return .clear
    }

    private struct CalendarDay: Identifiable {
        let id = UUID()
        let date: Date?
        let isCurrentMonth: Bool
        let isToday: Bool
        let isSelected: Bool
        let statusColors: [Color]
    }
}
