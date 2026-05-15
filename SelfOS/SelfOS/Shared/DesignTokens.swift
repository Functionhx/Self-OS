import SwiftUI

enum DT {
    enum Spacing {
        static let xs: CGFloat = 4
        static let sm: CGFloat = 8
        static let md: CGFloat = 12
        static let lg: CGFloat = 16
        static let xl: CGFloat = 24
        static let xxl: CGFloat = 32
    }

    enum Radius {
        static let sm: CGFloat = 8
        static let md: CGFloat = 12
        static let lg: CGFloat = 18
        static let pill: CGFloat = 999
    }

    enum Typography {
        static let display = Font.system(.largeTitle, design: .rounded).weight(.bold)
        static let title = Font.system(.title2, design: .rounded).weight(.semibold)
        static let headline = Font.system(.headline, design: .rounded)
        static let body = Font.system(.body)
        static let caption = Font.system(.caption).weight(.medium)
    }
}

// MARK: - Module theme

enum ModuleTheme: CaseIterable {
    case focus
    case glowUp
    case sparks

    /// 主色（accent / 复选框 / 按钮）
    var primary: Color {
        switch self {
        case .focus: return Color(hex: 0xFF6F61)   // 珊瑚红
        case .glowUp: return Color(hex: 0xC56DD3)  // 薰衣草紫
        case .sparks: return Color(hex: 0x4FACFE)  // 电光蓝
        }
    }

    /// 辅色（用于渐变末端）
    var secondary: Color {
        switch self {
        case .focus: return Color(hex: 0xFFB199)   // 暖橙
        case .glowUp: return Color(hex: 0xFF9CCB)  // 樱花粉
        case .sparks: return Color(hex: 0x43E7B7)  // 青绿
        }
    }

    var gradient: LinearGradient {
        LinearGradient(
            colors: [primary, secondary],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    /// 浅色填充（用于卡片高亮 / 选中胶囊背景）
    var softFill: LinearGradient {
        LinearGradient(
            colors: [primary.opacity(0.18), secondary.opacity(0.18)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
}

/// App 顶部 Logo / 全局装饰用的全模块渐变
extension LinearGradient {
    static var appBrand: LinearGradient {
        LinearGradient(
            colors: [
                Color(hex: 0xFF6F61),
                Color(hex: 0xC56DD3),
                Color(hex: 0x4FACFE)
            ],
            startPoint: .leading,
            endPoint: .trailing
        )
    }
}

// MARK: - Floating shadow (AppFlowy 风格的多层细微阴影)

extension View {
    /// 三层细微阴影叠加，制造"漂浮"感（静态，不随 hover 变化）
    func floatingShadow() -> some View {
        self
            .shadow(color: Color.black.opacity(0.04), radius: 2, x: 0, y: 1)
            .shadow(color: Color.black.opacity(0.04), radius: 6, x: 0, y: 2)
            .shadow(color: Color.black.opacity(0.04), radius: 14, x: 0, y: 6)
    }
}

// MARK: - Color hex helper

extension Color {
    init(hex: UInt32, alpha: Double = 1.0) {
        let r = Double((hex >> 16) & 0xFF) / 255.0
        let g = Double((hex >> 8) & 0xFF) / 255.0
        let b = Double(hex & 0xFF) / 255.0
        self.init(.sRGB, red: r, green: g, blue: b, opacity: alpha)
    }
}
