import SwiftUI

struct DenseScheduleMonthHeaderMarker: Equatable, Identifiable {
    let month: Date
    let minY: CGFloat

    var id: Date { month }
}

struct DenseScheduleFloatingPeriodIndicator: View {
    let month: Date

    var body: some View {
        VStack(spacing: 1) {
            Text(yearText)
                .font(AppFonts.body(10, weight: .semibold))
                .foregroundStyle(AppColors.secondaryText)
                .monospacedDigit()

            Text(monthText)
                .font(AppFonts.display(24, weight: .black))
                .foregroundStyle(AppColors.primaryText)
                .tracking(-0.8)
                .scaleEffect(x: 1.0, y: 1.0, anchor: .center)
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 10)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(Color.white.opacity(0.96))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(AppColors.border.opacity(0.9), lineWidth: 1)
        )
        .shadow(color: Color.black.opacity(0.06), radius: 14, x: 0, y: 6)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    private var yearText: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "yyyy 年"
        return formatter.string(from: month)
    }

    private var monthText: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "M 月"
        return formatter.string(from: month)
    }
}

struct DenseScheduleMonthHeaderPreferenceKey: PreferenceKey {
    static var defaultValue: [DenseScheduleMonthHeaderMarker] = []

    static func reduce(value: inout [DenseScheduleMonthHeaderMarker], nextValue: () -> [DenseScheduleMonthHeaderMarker]) {
        value.append(contentsOf: nextValue())
    }
}

struct DenseScheduleListFramePreferenceKey: PreferenceKey {
    static var defaultValue: CGRect = .null

    static func reduce(value: inout CGRect, nextValue: () -> CGRect) {
        let next = nextValue()
        if !next.isNull {
            value = next
        }
    }
}

struct ScheduleListDisplayModeSwitcher: View {
    @Binding var selection: ScheduleListDisplayMode
    var compact: Bool = false

    var body: some View {
        HStack(spacing: 4) {
            ForEach(ScheduleListDisplayMode.allCases) { mode in
                Button {
                    HapticsManager.lightImpact()
                    selection = mode
                } label: {
                    Image(systemName: mode.symbol)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(selection == mode ? AppColors.primaryText : AppColors.secondaryText)
                        .frame(width: compact ? 32 : 44, height: compact ? 32 : 36)
                        .background(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .fill(selection == mode ? Color.white : Color.clear)
                        )
                }
                .buttonStyle(.plain)
                .accessibilityLabel(mode.accessibilityTitle)
                .accessibilityAddTraits(selection == mode ? .isSelected : [])
            }
        }
        .padding(compact ? 3 : 4)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(AppColors.mutedSurface)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(AppColors.border, lineWidth: 1)
        )
        .accessibilityElement(children: .contain)
        .accessibilityLabel("列表显示模型")
    }
}

private extension ScheduleListDisplayMode {
    var symbol: String {
        switch self {
        case .card:
            return "square.grid.2x2"
        case .dense:
            return "list.bullet"
        }
    }

    var accessibilityTitle: String {
        switch self {
        case .card:
            return "卡片视图"
        case .dense:
            return "列表视图"
        }
    }
}

struct DenseScheduleList: View {
    let events: [ScheduleEvent]

    private let calendar = Calendar.current
    private var currentYear: Int { calendar.component(.year, from: .now) }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(yearSections) { yearSection in
                if yearSection.year != currentYear {
                    DenseScheduleYearHeader(year: yearSection.year, count: yearSection.totalCount)
                        .padding(.top, yearSection.id == yearSections.first?.id ? 0 : 14)
                }

                VStack(alignment: .leading, spacing: 0) {
                    ForEach(yearSection.monthSections) { monthSection in
                        DenseScheduleMonthHeader(month: monthSection.month, count: monthSection.events.count)
                            .padding(.top, monthSection.id == yearSection.monthSections.first?.id ? 4 : 10)

                        VStack(spacing: 0) {
                            ForEach(Array(monthSection.events.enumerated()), id: \.element.id) { index, event in
                                DenseScheduleRow(event: event)

                                if index < monthSection.events.count - 1 {
                                    Divider()
                                        .background(AppColors.border)
                                        .padding(.leading, 0)
                                }
                            }
                        }
                        .background(AppColors.surface)
                    }
                }
            }
        }
        .background(
            GeometryReader { proxy in
                Color.clear.preference(
                    key: DenseScheduleListFramePreferenceKey.self,
                    value: proxy.frame(in: .named(pageContainerScrollSpace))
                )
            }
        )
    }

    private var yearSections: [DenseScheduleYearSection] {
        let groupedByYear = Dictionary(grouping: events) { event in
            calendar.component(.year, from: event.date)
        }

        return groupedByYear.keys
            .sorted()
            .map { year in
                let yearEvents = groupedByYear[year, default: []].sorted { $0.date < $1.date }
                let monthGroups = Dictionary(grouping: yearEvents) { event in
                    calendar.date(from: calendar.dateComponents([.year, .month], from: event.date)) ?? event.date
                }

                return DenseScheduleYearSection(
                    year: year,
                    monthSections: monthGroups.keys
                        .sorted()
                        .map { month in
                            DenseScheduleMonthSection(
                                month: month,
                                events: monthGroups[month, default: []].sorted { $0.date < $1.date }
                            )
                        }
                )
            }
    }
}

private struct DenseScheduleYearSection: Identifiable {
    let year: Int
    let monthSections: [DenseScheduleMonthSection]

    var id: Int { year }
    var totalCount: Int { monthSections.reduce(0) { $0 + $1.events.count } }
}

private struct DenseScheduleMonthSection: Identifiable {
    let month: Date
    let events: [ScheduleEvent]

    var id: Date { month }
}

