import Foundation

enum MockData {
    static let scheduleEvents: [ScheduleEvent] = [
        ScheduleEvent(
            title: "婚礼午宴",
            city: "上海",
            venue: "静安宝格丽",
            date: date(dayOffset: 0),
            status: .booked,
            sessionType: .weddingLunch,
            partySide: .groom,
            contactName: "新郎",
            phone: "13813813138",
            note: "新人想要纪实婚礼，午宴流程 4 小时。",
            totalPrice: "7000",
            depositPaid: "1000"
        ),
        ScheduleEvent(
            title: "婚礼晚宴",
            city: "杭州",
            venue: "西溪悦榕庄",
            date: date(dayOffset: 2),
            status: .reserved,
            sessionType: .weddingDinner,
            partySide: .bride,
            contactName: "新娘",
            phone: "13900001111",
            note: "目前先占档，等酒店敲定后再确认执行。",
            totalPrice: "9800",
            depositPaid: "2000"
        ),
        ScheduleEvent(
            title: "活动全天",
            city: "苏州",
            venue: "金鸡湖凯宾斯基",
            date: date(dayOffset: 6),
            status: .booked,
            sessionType: .eventFullDay,
            partySide: .groom,
            contactName: "策划",
            phone: "13722223333",
            note: "品牌活动整天执行，需要提前踩点。",
            totalPrice: "5200",
            depositPaid: "5200"
        ),
        ScheduleEvent(
            title: "不接单",
            city: "南京",
            venue: "个人休整",
            date: date(dayOffset: 9),
            status: .closed,
            sessionType: .unavailable,
            partySide: .bride,
            contactName: "本人",
            phone: "13800000000",
            note: "当天封闭，不再安排任何新增接单。",
            totalPrice: "0",
            depositPaid: "0"
        ),
        ScheduleEvent(
            title: "活动半天",
            city: "上海",
            venue: "前滩香格里拉",
            date: date(dayOffset: 14),
            status: .reserved,
            sessionType: .eventHalfDay,
            partySide: .groom,
            contactName: "统筹",
            phone: "13666668888",
            note: "半天活动通告，待主办确认最终执行名单。",
            totalPrice: "2800",
            depositPaid: "500"
        )
    ]

    static let heatMetrics: [HeatMetric] = [
        HeatMetric(title: "本周询单", value: "128", accent: AppColors.actionRed, delta: "+18%"),
        HeatMetric(title: "爆发城市", value: "6", accent: AppColors.functionYellow, delta: "+2"),
        HeatMetric(title: "成单概率", value: "34%", accent: AppColors.rewardGreen, delta: "+5%")
    ]

    static let cityHeat: [CityHeat] = [
        CityHeat(city: "上海", score: 96, demandLabel: "主持需求强"),
        CityHeat(city: "杭州", score: 92, demandLabel: "摄影订单快增"),
        CityHeat(city: "苏州", score: 88, demandLabel: "双机摄像活跃"),
        CityHeat(city: "宁波", score: 84, demandLabel: "跟妆搜索升温")
    ]

    static let leadItems: [LeadItem] = [
        LeadItem(title: "四大金刚整包", budget: "¥18k-22k", city: "上海", weddingDate: "4 月 18 日", type: "发单"),
        LeadItem(title: "主持 + 摄影查档", budget: "¥8k-10k", city: "杭州", weddingDate: "5 月 2 日", type: "查档"),
        LeadItem(title: "跟妆档期匹配", budget: "¥3k-4k", city: "苏州", weddingDate: "5 月 10 日", type: "查档")
    ]

    static let portfolioItems: [PortfolioItem] = [
        PortfolioItem(title: "白昼极简厅", category: "主持作品", city: "上海", summary: "高对比白场地，流程精准，适合极简现代婚礼。", tags: ["极简", "室内", "午宴"]),
        PortfolioItem(title: "水岸晚宴", category: "摄影作品", city: "杭州", summary: "冷暖对照，兼顾纪实与仪式感。", tags: ["夜景", "纪实", "双机"]),
        PortfolioItem(title: "山地晨拍", category: "摄像作品", city: "莫干山", summary: "晨雾氛围明显，适合电影感剪辑。", tags: ["户外", "晨拍", "电影感"])
    ]

    private static func date(dayOffset: Int) -> Date {
        Calendar.current.date(byAdding: .day, value: dayOffset, to: Calendar.current.startOfDay(for: .now)) ?? .now
    }
}
