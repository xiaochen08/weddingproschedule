import SwiftUI

enum AnimationEffectStyle: String, CaseIterable, Identifiable {
    case subtle = "平淡"
    case bounce = "回弹"

    static let storageKey = "settings.animation-effect-style"

    var id: String { rawValue }
}

enum AnimationTokens {
    static var currentStyle: AnimationEffectStyle {
        let rawValue = UserDefaults.standard.string(forKey: AnimationEffectStyle.storageKey)
        return rawValue.flatMap(AnimationEffectStyle.init(rawValue:)) ?? .bounce
    }

    // 视图模式切换、分段控件切换。
    static var tabSwitch: Animation {
        switch currentStyle {
        case .subtle:
            return .spring(response: 0.24, dampingFraction: 0.96)
        case .bounce:
            return .spring(response: 0.42, dampingFraction: 0.56)
        }
    }

    // 悬浮窗和弹层卡片的入场动画。
    static var modalEntrance: Animation {
        switch currentStyle {
        case .subtle:
            return .smooth(duration: 0.14)
        case .bounce:
            return .bouncy(duration: 0.29, extraBounce: 0.22)
        }
    }

    // 关闭和淡出动画，节奏应比入场更快。
    static var modalDismiss: Animation {
        .smooth(duration: currentStyle == .subtle ? 0.16 : 0.18)
    }

    // 卡片、按钮、入口块的按压反馈。
    static var cardPress: Animation {
        switch currentStyle {
        case .subtle:
            return .smooth(duration: 0.1)
        case .bounce:
            return .bouncy(duration: 0.26, extraBounce: 0.26)
        }
    }

    // 选中某个卡片或选项后的确认回弹。
    static var selectionPulse: Animation {
        switch currentStyle {
        case .subtle:
            return .smooth(duration: 0.12)
        case .bounce:
            return .bouncy(duration: 0.24, extraBounce: 0.24)
        }
    }

    // 主 CTA 按钮释放时的反馈，应比普通按压更有力。
    static var ctaRelease: Animation {
        switch currentStyle {
        case .subtle:
            return .smooth(duration: 0.12)
        case .bounce:
            return .bouncy(duration: 0.22, extraBounce: 0.2)
        }
    }

    // 流程步骤切换、抽屉内容接管时的过渡动画。
    static var contentTakeover: Animation {
        switch currentStyle {
        case .subtle:
            return .smooth(duration: 0.14)
        case .bounce:
            return .bouncy(duration: 0.26, extraBounce: 0.22)
        }
    }

    // 进度条动画需要保持克制，即使在回弹模式下也不要过强。
    static var progressFill: Animation {
        .smooth(duration: currentStyle == .subtle ? 0.1 : 0.12)
    }

    // 成功反馈和庆祝动效，是整套动画里表现力最强的一档。
    static var celebrationBurst: Animation {
        switch currentStyle {
        case .subtle:
            return .smooth(duration: 0.14)
        case .bounce:
            return .bouncy(duration: 0.32, extraBounce: 0.24)
        }
    }

    static var successBurst: Animation { celebrationBurst }
    static var sheetTransition: Animation { modalDismiss }
    static var cardEntrance: Animation { contentTakeover }

    // 首页摘要抽屉的展开动画，需要有回弹，但比弹窗更收敛。
    static var drawerAnimation: Animation {
        switch currentStyle {
        case .subtle:
            return .spring(response: 0.2, dampingFraction: 0.98)
        case .bounce:
            return .spring(response: 0.44, dampingFraction: 0.64)
        }
    }
}
