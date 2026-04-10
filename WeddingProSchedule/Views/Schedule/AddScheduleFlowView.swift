import SwiftUI

struct AddScheduleFlowView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @EnvironmentObject private var viewModel: AppViewModel
    let useFloatingWindow: Bool
    let onClose: (() -> Void)?

    @State private var draft = ScheduleDraft()
    @State private var currentStep: AddScheduleStep = .status
    @State private var selectedYear = Calendar.current.component(.year, from: .now)
    @State private var selectedMonth = Calendar.current.component(.month, from: .now)
    @State private var selectedDay = Calendar.current.component(.day, from: .now)
    @State private var showSuccess = false
    @State private var successMessage = ""

    init(useFloatingWindow: Bool = false, onClose: (() -> Void)? = nil) {
        self.useFloatingWindow = useFloatingWindow
        self.onClose = onClose
    }

    var body: some View {
        Group {
            if useFloatingWindow {
                FloatingWindowModal {
                    flowContent
                }
            } else {
                flowContent
            }
        }
        .onAppear {
            syncDateComponents(from: draft.date)
        }
    }

    private var flowContent: some View {
        ZStack {
            PageContainer {
                flowTopBar
                FlowStepHeader(step: currentStep)
                stepContent
                    .id(currentStep)
                    .transition(stepTransition)
                    .animation(reduceMotion ? .easeOut(duration: 0.18) : AnimationTokens.contentTakeover, value: currentStep)
            }
            .safeAreaInset(edge: .bottom) {
                if let buttonTitle = bottomButtonTitle {
                    bottomBar(title: buttonTitle)
                }
            }
        }
        .background(AppColors.background)
        .overlay {
            if showSuccess {
                CelebrationSuccessOverlay(
                    message: successMessage,
                    subtitle: ""
                )
                    .transition(reduceMotion ? .opacity : .scale(scale: 0.96).combined(with: .opacity))
                    .zIndex(2)
            }
        }
    }

    private var flowTopBar: some View {
        HStack {
            Button(currentStep == .status ? "关闭" : "上一步") {
                handleLeadingAction()
            }
            .buttonStyle(QuietButtonStyle())
            .frame(minWidth: 92, alignment: .leading)

            Spacer()

            Text("新增档期")
                .font(AppFonts.body(15, weight: .semibold))
                .foregroundStyle(AppColors.primaryText)

            Spacer()

            Color.clear
                .frame(width: 56, height: 20)
        }
        .padding(.top, 2)
    }

    @ViewBuilder
    private var stepContent: some View {
        switch currentStep {
        case .status:
            statusSelectionStep
        case .date:
            dateSelectionStep
        case .session:
            sessionSelectionStep
        case .details:
            detailsStep
        }
    }

    private var statusSelectionStep: some View {
        VStack(alignment: .leading, spacing: 14) {
            ForEach(statusRows, id: \.self) { row in
                HStack(spacing: 12) {
                    ForEach(row, id: \.self) { status in
                        Button {
                            draft.status = status
                            HapticsManager.selection()
                            advance(to: .date)
                        } label: {
                            StatusSelectionCard(status: status, isSelected: draft.status == status)
                        }
                        .buttonStyle(PopupCardButtonStyle(tint: status.color, cornerRadius: AppSpacing.radius))
                    }
                    if row.count == 1 {
                        Spacer(minLength: 0)
                    }
                }
            }
        }
    }

    private var dateSelectionStep: some View {
        VStack(alignment: .leading, spacing: 16) {
            dateHeroCard

            PageSection {
                HStack(alignment: .center, spacing: 10) {
                    dateWheelColumn(title: "年份", selection: $selectedYear, values: yearOptions, suffix: "年")
                    dateWheelColumn(title: "月份", selection: $selectedMonth, values: monthOptions, suffix: "月")
                    dateWheelColumn(title: "日期", selection: $selectedDay, values: dayOptions, suffix: "日")
                }
                .frame(height: 210)
            }
            .onChange(of: selectedYear) { _, _ in
                clampDayAndUpdateDate()
            }
            .onChange(of: selectedMonth) { _, _ in
                clampDayAndUpdateDate()
            }
            .onChange(of: selectedDay) { _, _ in
                updateDraftDate()
            }
        }
    }

    private var sessionSelectionStep: some View {
        VStack(alignment: .leading, spacing: 12) {
            ForEach(ScheduleSessionType.allCases) { session in
                Button {
                    draft.sessionType = session
                    HapticsManager.selection()
                    advance(to: .details)
                } label: {
                    SessionSelectionCard(session: session, isSelected: draft.sessionType == session)
                }
                .buttonStyle(PopupCardButtonStyle(tint: session.accent, cornerRadius: AppSpacing.radius))
            }
        }
    }

    private var detailsStep: some View {
        VStack(alignment: .leading, spacing: 14) {
            detailHeroCard

            PageSection {
                VStack(spacing: 12) {
                    FlowInputField(title: "婚礼所在地", placeholder: "输入城市", text: $draft.city)
                    FlowInputField(title: "场地", placeholder: "输入酒店或场地名称", text: $draft.venue)
                    partySidePicker
                    FlowInputField(title: "联系人", placeholder: "例如：新郎 / 新娘 / 统筹", text: $draft.contactName)
                    FlowInputField(title: "电话", placeholder: "输入联系电话", text: $draft.phone, keyboardType: .phonePad)

                    HStack(alignment: .top, spacing: 10) {
                        FlowInputField(title: "总价", placeholder: "例如：7000", text: $draft.totalPrice, keyboardType: .numberPad)
                        FlowInputField(title: "定金已付", placeholder: "例如：1000", text: $draft.depositPaid, keyboardType: .numberPad)
                    }
                }
            }

            PageSection {
                AppTextEditorField(
                    title: "档期备注信息",
                    placeholder: "例如：新人想要纪实婚礼",
                    text: $draft.note,
                    minHeight: 84,
                    verticalPadding: 8
                )
            }
        }
    }

    private var statusRows: [[ScheduleStatus]] {
        [[.booked, .reserved], [.closed]]
    }

    private var bottomButtonTitle: String? {
        switch currentStep {
        case .date:
            return "下一步"
        case .details:
            return "保存档期"
        default:
            return nil
        }
    }

    private var dateHeroCard: some View {
        PageSection {
            HStack(alignment: .center, spacing: 14) {
                Image(systemName: "calendar")
                    .font(.system(size: 28, weight: .semibold))
                    .foregroundStyle(AppColors.actionRed)
                    .frame(width: 56, height: 56)
                    .background(AppColors.actionRed.opacity(0.1))
                    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))

                VStack(alignment: .leading, spacing: 6) {
                    Text("日期设置")
                        .font(AppFonts.body(13, weight: .semibold))
                        .foregroundStyle(AppColors.actionRed)
                    Text(formattedLongDate(draft.date))
                        .font(AppFonts.display(26, weight: .bold))
                        .foregroundStyle(AppColors.primaryText)
                        .fixedSize(horizontal: false, vertical: true)
                        .contentTransition(.numericText())
                }
            }
            .animation(reduceMotion ? .easeOut(duration: 0.18) : AnimationTokens.contentTakeover, value: draft.date)
        }
    }

    private var detailHeroCard: some View {
        PageSection {
            VStack(alignment: .leading, spacing: 10) {
                HStack(alignment: .center) {
                    Text("档期摘要")
                        .font(AppFonts.body(12, weight: .semibold))
                        .foregroundStyle(AppColors.actionRed)

                    Text(formattedDateYearLine(draft.date))
                        .font(AppFonts.display(22, weight: .bold))
                        .foregroundStyle(AppColors.primaryText.opacity(0.36))
                        .fixedSize(horizontal: false, vertical: true)
                        .contentTransition(.numericText())

                    Spacer(minLength: 10)

                    if let status = draft.status {
                        ChipView(title: status.rawValue, tint: status.color)
                            .transition(.scale.combined(with: .opacity))
                    }
                }

                VStack(alignment: .leading, spacing: 10) {
                    HStack(alignment: .center, spacing: 12) {
                        VStack {
                            Spacer(minLength: 0)
                            Image(systemName: "calendar.badge.clock")
                                .font(.system(size: 28, weight: .semibold))
                                .foregroundStyle(AppColors.actionRed)
                                .frame(width: 64, height: 64)
                                .background(AppColors.actionRed.opacity(0.1))
                                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                            Spacer(minLength: 0)
                        }
                        .frame(width: 64, alignment: .center)

                        VStack(alignment: .leading, spacing: 3) {
                            Text(formattedDateMonthDayLine(draft.date))
                                .font(AppFonts.display(32, weight: .bold))
                                .foregroundStyle(AppColors.primaryText)
                                .lineLimit(1)
                                .minimumScaleFactor(0.88)
                                .fixedSize(horizontal: false, vertical: true)
                                .contentTransition(.numericText())

                            Text(draft.sessionType?.rawValue ?? "请选择拍摄类型")
                                .font(AppFonts.body(16, weight: .bold))
                                .foregroundStyle(AppColors.primaryText)
                                .contentTransition(.opacity)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
            }
            .animation(reduceMotion ? .easeOut(duration: 0.18) : AnimationTokens.contentTakeover, value: draft.date)
            .animation(reduceMotion ? .easeOut(duration: 0.18) : AnimationTokens.contentTakeover, value: draft.sessionType)
            .animation(reduceMotion ? .easeOut(duration: 0.18) : AnimationTokens.contentTakeover, value: draft.status)
        }
    }

    private var partySidePicker: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("接单归属方")
                .font(AppFonts.body(13, weight: .semibold))
                .foregroundStyle(AppColors.primaryText)

            Picker("接单归属方", selection: $draft.partySide) {
                ForEach(SchedulePartySide.allCases) { side in
                    Text(side.rawValue).tag(side)
                }
            }
            .pickerStyle(.segmented)
        }
    }

    private func dateWheelColumn(title: String, selection: Binding<Int>, values: [Int], suffix: String) -> some View {
        VStack(spacing: 8) {
            Text(title)
                .font(AppFonts.body(12, weight: .semibold))
                .foregroundStyle(AppColors.primaryText)
            Picker(title, selection: selection) {
                ForEach(values, id: \.self) { value in
                    Text("\(value)\(suffix)").tag(value)
                }
            }
            .pickerStyle(.wheel)
            .labelsHidden()
            .frame(maxWidth: .infinity)
            .clipped()
        }
        .frame(maxWidth: .infinity)
    }

    private func bottomBar(title: String) -> some View {
        VStack(spacing: 10) {
            Divider().background(AppColors.border)
            Button(title) {
                handlePrimaryAction()
            }
            .buttonStyle(PopupPrimaryButtonStyle())
            .padding(.horizontal, AppSpacing.page)
            .padding(.bottom, 10)
        }
        .background(AppColors.background)
    }

    private func handleLeadingAction() {
        if currentStep == .status {
            closeFlow()
            return
        }

        HapticsManager.softImpact()
        withAnimation(reduceMotion ? .easeOut(duration: 0.18) : AnimationTokens.contentTakeover) {
            currentStep = currentStep.previous
        }
    }

    private func handlePrimaryAction() {
        switch currentStep {
        case .date:
            HapticsManager.selection()
            advance(to: .session)
        case .details:
            saveSchedule()
        default:
            break
        }
    }

    private func saveSchedule() {
        guard draft.status != nil, draft.sessionType != nil else { return }

        successMessage = draft.status?.successMessage ?? "档期已保存"
        HapticsManager.celebration()
        viewModel.addSchedule(draft: draft)

        withAnimation(reduceMotion ? .easeInOut(duration: 0.18) : AnimationTokens.celebrationBurst) {
            showSuccess = true
        }

        Task {
            try? await Task.sleep(for: .seconds(5))
            await MainActor.run {
                withAnimation(reduceMotion ? .easeOut(duration: 0.18) : AnimationTokens.modalDismiss) {
                    showSuccess = false
                }
                closeFlow()
            }
        }
    }

    private func closeFlow() {
        if let onClose {
            onClose()
        } else {
            dismiss()
        }
    }

    private func syncDateComponents(from date: Date) {
        let calendar = Calendar.current
        selectedYear = calendar.component(.year, from: date)
        selectedMonth = calendar.component(.month, from: date)
        selectedDay = calendar.component(.day, from: date)
    }

    private func clampDayAndUpdateDate() {
        selectedDay = min(selectedDay, dayOptions.last ?? selectedDay)
        updateDraftDate()
    }

    private func updateDraftDate() {
        let calendar = Calendar.current
        draft.date = calendar.date(from: DateComponents(year: selectedYear, month: selectedMonth, day: selectedDay)) ?? draft.date
    }

    private var stepTransition: AnyTransition {
        if reduceMotion {
            return .opacity
        }

        return .asymmetric(
            insertion: .offset(y: 26).combined(with: .opacity).combined(with: .scale(scale: 0.985)),
            removal: .scale(scale: 0.97).combined(with: .opacity)
        )
    }

    private func advance(to step: AddScheduleStep) {
        withAnimation(reduceMotion ? .easeOut(duration: 0.18) : AnimationTokens.contentTakeover) {
            currentStep = step
        }
    }

    private var yearOptions: [Int] {
        let currentYear = Calendar.current.component(.year, from: .now)
        return Array((currentYear - 1)...(currentYear + 6))
    }

    private var monthOptions: [Int] {
        Array(1...12)
    }

    private var dayOptions: [Int] {
        let calendar = Calendar.current
        let components = DateComponents(year: selectedYear, month: selectedMonth, day: 1)
        let monthDate = calendar.date(from: components) ?? draft.date
        let range = calendar.range(of: .day, in: .month, for: monthDate) ?? 1..<32
        return Array(range)
    }

    private func formattedLongDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "yyyy 年 M 月 d 日"
        return formatter.string(from: date)
    }

    private func formattedDateYearLine(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "yyyy 年"
        return formatter.string(from: date)
    }

    private func formattedDateMonthDayLine(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "M 月 d 日"
        return formatter.string(from: date)
    }
}

