import SwiftUI

struct AppRootView: View {
    var body: some View {
        RootTabView()
            .background(AppColors.background.ignoresSafeArea())
    }
}

#Preview {
    AppRootView()
        .environmentObject(AppViewModel())
}
