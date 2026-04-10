import SwiftUI

struct PlaceholderPage: View {
    let config: PlaceholderConfig

    var body: some View {
        VStack(spacing: 18) {
            Spacer()
            Image(systemName: config.symbol)
                .font(.system(size: 44, weight: .semibold))
                .foregroundStyle(AppColors.actionRed)
                .frame(width: 88, height: 88)
                .background(AppColors.actionRed.opacity(0.08))
                .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
            Text(config.title)
                .font(AppFonts.display(26, weight: .bold))
                .foregroundStyle(AppColors.primaryText)
            Text(config.message)
                .font(AppFonts.body(15))
                .foregroundStyle(AppColors.secondaryText)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 28)
            VStack(alignment: .leading, spacing: 10) {
                Text("当前保留入口，不接真实后端。")
                Text("后续可在这里接登录、上传、分享、通知。")
            }
            .font(AppFonts.body(13))
            .foregroundStyle(AppColors.secondaryText)
            .padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)
            .surfaceCard()
            .padding(.horizontal, AppSpacing.page)
            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(AppColors.background)
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    NavigationStack {
        PlaceholderPage(
            config: PlaceholderConfig(
                title: "站位页",
                message: "该功能入口已保留，等待下一轮接真实能力。",
                symbol: "square.dashed"
            )
        )
    }
}