private enum AddScheduleStep: Int, CaseIterable {
    case status = 1
    case date = 2
    case session = 3
    case details = 4

    var title: String {
        switch self {
        case .status:
            return "选择档期状态"
        case .date:
            return "选择年份、月份、日期"
        case .session:
            return "选择拍摄类型"
        case .details:
            return "填写档期详细信息"
        }
    }

    var subtitle: String {
        switch self {
        case .status:
            return "先确定这是已定、预留还是封闭档期。"
        case .date:
            return "像闹钟一样把年、月、日选清，但页面本身是独立卡片。"
        case .session:
            return "把婚礼、领证、写真、扫街、商业、活动或不接单类型选定。"
        case .details:
            return "最后补齐城市、归属方、联系人、价格和备注。"
        }
    }

    var previous: AddScheduleStep {
        switch self {
        case .status:
            return .status
        case .date:
            return .status
        case .session:
            return .date
        case .details:
            return .session
        }
    }
}

private struct FlowStepHeader: View {
    let step: AddScheduleStep

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("步骤 \(step.rawValue) / 4")
                .font(AppFonts.body(13, weight: .semibold))
                .foregroundStyle(AppColors.actionRed)
            Text(step.title)
                .font(AppFonts.display(30, weight: .bold))
                .foregroundStyle(AppColors.primaryText)
                .fixedSize(horizontal: false, vertical: true)

