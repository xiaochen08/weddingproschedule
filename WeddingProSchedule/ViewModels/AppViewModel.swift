import Combine
import Foundation
import SwiftUI

private enum TodayShootPromptAction: String {
    case completed
    case ignored
}

@MainActor
final class AppViewModel: ObservableObject {
    @Published var schedules: [ScheduleEvent]
    @Published var heatMetrics: [HeatMetric]
    @Published var cityHeat: [CityHeat]
    @Published var leads: [LeadItem]
    @Published var portfolioItems: [PortfolioItem]

    private let todayPromptStorageKey = "schedule.today-shoot-prompt-actions"

    init() {
        self.schedules = MockData.scheduleEvents.sorted { $0.date < $1.date }
        self.heatMetrics = MockData.heatMetrics
        self.cityHeat = MockData.cityHeat
        self.leads = MockData.leadItems
        self.portfolioItems = MockData.portfolioItems
    }

    var nextUpcomingEvent: ScheduleEvent? {
        schedules.first(where: { $0.date >= Calendar.current.startOfDay(for: .now) })
    }

    var upcomingShootEvents: [ScheduleEvent] {
        schedules.filter { $0.date >= Calendar.current.startOfDay(for: .now) && $0.isShootEvent }
    }

    var nextFutureShootEvent: ScheduleEvent? {
        let today = Calendar.current.startOfDay(for: .now)
        return upcomingShootEvents.first(where: { $0.date > today })
    }

    var todayEvents: [ScheduleEvent] {
        schedules.filter { Calendar.current.isDateInToday($0.date) }
    }

    var todayShootEvents: [ScheduleEvent] {
        todayEvents.filter(\.isShootEvent)
    }

    var todayTargetEvent: ScheduleEvent? {
        todayShootEvents.sorted(by: isHigherPriorityTodayEvent).first
    }

    var upcomingWeekEvents: [ScheduleEvent] {
        let start = Calendar.current.startOfDay(for: .now)
        let end = Calendar.current.date(byAdding: .day, value: 7, to: start) ?? start
        return schedules.filter { $0.date >= start && $0.date < end }
    }

    var statusCounts: [ScheduleStatusCount] {
        ScheduleStatus.allCases.map { status in
            ScheduleStatusCount(
                title: status.shortLabel,
                count: schedules.filter { $0.status == status }.count,
                tint: status.color
            )
        }
    }

    var dashboardSummary: ScheduleDashboardSummary {
        let todayModeActive = !todayShootEvents.isEmpty && !isTodayPromptSuppressed
        let nextShootHeadline: String
        let nextShootHighlight: String?
        let nextShootDetail: String
        let mode: ScheduleDashboardMode
        let showsTodayPrompt: Bool
        let todayPromptQuestion: String

        if todayModeActive, let todayTargetEvent {
            mode = .today
            showsTodayPrompt = true
            todayPromptQuestion = makeTodayPromptQuestion(for: todayTargetEvent)

            if todayShootEvents.count == 1 {
                nextShootHeadline = "今天有一场\(todayTargetEvent.sessionType.shootCategoryLabel)拍摄"
            } else {
                nextShootHeadline = "今天有 \(todayShootEvents.count) 场拍摄"
            }
            nextShootHighlight = nil
            nextShootDetail = formattedDashboardDetail(for: todayTargetEvent)
        } else if let next = nextFutureShootEvent {
            mode = .future
            showsTodayPrompt = false
            todayPromptQuestion = ""
            let days = max(0, Calendar.current.dateComponents([.day], from: Calendar.current.startOfDay(for: .now), to: next.date).day ?? 0)
            let shootCategory = next.sessionType.shootCategoryLabel
            switch days {
            case 1:
                nextShootHeadline = "明天有一场\(shootCategory)拍摄"
                nextShootHighlight = nil
            default:
                nextShootHeadline = "下一场拍摄还有"
                nextShootHighlight = "\(days)天"
            }
            nextShootDetail = formattedDashboardDetail(for: next)
        } else {
            mode = .empty
            showsTodayPrompt = false
            todayPromptQuestion = ""
            nextShootHeadline = "近期还没有下一场拍摄"
            nextShootHighlight = nil
            nextShootDetail = "当前没有待执行拍摄，点击右上角先录入新的档期。"
        }

        let monthShootEvents = upcomingShootEvents.filter {
            Calendar.current.isDate($0.date, equalTo: .now, toGranularity: .month)
        }
        let monthHeadline = "本月还有拍摄 \(monthShootEvents.count) 场"
        let monthDetail = monthShootEvents.isEmpty ? "这个月暂时没有待执行拍摄安排" : "\(formattedMonth(.now)) 已录 \(monthShootEvents.count) 场待执行拍摄"

        let streak = longestConsecutiveShootStreak(in: upcomingShootEvents)
        let streakHeadline = "有连续拍摄 \(streak.count) 场"
        let streakDetail = streak.count <= 1 ? "当前没有连续日期拍摄安排" : streak.rangeLabel

        return ScheduleDashboardSummary(
            mode: mode,
            nextShootHeadline: nextShootHeadline,
            nextShootHighlight: nextShootHighlight,
            nextShootDetail: nextShootDetail,
            monthHeadline: monthHeadline,
            monthDetail: monthDetail,
            streakHeadline: streakHeadline,
            streakDetail: streakDetail,
            showsTodayPrompt: showsTodayPrompt,
            todayPromptQuestion: todayPromptQuestion
        )
    }

