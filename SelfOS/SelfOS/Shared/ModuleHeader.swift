import SwiftUI

/// 各模块通用的标题区：顶部渐变色条 + 标题（渐变文字）+ 副标题 + 右侧附件
struct ModuleHeader<Trailing: View>: View {
    let theme: ModuleTheme
    let title: String
    let subtitle: String
    @ViewBuilder let trailing: () -> Trailing

    init(
        theme: ModuleTheme,
        title: String,
        subtitle: String,
        @ViewBuilder trailing: @escaping () -> Trailing = { EmptyView() }
    ) {
        self.theme = theme
        self.title = title
        self.subtitle = subtitle
        self.trailing = trailing
    }

    var body: some View {
        VStack(alignment: .leading, spacing: DT.Spacing.sm) {
            theme.gradient
                .frame(height: 4)
                .clipShape(Capsule())
                .frame(maxWidth: 56, alignment: .leading)
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(DT.Typography.title)
                        .foregroundStyle(theme.gradient)
                    Text(subtitle)
                        .font(DT.Typography.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                trailing()
            }
        }
    }
}