private struct DenseScheduleYearHeader: View {
    let year: Int
    let count: Int

    var body: some View {
        ZStack {
            HStack(spacing: 10) {
                headerLine
                Text("\(formattedYear) 年")
                    .font(AppFonts.display(34, weight: .bold))
                    .foregroundStyle(AppColors.primaryText)
                    .monospacedDigit()
                    .fixedSize()
                headerLine
            }
            .frame(maxWidth: .infinity, alignment: .center)

            HStack(spacing: 0) {
                Spacer()
                Text("共计 \(count) 单")
                    .font(AppFonts.body(10, weight: .semibold))
                    .foregroundStyle(AppColors.secondaryText)
                    .monospacedDigit()
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: 50)
        .padding(.horizontal, 2)
        .background(AppColors.mutedSurface)
    }

    private var formattedYear: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.groupingSeparator = ","
        return formatter.string(from: NSNumber(value: year)) ?? "\(year)"
    }

    private var headerLine: some View {
        Rectangle()
            .fill(AppColors.border)
            .frame(width: 28, height: 1)
    }
}

private struct DenseScheduleMonthHeader: View {
    let month: Date
    let count: Int

    var body: some View {
        ZStack {
            HStack(spacing: 10) {
                headerLine
                Text(monthTitle)
                    .font(AppFonts.display(34, weight: .black))
                    .foregroundStyle(AppColors.primaryText)
                    .tracking(-1.2)
                    .scaleEffect(x: 1.0, y: 0.85, anchor: .center)
                    .fixedSize()
                headerLine
            }
            .frame(maxWidth: .infinity, alignment: .center)

            HStack(spacing: 0) {
                Spacer()
                Text("共计 \(count) 单")
                    .font(AppFonts.body(10, weight: .semibold))
                    .foregroundStyle(AppColors.secondaryText)
                    .monospacedDigit()
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: 50)
        .padding(.horizontal, 2)
        .background(AppColors.mutedSurface)
        .background(
            GeometryReader { proxy in
                Color.clear.preference(
                    key: DenseScheduleMonthHeaderPreferenceKey.self,
                    value: [
                        DenseScheduleMonthHeaderMarker(
                            month: month,
                            minY: proxy.frame(in: .named(pageContainerScrollSpace)).minY
                        )
                    ]
                )
            }
        )
    }

    private var headerLine: some View {
        Rectangle()
            .fill(AppColors.border)
            .frame(width: 28, height: 1)
    }

    private var monthTitle: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "M 月"
        return formatter.string(from: month)
    }
}

private struct DenseScheduleRow: View {
    let event: ScheduleEvent

    var body: some View {
        ZStack {
            centeredContentColumn
                .padding(.horizontal, 88)

            HStack(alignment: .center, spacing: 0) {
                leftDateColumn
                    .frame(width: 84, alignment: .leading)

                Spacer(minLength: 0)

                statusDot
                    .padding(.trailing, 2)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .frame(minHeight: 52, alignment: .center)
        .padding(.horizontal, 2)
        .padding(.vertical, 5)
        .contentShape(Rectangle())
    }

    private var leftDateColumn: some View {
        VStack(alignment: .leading, spacing: 1) {
            HStack(alignment: .firstTextBaseline, spacing: 3) {
                Text(dayText)
                    .font(AppFonts.display(19, weight: .bold))
                    .foregroundStyle(AppColors.primaryText)
                    .monospacedDigit()

                Text(sessionHint)
                    .font(AppFonts.body(9.5, weight: .semibold))
                    .foregroundStyle(AppColors.secondaryText)
            }

            Text(secondaryDateLine)
                .font(AppFonts.body(9.5, weight: .semibold))
                .foregroundStyle(AppColors.secondaryText)
                .lineLimit(1)
        }
    }

    private var centeredContentColumn: some View {
        VStack(alignment: .center, spacing: 1) {
            Text(primaryTitle)
                .font(AppFonts.display(15, weight: .bold))
                .foregroundStyle(AppColors.primaryText)
                .lineLimit(1)
                .fixedSize(horizontal: false, vertical: true)

            Text(secondaryTitle)
                .font(AppFonts.body(9.5, weight: .semibold))
                .foregroundStyle(AppColors.secondaryText)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
    }

    private var statusDot: some View {
        Circle()
            .fill(event.status.color)
            .frame(width: 5, height: 5)
    }

    private var dayText: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "dd日"
        return formatter.string(from: event.date)
    }

    private var secondaryDateLine: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "M月d日 EEEE"
        return formatter.string(from: event.date).replacingOccurrences(of: "星期", with: "周")
    }

    private var sessionHint: String {
        event.sessionType.denseTimeHint
    }

    private var primaryTitle: String {
        let trimmedTitle = event.title.trimmingCharacters(in: .whitespacesAndNewlines)
        let fallbackTitles = Set(ScheduleSessionType.allCases.map(\.rawValue))

        if !trimmedTitle.isEmpty && !fallbackTitles.contains(trimmedTitle) {
            return trimmedTitle
        }

        if !event.venue.isEmpty, event.venue != "待补充场地" {
            return event.venue
        }

        if !event.contactName.isEmpty, event.contactName != "待补充联系人" {
            return event.contactName
        }

        return trimmedTitle.isEmpty ? event.sessionType.rawValue : trimmedTitle
    }

    private var secondaryTitle: String {
        let venue = event.venue == "待补充场地" ? nil : event.venue
        let city = event.city == "待补充城市" ? nil : event.city
        let contact = event.contactName == "待补充联系人" ? nil : event.contactName

        let candidates = [venue, city, contact]
            .compactMap { $0 }
            .filter { !$0.isEmpty && $0 != primaryTitle }

        return candidates.first ?? event.status.rawValue
    }
}
