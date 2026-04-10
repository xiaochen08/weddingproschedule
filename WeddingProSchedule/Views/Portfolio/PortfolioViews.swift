import SwiftUI

struct PortfolioHomeView: View {
    @EnvironmentObject private var viewModel: AppViewModel

    var body: some View {
        PageContainer {
            SectionHeader(title: "成交素材库", subtitle: "作品不再单独抢主叙事，而是作为辅助成交和辅助接单的说明材料")

            LazyVStack(spacing: 12) {
                ForEach(viewModel.portfolioItems) { item in
                    NavigationLink {
                        PortfolioDetailView(item: item)
                    } label: {
                        PortfolioCard(item: item)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .navigationTitle("作品")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                NavigationLink {
                    PublishWorkShellView()
                } label: {
                    Image(systemName: "square.and.pencil")
                        .foregroundStyle(AppColors.actionRed)
                }
            }
        }
    }
}

private struct PortfolioCard: View {
    let item: PortfolioItem

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            ZStack(alignment: .bottomLeading) {
                RoundedRectangle(cornerRadius: AppSpacing.radius, style: .continuous)
                    .fill(AppColors.mutedFill)
                    .frame(height: 156)
                    .overlay(
                        Image(systemName: "rectangle.stack.person.crop")
                            .font(.system(size: 38, weight: .medium))
                            .foregroundStyle(AppColors.primaryText.opacity(0.22))
                    )
                VStack(alignment: .leading, spacing: 4) {
                    Text(item.category)
                        .font(AppFonts.body(12, weight: .semibold))
                        .foregroundStyle(AppColors.secondaryText)
                    Text(item.title)
                        .font(AppFonts.display(20, weight: .bold))
                        .foregroundStyle(AppColors.primaryText)
                }
                .padding(16)
            }

            VStack(alignment: .leading, spacing: 8) {
                Text(item.summary)
                    .font(AppFonts.body(14))
                    .foregroundStyle(AppColors.secondaryText)
                HStack {
                    Text("适用城市")
                    Text(item.city)
                    Text("辅助成交")
                }
                .font(AppFonts.body(12))
                .foregroundStyle(AppColors.secondaryText)
                HStack {
                    ForEach(item.tags, id: \.self) { tag in
                        ChipView(title: tag, tint: AppColors.actionRed)
                    }
                }
            }
        }
        .padding(16)
        .surfaceCard()
    }
}

struct PortfolioDetailView: View {
    let item: PortfolioItem

    var body: some View {
        PageContainer {
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .fill(AppColors.mutedFill)
                .frame(height: 260)
                .overlay(
                    VStack(spacing: 10) {
                        Image(systemName: "play.rectangle")
                            .font(.system(size: 42))
                            .foregroundStyle(AppColors.primaryText.opacity(0.3))
                        Text("作品详情壳子")
                            .font(AppFonts.body(14, weight: .semibold))
                            .foregroundStyle(AppColors.secondaryText)
                    }
                )
                .overlay(alignment: .topLeading) {
                    ChipView(title: item.category, tint: AppColors.functionYellow)
                        .padding(16)
                }

            VStack(alignment: .leading, spacing: 14) {
                Text(item.title)
                    .font(AppFonts.display(28, weight: .bold))
                    .foregroundStyle(AppColors.primaryText)
                Text(item.summary)
                    .font(AppFonts.body(15))
                    .foregroundStyle(AppColors.secondaryText)
                VStack(alignment: .leading, spacing: 8) {
                    infoRow(label: "适用场景", value: "适合相近城市与相近风格客户快速理解你的执行能力")
                    infoRow(label: "匹配档期", value: "适合用在查档后补充案例说明，提高接单判断效率")
                    infoRow(label: "适用城市", value: item.city)
                }
            }

            VStack(spacing: 12) {
                PlaceholderRowLink(
                    title: "分享作品",
                    subtitle: "后续接海报、链接和社媒分享",
                    symbol: "square.and.arrow.up",
                    config: PlaceholderConfig(
                        title: "分享作品",
                        message: "分享入口已保留，本轮不接真实分享能力。",
                        symbol: "square.and.arrow.up"
                    )
                )
                PlaceholderRowLink(
                    title: "数据分析",
                    subtitle: "后续接浏览量、收藏、转化统计",
                    symbol: "chart.bar",
                    config: PlaceholderConfig(
                        title: "作品分析",
                        message: "分析入口已保留，后续可接真实统计面板。",
                        symbol: "chart.bar"
                    )
                )
            }
        }
        .navigationTitle("作品详情")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func infoRow(label: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label)
                .font(AppFonts.body(12, weight: .semibold))
                .foregroundStyle(AppColors.secondaryText)
            Text(value)
                .font(AppFonts.body(14))
                .foregroundStyle(AppColors.primaryText)
        }
    }
}

struct PublishWorkShellView: View {
    @State private var title = ""
    @State private var category = "主持作品"
    @State private var summary = ""

    var body: some View {
        PageContainer {
            SectionHeader(title: "发布作品", subtitle: "这里是补充成交素材的入口，不改变产品以记档期为主的核心路径")
            VStack(spacing: 14) {
                AppInputField(title: "作品标题", placeholder: "输入作品标题", text: $title)
                AppInputField(title: "作品分类", placeholder: "例如：主持作品", text: $category)
                AppInputField(title: "内容摘要", placeholder: "描述适用场景、风格与可辅助成交的点", text: $summary)
            }
            .padding(18)
            .surfaceCard()

            VStack(spacing: 12) {
                PlaceholderRowLink(
                    title: "上传封面",
                    subtitle: "后续接真实相册与视频上传",
                    symbol: "photo.badge.plus",
                    config: PlaceholderConfig(
                        title: "上传封面",
                        message: "上传入口已保留，本轮不接真实相册、视频和云存储。",
                        symbol: "photo.badge.plus"
                    )
                )
                PlaceholderRowLink(
                    title: "提交审核",
                    subtitle: "后续接内容审核和作品上架",
                    symbol: "checkmark.seal",
                    config: PlaceholderConfig(
                        title: "作品审核",
                        message: "审核入口已保留，后续可接审核状态和驳回反馈。",
                        symbol: "checkmark.seal"
                    )
                )
            }

            Button("保存作品草稿 UI") {
                HapticsManager.lightImpact()
            }
            .buttonStyle(PrimaryButtonStyle())
        }
        .navigationTitle("发布作品")
        .navigationBarTitleDisplayMode(.inline)
    }
}
