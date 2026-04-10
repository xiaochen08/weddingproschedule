import SwiftUI

struct TrendDashboardView: View {
    @EnvironmentObject private var viewModel: AppViewModel

    var body: some View {
        PageContainer {
            SectionHeader(title: "机会热度", subtitle: "所有信息都围绕一个问题组织: 这段时间还值不值得继续占档、适不适合接单")
            filters
            metricBoard
            cityBoard
            leadBoard
            utilityEntry
        }
        .navigationTitle("热度")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var filters: some View {
        PageSection {
            Text("筛选语义")
                .font(AppFonts.body(16, weight: .semibold))
                .foregroundStyle(AppColors.primaryText)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    FilterChip(title: "上海 / 江浙沪", isSelected: true)
                    FilterChip(title: "主持 / 摄影", isSelected: false)
                    FilterChip(title: "未来 14 天", isSelected: false)
                }
            }
        }
    }

    private var metricBoard: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "机会指标", subtitle: "先看是否继续开放接单，再判断去哪座城市更值得投入")
            HStack(spacing: 12) {
                ForEach(viewModel.recommendedOpportunities) { item in
                    OpportunityCard(item: item)
                }
            }
            HStack(spacing: 12) {
                ForEach(viewModel.heatMetrics) { metric in
                    MetricCardView(metric: metric)
                }
            }
        }
    }

    private var cityBoard: some View {
        PageSection {
            Text("城市热榜")
                .font(AppFonts.body(16, weight: .bold))
                .foregroundStyle(AppColors.primaryText)
            ForEach(Array(viewModel.cityHeat.enumerated()), id: \.element.id) { index, item in
                HStack(spacing: 12) {
                    Text("\(index + 1)")
                        .font(AppFonts.body(14, weight: .bold))
                        .foregroundStyle(index == 0 ? AppColors.actionRed : AppColors.primaryText)
                        .frame(width: 28)
                    VStack(alignment: .leading, spacing: 4) {
                        Text(item.city)
                            .font(AppFonts.body(15, weight: .semibold))
                            .foregroundStyle(AppColors.primaryText)
                        Text(item.demandLabel)
                            .font(AppFonts.body(12))
                            .foregroundStyle(AppColors.secondaryText)
                    }
                    Spacer()
                    VStack(alignment: .trailing, spacing: 4) {
                        Text("\(item.score)")
                            .font(AppFonts.body(15, weight: .bold))
                            .foregroundStyle(AppColors.actionRed)
                        Text("热度分")
                            .font(AppFonts.body(11))
                            .foregroundStyle(AppColors.secondaryText)
                    }
                }
                .padding(.vertical, 2)
            }
        }
    }

    private var leadBoard: some View {
        PageSection {
            Text("近期单源")
                .font(AppFonts.body(16, weight: .bold))
                .foregroundStyle(AppColors.primaryText)
            ForEach(viewModel.leads) { lead in
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Text(lead.title)
                            .font(AppFonts.body(15, weight: .semibold))
                            .foregroundStyle(AppColors.primaryText)
                        Spacer()
                        ChipView(title: lead.type, tint: lead.type == "查档" ? AppColors.functionYellow : AppColors.rewardGreen)
                    }
                    HStack {
                        Text(lead.city)
                        Text(lead.weddingDate)
                        Text(lead.budget)
                    }
                    .font(AppFonts.body(12))
                    .foregroundStyle(AppColors.secondaryText)
                }
                .padding(14)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(AppColors.mutedFill)
                .clipShape(RoundedRectangle(cornerRadius: AppSpacing.smallRadius, style: .continuous))
            }
        }
    }

    private var utilityEntry: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "工具入口", subtitle: "热度结论最终还是要落到查档和发单动作上")
            NavigationLink {
                OrderLookupHubView()
            } label: {
                utilityRow(title: "查档 / 发单", subtitle: "进入专门壳子页面，继续判断是否值得占档或发需求", symbol: "magnifyingglass")
            }
            PlaceholderRowLink(
                title: "推送提醒",
                subtitle: "后续接系统通知和消息中心",
                symbol: "bell.badge",
                config: PlaceholderConfig(
                    title: "推送提醒",
                    message: "通知入口已保留，本轮不接真实推送和系统权限。",
                    symbol: "bell.badge"
                )
            )
        }
    }

    private func utilityRow(title: String, subtitle: String, symbol: String) -> some View {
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
}

struct OrderLookupHubView: View {
    var body: some View {
        PageContainer {
            SectionHeader(title: "查档 / 发单", subtitle: "本轮只搭业务壳子，保留后续接撮合和 IM 的位置")
            VStack(spacing: 12) {
                NavigationLink {
                    PlaceholderPage(
                        config: PlaceholderConfig(
                            title: "查档流程",
                            message: "入口已保留，后续可接多角色档期比对、实时状态和报价过滤。",
                            symbol: "calendar.badge.clock"
                        )
                    )
                } label: {
                    actionCard(title: "查档", subtitle: "按日期、城市、身份搜索档期", accent: AppColors.functionYellow, symbol: "calendar.badge.clock")
                }
                NavigationLink {
                    PlaceholderPage(
                        config: PlaceholderConfig(
                            title: "发单流程",
                            message: "入口已保留，后续可接发单池、抢单和成交流程。",
                            symbol: "paperplane"
                        )
                    )
                } label: {
                    actionCard(title: "发单", subtitle: "发布婚礼需求并等待团队响应", accent: AppColors.rewardGreen, symbol: "paperplane")
                }
            }
        }
        .navigationTitle("查档 / 发单")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func actionCard(title: String, subtitle: String, accent: Color, symbol: String) -> some View {
        HStack(spacing: 14) {
            Image(systemName: symbol)
                .font(.system(size: 20, weight: .semibold))
                .foregroundStyle(accent)
                .frame(width: 48, height: 48)
                .background(accent.opacity(0.1))
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(AppFonts.body(16, weight: .bold))
                    .foregroundStyle(AppColors.primaryText)
                Text(subtitle)
                    .font(AppFonts.body(13))
                    .foregroundStyle(AppColors.secondaryText)
            }
            Spacer()
            Image(systemName: "chevron.right")
                .foregroundStyle(AppColors.secondaryText)
        }
        .padding(16)
        .surfaceCard()
    }
}