    var scheduleQuickActions: [ScheduleQuickAction] {
        [
            ScheduleQuickAction(title: "新增档期", subtitle: "从已定、预留、封闭开始录入", symbol: "calendar.badge.plus", tint: AppColors.actionRed, route: .add),
            ScheduleQuickAction(title: "查档", subtitle: "按日期和身份筛可接", symbol: "calendar.badge.clock", tint: AppColors.functionYellow, route: .lookup),
            ScheduleQuickAction(title: "发单", subtitle: "快速分发需求与撮合", symbol: "paperplane", tint: AppColors.rewardGreen, route: .dispatch),
            ScheduleQuickAction(title: "分享档期", subtitle: "保留分享和导出入口", symbol: "square.and.arrow.up", tint: AppColors.primaryText, route: .share)
        ]
    }

    var recommendedOpportunities: [OpportunityPreviewItem] {
        [
            OpportunityPreviewItem(title: "本周可接窗口", subtitle: "结合现有排期判断还可承接的档期容量", value: "\(max(0, 7 - upcomingWeekEvents.count)) 天", tint: AppColors.rewardGreen),
            OpportunityPreviewItem(title: "高热城市", subtitle: cityHeat.first?.demandLabel ?? "需求正在升温", value: cityHeat.first.map { "\($0.city) \($0.score)" } ?? "暂无", tint: AppColors.actionRed),
            OpportunityPreviewItem(title: "最近单源", subtitle: leads.first?.title ?? "暂无单源", value: leads.first?.budget ?? "待更新", tint: AppColors.functionYellow)
        ]
    }

    var profileSnapshot: ProfileSnapshot {
        ProfileSnapshot(
            title: "Wedding Pro",
            subtitle: "婚礼从业者排期工具 · 已定 / 预留 / 封闭一屏管理",
            upcomingLabel: nextUpcomingEvent.map { formattedShortDate($0.date) + " · " + $0.city + " · " + $0.sessionType.rawValue } ?? "近期暂无已录档期",
            scheduleCount: "\(schedules.count)",
            bookedCount: "\(schedules.filter { $0.status == .booked }.count)",
            assetCount: "\(portfolioItems.count)"
        )
    }

    func events(on date: Date) -> [ScheduleEvent] {
        schedules.filter { Calendar.current.isDate($0.date, inSameDayAs: date) }
    }

    func addSchedule(draft: ScheduleDraft) {
        guard let status = draft.status, let sessionType = draft.sessionType else { return }

        let newEvent = ScheduleEvent(
            title: derivedTitle(for: sessionType, venue: draft.venue),
            city: draft.city.isEmpty ? "待补充城市" : draft.city,
            venue: draft.venue.isEmpty ? "待补充场地" : draft.venue,
            date: draft.date,
            status: status,
            sessionType: sessionType,
            partySide: draft.partySide,
            contactName: draft.contactName.isEmpty ? "待补充联系人" : draft.contactName,
            phone: draft.phone.isEmpty ? "待补充电话" : draft.phone,
            note: draft.note.isEmpty ? "已创建本地 Mock 档期" : draft.note,
            totalPrice: draft.totalPrice.isEmpty ? "待报价" : draft.totalPrice,
            depositPaid: draft.depositPaid.isEmpty ? "0" : draft.depositPaid
        )
        schedules.append(newEvent)
        schedules.sort { $0.date < $1.date }
    }

