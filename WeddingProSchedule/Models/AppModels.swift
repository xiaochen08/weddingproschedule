import Foundation
import SwiftUI

enum ScheduleStatus: String, CaseIterable, Identifiable, Hashable {
    case booked = "已定档期"
    case reserved = "档期预留"
    case closed = "档期封闭"

    var id: String { rawValue }

    var shortLabel: String {
        switch self {
        case .booked:
            return "已定"
        case .reserved:
            return "预留"
        case .closed:
            return "封闭"
        }
    }

    var color: Color {
        switch self {
        case .booked:
            return AppColors.actionRed
        case .reserved:
            return AppColors.functionYellow
        case .closed:
            return AppColors.primaryText
        }
    }

    var symbol: String {
        switch self {
        case .booked:
            return "checkmark.seal.fill"
        case .reserved:
            return "bookmark.fill"
        case .closed:
            return "lock.fill"
        }
    }

    var subtitle: String {
        switch self {
        case .booked:
            return "适合已经成交并确认执行的档期"
        case .reserved:
            return "先把日期占住，后续再继续推进"
        case .closed:
            return "这一天先封住，不再对外接单"
        }
    }

    var successMessage: String {
        switch self {
        case .booked:
            return "档期已定🔥"
        case .reserved:
            return "档期已预留"
        case .closed:
            return "档期已封闭"
        }
    }
}

enum ScheduleSessionType: String, CaseIterable, Identifiable, Hashable {
    case engagement = "订婚拍摄"
    case registrationMorning = "领证上午"
    case registrationNoon = "领证中午"
    case registrationAfternoon = "领证下午"
    case portraitMorning = "写真上午"
    case portraitNoon = "写真中午"
    case portraitAfternoon = "写真下午"
    case streetMorning = "扫街早上"
    case streetNoon = "扫街中午"
    case streetAfternoon = "扫街下午"
    case streetEvening = "扫街晚上"
    case commercialMorning = "商业早上"
    case commercialNoon = "商业中午"
    case commercialEvening = "商业晚上"
    case weddingLunch = "婚礼午宴"
    case weddingDinner = "婚礼晚宴"
    case eventHalfDay = "活动半天"
    case eventFullDay = "活动全天"
    case unavailable = "不接单"

    var id: String { rawValue }

    var symbol: String {
        switch self {
        case .engagement:
            return "sparkles"
        case .registrationMorning, .registrationNoon, .registrationAfternoon:
            return "doc.text.fill"
        case .portraitMorning, .portraitNoon, .portraitAfternoon:
            return "camera.aperture"
        case .streetMorning, .streetNoon, .streetAfternoon, .streetEvening:
            return "figure.walk"
        case .commercialMorning, .commercialNoon, .commercialEvening:
            return "briefcase.fill"
        case .weddingLunch:
            return "sun.max.fill"
        case .weddingDinner:
            return "moon.stars.fill"
        case .eventHalfDay:
            return "clock.fill"
        case .eventFullDay:
            return "sparkles.rectangle.stack.fill"
        case .unavailable:
            return "nosign"
        }
    }

    var accent: Color {
        switch self {
        case .engagement, .registrationMorning, .registrationNoon, .registrationAfternoon, .weddingLunch, .weddingDinner:
            return AppColors.actionRed
        case .portraitMorning, .portraitNoon, .portraitAfternoon:
            return AppColors.rewardGreen
        case .streetMorning, .streetNoon, .streetAfternoon, .streetEvening, .commercialMorning, .commercialNoon, .commercialEvening, .eventHalfDay, .eventFullDay:
            return AppColors.functionYellow
        case .unavailable:
            return AppColors.primaryText
        }
    }