            HStack(spacing: 8) {
                ForEach(AddScheduleStep.allCases, id: \.rawValue) { item in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 999, style: .continuous)
                            .fill(AppColors.border)
                            .frame(height: 6)

                        RoundedRectangle(cornerRadius: 999, style: .continuous)
                            .fill(item.rawValue <= step.rawValue ? AppColors.actionRed : AppColors.border)
                            .frame(height: 6)
                            .scaleEffect(x: item.rawValue <= step.rawValue ? 1.0 : 0.0, y: 1.0, anchor: .leading)
                    }
                    .animation(AnimationTokens.progressFill, value: step)
                }
            }
        }
    }
}

private struct StatusSelectionCard: View {
    let status: ScheduleStatus
    let isSelected: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Image(systemName: status.symbol)
                .font(.system(size: 22, weight: .semibold))
                .foregroundStyle(status.color)
                .frame(width: 52, height: 52)
                .background(status.color.opacity(0.12))
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))

            Text(status.rawValue)
                .font(AppFonts.body(18, weight: .bold))
                .foregroundStyle(AppColors.primaryText)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, minHeight: 148, alignment: .topLeading)
        .padding(16)
        .selectableFlatCard(tint: status.color, isSelected: isSelected)
        .shadow(color: Color.black.opacity(isSelected ? 0.08 : 0.045), radius: isSelected ? 18 : 12, x: 0, y: isSelected ? 10 : 6)
        .shadow(color: Color.white.opacity(0.75), radius: 1, x: 0, y: -1)
    }
}