    func markTodayShootPromptCompleted() {
        persistTodayPromptAction(.completed)
    }

    func ignoreTodayShootPromptForToday() {
        persistTodayPromptAction(.ignored)
    }

    func keepTodayShootPromptVisible() {
        objectWillChange.send()
    }

    private func derivedTitle(for sessionType: ScheduleSessionType, venue: String) -> String {
        if venue.isEmpty {
            return sessionType.rawValue
        }
        return sessionType.rawValue + " · " + venue
    }

    private func formattedShortDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "M 月 d 日"
        return formatter.string(from: date)
    }

    private func formattedDashboardDetail(for event: ScheduleEvent) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "M 月 d 日 EEEE"
        return "\(formatter.string(from: event.date)) · \(event.city) · \(event.sessionType.rawValue)"
    }

    private func formattedMonth(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "M 月"
        return formatter.string(from: date)
    }

    private func longestConsecutiveShootStreak(in events: [ScheduleEvent]) -> (count: Int, rangeLabel: String) {
        let calendar = Calendar.current
        let uniqueDates = Array(Set(events.map { calendar.startOfDay(for: $0.date) })).sorted()

        guard let first = uniqueDates.first else {
            return (0, "当前没有连续日期拍摄安排")
        }

        var bestStart = first
        var bestEnd = first
        var bestCount = 1

        var currentStart = first
        var currentEnd = first
        var currentCount = 1

        for date in uniqueDates.dropFirst() {
            let gap = calendar.dateComponents([.day], from: currentEnd, to: date).day ?? 0
            if gap == 1 {
                currentEnd = date
                currentCount += 1
            } else {
                if currentCount > bestCount {
                    bestCount = currentCount
                    bestStart = currentStart
                    bestEnd = currentEnd
                }
                currentStart = date
                currentEnd = date
                currentCount = 1
            }
        }

        if currentCount > bestCount {
            bestCount = currentCount
            bestStart = currentStart
            bestEnd = currentEnd
        }

        return (bestCount, formattedRange(from: bestStart, to: bestEnd, count: bestCount))
    }

    private func formattedRange(from start: Date, to end: Date, count: Int) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "M月d日"

        if count <= 1 {
            return "\(formatter.string(from: start)) 单日安排"
        }

        return "\(formatter.string(from: start)) - \(formatter.string(from: end)) 连续 \(count) 天"
    }

    private var isTodayPromptSuppressed: Bool {
        !persistedTodayPromptActions().isEmpty
    }

    private func makeTodayPromptQuestion(for event: ScheduleEvent) -> String {
        if let timeLabel = event.sessionType.todayPromptTimeLabel {
            return "今天\(timeLabel)的\(event.sessionType.shootCategoryLabel)拍摄是否完成？"
        }
        return "今天的\(event.sessionType.shootCategoryLabel)拍摄是否完成？"
    }

    private func isHigherPriorityTodayEvent(_ lhs: ScheduleEvent, _ rhs: ScheduleEvent) -> Bool {
        if lhs.sessionType.todaySortPriority != rhs.sessionType.todaySortPriority {
            return lhs.sessionType.todaySortPriority < rhs.sessionType.todaySortPriority
        }

        if lhs.venue != rhs.venue {
            return lhs.venue < rhs.venue
        }

        return lhs.contactName < rhs.contactName
    }

    private func persistTodayPromptAction(_ action: TodayShootPromptAction) {
        guard let todayTargetEvent else { return }

        var rawActions = rawTodayPromptActions()
        rawActions[todayTargetEvent.dashboardStableKey] = action.rawValue
        UserDefaults.standard.set(rawActions, forKey: todayPromptStorageKey)
        objectWillChange.send()
    }

    private func persistedTodayPromptActions() -> [String: TodayShootPromptAction] {
        rawTodayPromptActions().compactMapValues(TodayShootPromptAction.init(rawValue:))
    }

    private func rawTodayPromptActions() -> [String: String] {
        let stored = UserDefaults.standard.dictionary(forKey: todayPromptStorageKey) as? [String: String] ?? [:]
        let todayPrefix = todayActionPrefix
        let filtered = stored.filter { $0.key.hasPrefix(todayPrefix) }

        if filtered != stored {
            UserDefaults.standard.set(filtered, forKey: todayPromptStorageKey)
        }

        return filtered
    }

    private var todayActionPrefix: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd|"
        return formatter.string(from: Calendar.current.startOfDay(for: .now))
    }
}