    var subtitle: String {
        switch self {
        case .engagement:
            return "适合订婚宴、订婚跟拍和仪式前置记录"
        case .registrationMorning:
            return "领证类拍摄，时间段安排在上午"
        case .registrationNoon:
            return "领证类拍摄，时间段安排在中午"
        case .registrationAfternoon:
            return "领证类拍摄，时间段安排在下午"
        case .portraitMorning:
            return "写真拍摄，适合上午轻人流时段"
        case .portraitNoon:
            return "写真拍摄，适合中午或午后起拍"
        case .portraitAfternoon:
            return "写真拍摄，适合下午黄金自然光"
        case .streetMorning:
            return "扫街拍摄，适合清晨或早高峰前后"
        case .streetNoon:
            return "扫街拍摄，适合中午街景和城市人流"
        case .streetAfternoon:
            return "扫街拍摄，适合下午街区和傍晚前热度"
        case .streetEvening:
            return "扫街拍摄，适合夜景、霓虹和路灯氛围"
        case .commercialMorning:
            return "商业拍摄，适合上午产品或品牌通告"
        case .commercialNoon:
            return "商业拍摄，适合中午棚拍或短时执行"
        case .commercialEvening:
            return "商业拍摄，适合晚间品牌活动或夜景物料"
        case .weddingLunch:
            return "适合午宴或白天婚礼执行"
        case .weddingDinner:
            return "适合晚宴或夜场婚礼执行"
        case .eventHalfDay:
            return "适合品牌活动或半天通告"
        case .eventFullDay:
            return "适合整天活动或连轴执行"
        case .unavailable:
            return "当天不安排接单与执行"
        }
    }

    var denseTimeHint: String {
        switch self {
        case .engagement:
            return "（订婚）"
        case .registrationMorning, .portraitMorning:
            return "（上午）"
        case .registrationNoon, .portraitNoon, .streetNoon, .commercialNoon:
            return "（中午）"
        case .registrationAfternoon, .portraitAfternoon, .streetAfternoon:
            return "（下午）"
        case .streetMorning, .commercialMorning:
            return "（早上）"
        case .streetEvening, .commercialEvening, .weddingDinner:
            return "（晚上）"
        case .weddingLunch:
            return "（午宴）"
        case .eventHalfDay:
            return "（半天）"
        case .eventFullDay, .unavailable:
            return "（全天）"
        }
    }

    var shootCategoryLabel: String {
        switch self {
        case .engagement:
            return "订婚"
        case .registrationMorning, .registrationNoon, .registrationAfternoon:
            return "领证"
        case .portraitMorning, .portraitNoon, .portraitAfternoon:
            return "写真"
        case .streetMorning, .streetNoon, .streetAfternoon, .streetEvening:
            return "扫街"
        case .commercialMorning, .commercialNoon, .commercialEvening:
            return "商业"
        case .weddingLunch, .weddingDinner:
            return "婚礼"
        case .eventHalfDay, .eventFullDay:
            return "活动"
        case .unavailable:
            return "档期"
        }
    }

    var todayPromptTimeLabel: String? {
        switch self {
        case .streetMorning, .commercialMorning:
            return "早上"
        case .registrationMorning, .portraitMorning:
            return "上午"
        case .registrationNoon, .portraitNoon, .streetNoon, .commercialNoon:
            return "中午"
        case .registrationAfternoon, .portraitAfternoon, .streetAfternoon:
            return "下午"
        case .weddingLunch:
            return "午宴"
        case .streetEvening, .commercialEvening, .weddingDinner:
            return "晚上"
        case .eventHalfDay:
            return "半天"
        case .eventFullDay:
            return "全天"
        case .engagement, .unavailable:
            return nil
        }
    }

    var todaySortPriority: Int {
        switch self {
        case .streetMorning, .commercialMorning:
            return 0
        case .registrationMorning, .portraitMorning:
            return 1
        case .engagement:
            return 2
        case .registrationNoon, .portraitNoon, .streetNoon, .commercialNoon:
            return 3
        case .registrationAfternoon, .portraitAfternoon, .streetAfternoon:
            return 4
        case .weddingLunch:
            return 5
        case .streetEvening, .commercialEvening, .weddingDinner:
            return 6
        case .eventHalfDay:
            return 7
        case .eventFullDay:
            return 8
        case .unavailable:
            return 9
        }
    }
}