private struct SessionSelectionCard: View {
    let session: ScheduleSessionType
    let isSelected: Bool

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: session.symbol)
                .font(.system(size: 22, weight: .semibold))
                .foregroundStyle(session.accent)
                .frame(width: 54, height: 54)
                .background(session.accent.opacity(0.12))
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))

            VStack(alignment: .leading, spacing: 6) {
                Text(session.rawValue)
                    .font(AppFonts.body(17, weight: .bold))
                    .foregroundStyle(AppColors.primaryText)
            }
            Spacer()
            Image(systemName: isSelected ? "checkmark.circle.fill" : "chevron.right")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(isSelected ? session.accent : AppColors.secondaryText)
        }
        .padding(16)
        .selectableFlatCard(tint: session.accent, isSelected: isSelected)
    }
}

private struct FlowInputField: View {
    let title: String
    let placeholder: String
    @Binding var text: String
    var keyboardType: UIKeyboardType = .default
    @FocusState private var focused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(AppFonts.body(13, weight: .semibold))
                .foregroundStyle(AppColors.primaryText)
            TextField(placeholder, text: $text)
                .font(AppFonts.body(15))
                .keyboardType(keyboardType)
                .focused($focused)
                .padding(.horizontal, 12)
                .padding(.vertical, 12)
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

#Preview {
    NavigationStack {
        AddScheduleFlowView()
            .environmentObject(AppViewModel())
    }
}