enum SchedulePartySide: String, CaseIterable, Identifiable, Hashable {
    case groom = "男方"
    case bride = "女方"

    var id: String { rawValue }
}

struct ScheduleEvent: Identifiable, Hashable {
    let id = UUID()
    var title: String
    var city: String
    var venue: String
    var date: Date
    var status: ScheduleStatus
    var sessionType: ScheduleSessionType
    var partySide: SchedulePartySide
    var contactName: String
    var phone: String
    var note: String
    var totalPrice: String
    var depositPaid: String

    var isShootEvent: Bool {
        status != .closed && sessionType != .unavailable
    }

    var dashboardStableKey: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd"
        let dateKey = formatter.string(from: date)
        let venueKey = venue.trimmingCharacters(in: .whitespacesAndNewlines)
        let contactKey = contactName.trimmingCharacters(in: .whitespacesAndNewlines)
        return [dateKey, sessionType.rawValue, venueKey, contactKey].joined(separator: "|")
    }
}

struct ScheduleDraft {
    var status: ScheduleStatus?
    var date: Date = Calendar.current.startOfDay(for: .now)
    var sessionType: ScheduleSessionType?
    var city: String = ""
    var venue: String = ""
    var partySide: SchedulePartySide = .groom
    var contactName: String = ""
    var phone: String = ""
    var totalPrice: String = ""
    var depositPaid: String = ""
    var note: String = ""
}

struct HeatMetric: Identifiable {
    let id = UUID()
    var title: String
    var value: String
    var accent: Color
    var delta: String
}

struct CityHeat: Identifiable {
    let id = UUID()
    var city: String
    var score: Int
    var demandLabel: String
}

struct LeadItem: Identifiable {
    let id = UUID()
    var title: String
    var budget: String
    var city: String
    var weddingDate: String
    var type: String
}

struct PortfolioItem: Identifiable, Hashable {
    let id = UUID()
    var title: String
    var category: String
    var city: String
    var summary: String
    var tags: [String]
}

struct PlaceholderConfig {
    var title: String
    var message: String
    var symbol: String
}

enum ScheduleViewMode: String, CaseIterable, Identifiable {
    case month = "月历"
    case list = "列表"
    case preview = "热度预览"

    var id: String { rawValue }
}

enum ScheduleListDisplayMode: String, CaseIterable, Identifiable {
    case card = "卡片"
    case dense = "列表"

    var id: String { rawValue }
}

enum AppTab: Hashable {
    case schedule
    case trend
    case publish
    case portfolio
    case profile
}

struct ScheduleStatusCount: Identifiable {
    var id: String { title }
    var title: String
    var count: Int
    var tint: Color
}

enum ScheduleDashboardMode {
    case today
    case future
    case empty
}

struct ScheduleDashboardSummary {
    var mode: ScheduleDashboardMode
    var nextShootHeadline: String
    var nextShootHighlight: String?
    var nextShootDetail: String
    var monthHeadline: String
    var monthDetail: String
    var streakHeadline: String
    var streakDetail: String
    var showsTodayPrompt: Bool
    var todayPromptQuestion: String
}

enum ScheduleQuickActionRoute: String, Identifiable, Hashable {
    case add
    case lookup
    case dispatch
    case share

    var id: String { rawValue }
}

struct ScheduleQuickAction: Identifiable {
    var id: ScheduleQuickActionRoute { route }
    var title: String
    var subtitle: String
    var symbol: String
    var tint: Color
    var route: ScheduleQuickActionRoute
}

struct OpportunityPreviewItem: Identifiable {
    let id = UUID()
    var title: String
    var subtitle: String
    var value: String
    var tint: Color
}

struct ProfileSnapshot {
    var title: String
    var subtitle: String
    var upcomingLabel: String
    var scheduleCount: String
    var bookedCount: String
    var assetCount: String
}
