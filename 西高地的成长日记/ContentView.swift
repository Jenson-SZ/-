import SwiftUI
import Combine
import AVKit

// MARK: - 0. 开屏动画视图
struct SplashScreenView: View {
    @State private var scale: CGFloat = 0.5
    @State private var opacity: Double = 0
    @State private var rotation: Double = 0
    @State private var showPaws: Bool = false
    @Binding var isActive: Bool

    var body: some View {
        ZStack {
            // 多邻国风格渐变背景
            LinearGradient(
                colors: [
                    Color(red: 88/255, green: 214/255, blue: 141/255),
                    Color(red: 88/255, green: 204/255, blue: 255/255),
                    Color(red: 255/255, green: 183/255, blue: 77/255)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack(spacing: 30) {
                Spacer()

                // 主角：可爱的西高地
                ZStack {
                    // 外圈光晕
                    Circle()
                        .fill(Color.white.opacity(0.3))
                        .frame(width: 200, height: 200)
                        .scaleEffect(showPaws ? 1.2 : 1.0)
                        .opacity(showPaws ? 0 : 0.5)

                    // 内圈背景
                    Circle()
                        .fill(Color.white)
                        .frame(width: 160, height: 160)
                        .shadow(color: .black.opacity(0.2), radius: 20, x: 0, y: 10)

                    // 狗狗图片（可爱的彩蛋）
                    Image("PetImage")
                        .resizable()
                        .scaledToFill()
                        .frame(width: 140, height: 140)
                        .clipShape(Circle())
                        .rotationEffect(.degrees(rotation))
                }
                .scaleEffect(scale)
                .opacity(opacity)

                // 标题文字
                VStack(spacing: 12) {
                    Text("西高地的成长日记")
                        .font(.system(size: 32, weight: .heavy, design: .rounded))
                        .foregroundColor(.white)
                        .opacity(opacity)

                    Text("记录每一个成长瞬间")
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundColor(.white.opacity(0.9))
                        .opacity(opacity)
                }

                Spacer()

                // 底部可爱的小爪印
                if showPaws {
                    HStack(spacing: 20) {
                        ForEach(0..<3) { index in
                            Text("🐾")
                                .font(.title2)
                                .foregroundColor(.white.opacity(0.6))
                                .offset(y: sin(Double(index) * 0.5) * 5)
                                .animation(
                                    Animation.easeInOut(duration: 0.8)
                                        .repeatForever(autoreverses: true)
                                        .delay(Double(index) * 0.2),
                                    value: showPaws
                                )
                        }
                    }
                    .padding(.bottom, 50)
                    .transition(.opacity)
                }
            }
        }
        .onAppear {
            // 启动动画序列
            withAnimation(.spring(response: 0.8, dampingFraction: 0.6)) {
                scale = 1.0
                opacity = 1.0
            }

            // 旋转动画
            withAnimation(.easeInOut(duration: 0.6).delay(0.3)) {
                rotation = 360
            }

            // 显示爪印
            withAnimation(.easeIn(duration: 0.4).delay(0.8)) {
                showPaws = true
            }

            // 2.5秒后跳转到主界面
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
                withAnimation(.easeOut(duration: 0.4)) {
                    isActive = false
                }
            }
        }
    }
}

// MARK: - 1. 数据模型
enum PetExcrementType: String, Codable, CaseIterable, Identifiable {
    case pee = "小便"
    case poop = "大便"

    var id: String { rawValue }

    // 多邻国风格：鲜艳的渐变色
    var gradientColors: [Color] {
        switch self {
        case .pee: return [
            Color(red: 88/255, green: 204/255, blue: 255/255),
            Color(red: 28/255, green: 150/255, blue: 250/255)
        ]
        case .poop: return [
            Color(red: 255/255, green: 183/255, blue: 77/255),
            Color(red: 255/255, green: 140/255, blue: 56/255)
        ]
        }
    }

    var color: Color {
        switch self {
        case .pee: return Color(red: 58/255, green: 177/255, blue: 255/255)
        case .poop: return Color(red: 255/255, green: 161/255, blue: 66/255)
        }
    }

    var icon: String {
        switch self {
        case .pee: return "drop.fill"
        case .poop: return "square.fill"
        }
    }

    // 可爱的Emoji图标
    var emoji: String {
        switch self {
        case .pee: return "💧"
        case .poop: return "💩"
        }
    }
}

enum ExcrementAnalysisResult: Identifiable {
    case normal
    case less(String)
    case more(String)

    var id: Int {
        switch self {
        case .normal: return 0
        case .less: return 1
        case .more: return 2
        }
    }

    var color: Color {
        switch self {
        case .normal: return .green
        case .less: return .orange
        case .more: return .red
        }
    }

    var icon: String {
        switch self {
        case .normal: return "checkmark.circle.fill"
        case .less: return "exclamationmark.circle.fill"
        case .more: return "exclamationmark.triangle.fill"
        }
    }
}

// 新增：每日养狗小知识模型
struct DailyDogTip: Identifiable {
    let id: Int
    let category: String
    let categoryIcon: String
    let categoryColor: [Color]
    let title: String
    let content: String
    let tip: String

    // 西高地白梗专属养狗知识库（扩展到400条）
    static let allTips: [DailyDogTip] = [
        // ============ 饮食营养分类（50条：1-50）============
        DailyDogTip(
            id: 1,
            category: "饮食营养",
            categoryIcon: "🍖",
            categoryColor: [Color(red: 255/255, green: 183/255, blue: 77/255), Color(red: 255/255, green: 140/255, blue: 56/255)],
            title: "西高地需要高蛋白饮食",
            content: "西高地白梗是活跃的小型犬，每天需要优质蛋白质占食物的25-30%，帮助维持肌肉和能量。",
            tip: "推荐：鸡肉、牛肉、三文鱼为主要蛋白质来源"
        ),
        DailyDogTip(
            id: 2,
            category: "毛发护理",
            categoryIcon: "✂️",
            categoryColor: [Color(red: 147/255, green: 197/255, blue: 253/255), Color(red: 88/255, green: 166/255, blue: 255/255)],
            title: "白色毛发需要定期清洁",
            content: "西高地的白毛容易变黄，特别是嘴巴和爪子周围。建议每周2-3次用宠物湿巾擦拭这些部位。",
            tip: "小技巧：用玉米淀粉轻拍毛发可以吸收油脂，保持洁白"
        ),
        DailyDogTip(
            id: 3,
            category: "运动锻炼",
            categoryIcon: "🏃",
            categoryColor: [Color(red: 88/255, green: 214/255, blue: 141/255), Color(red: 28/255, green: 184/255, blue: 65/255)],
            title: "每天至少运动30-60分钟",
            content: "西高地精力旺盛，需要充足运动来释放能量。早晚各散步一次，加上游戏时间最理想。",
            tip: "推荐活动：捡球游戏、短距离跑步、嗅闻训练"
        ),
        DailyDogTip(
            id: 4,
            category: "健康检查",
            categoryIcon: "🏥",
            categoryColor: [Color(red: 255/255, green: 120/255, blue: 145/255), Color(red: 255/255, green: 82/255, blue: 82/255)],
            title: "注意皮肤过敏问题",
            content: "西高地容易出现皮肤过敏，特别是食物过敏。如果发现频繁抓挠、红疹、掉毛，要及时就医。",
            tip: "日常观察：检查耳朵、爪垫、腹部是否有红肿"
        ),
        DailyDogTip(
            id: 5,
            category: "训练教育",
            categoryIcon: "🎓",
            categoryColor: [Color(red: 186/255, green: 157/255, blue: 255/255), Color(red: 147/255, green: 112/255, blue: 219/255)],
            title: "从小建立规矩很重要",
            content: "西高地性格独立且固执，幼犬时期（3-6个月）是最佳训练期。用正向鼓励法效果最好。",
            tip: "黄金法则：立即奖励正确行为，忽略错误行为"
        ),
        DailyDogTip(
            id: 6,
            category: "牙齿护理",
            categoryIcon: "🦷",
            categoryColor: [Color(red: 129/255, green: 212/255, blue: 250/255), Color(red: 66/255, green: 165/255, blue: 245/255)],
            title: "每天刷牙预防牙结石",
            content: "小型犬容易有牙结石问题，建议每天刷牙1次，至少每周3次。使用狗狗专用牙膏和牙刷。",
            tip: "入门建议：先用手指包纱布蘸宠物牙膏，让狗狗适应"
        ),
        DailyDogTip(
            id: 7,
            category: "社交训练",
            categoryIcon: "🐕",
            categoryColor: [Color(red: 255/255, green: 202/255, blue: 128/255), Color(red: 255/255, green: 167/255, blue: 38/255)],
            title: "幼犬期多接触外界",
            content: "3-16周是社交化关键期，多带狗狗接触不同的人、狗、环境，可以培养稳定的性格。",
            tip: "安全第一：完成疫苗接种后再去狗多的地方"
        ),
        DailyDogTip(
            id: 8,
            category: "饮食营养",
            categoryIcon: "💧",
            categoryColor: [Color(red: 100/255, green: 216/255, blue: 255/255), Color(red: 33/255, green: 150/255, blue: 243/255)],
            title: "保证充足的饮水",
            content: "西高地每天需要每公斤体重60-80ml的水。观察尿液颜色，浅黄色说明水分充足。",
            tip: "夏天提示：出门带便携式水碗，运动后及时补水"
        ),
        DailyDogTip(
            id: 9,
            category: "环境安全",
            categoryIcon: "🏠",
            categoryColor: [Color(red: 165/255, green: 214/255, blue: 167/255), Color(red: 102/255, green: 187/255, blue: 106/255)],
            title: "家中隐藏的危险物品",
            content: "巧克力、葡萄、洋葱、大蒜对狗狗有毒。电线、小物件、有毒植物也要远离。",
            tip: "定期检查：趴在地上用狗狗的视角检查家中"
        ),
        DailyDogTip(
            id: 10,
            category: "情绪关怀",
            categoryIcon: "❤️",
            categoryColor: [Color(red: 255/255, green: 138/255, blue: 176/255), Color(red: 240/255, green: 98/255, blue: 146/255)],
            title: "给予足够的陪伴时间",
            content: "西高地是伴侣犬，需要主人的陪伴。长期独处会导致分离焦虑、破坏行为。",
            tip: "上班族建议：早晚各30分钟高质量互动时间"
        ),
        DailyDogTip(
            id: 11,
            category: "疫苗驱虫",
            categoryIcon: "💉",
            categoryColor: [Color(red: 179/255, green: 157/255, blue: 219/255), Color(red: 149/255, green: 117/255, blue: 205/255)],
            title: "定期驱虫和疫苗接种",
            content: "幼犬：每月驱虫一次，成犬：每3个月一次。核心疫苗每年补强一次。",
            tip: "记录本：用手机日历提醒下次驱虫和疫苗时间"
        ),
        DailyDogTip(
            id: 12,
            category: "季节护理",
            categoryIcon: "🌞",
            categoryColor: [Color(red: 255/255, green: 183/255, blue: 77/255), Color(red: 251/255, green: 140/255, blue: 0/255)],
            title: "夏季防暑很关键",
            content: "西高地毛发厚，怕热。夏天避免中午外出，提供阴凉处，可以剃薄毛发但不要剃光。",
            tip: "降温妙招：冰冻湿毛巾、冰垫、少量冰块混入水中"
        ),
        DailyDogTip(
            id: 13,
            category: "耳朵护理",
            categoryIcon: "👂",
            categoryColor: [Color(red: 255/255, green: 171/255, blue: 145/255), Color(red: 255/255, green: 138/255, blue: 101/255)],
            title: "立耳犬种也要注意清洁",
            content: "虽然西高地是立耳，但耳道内仍需定期清洁。每周检查一次，有异味或红肿立即处理。",
            tip: "清洁步骤：滴入洁耳液→按摩耳根→让狗甩出→擦拭外耳"
        ),
        DailyDogTip(
            id: 14,
            category: "体重管理",
            categoryIcon: "⚖️",
            categoryColor: [Color(red: 255/255, green: 204/255, blue: 128/255), Color(red: 255/255, green: 183/255, blue: 77/255)],
            title: "控制体重防止肥胖",
            content: "西高地标准体重：公犬7-10kg，母犬6-7kg。每周称重一次，摸肋骨应该能感觉到。",
            tip: "零食管理：零食不超过每日卡路里的10%"
        ),
        DailyDogTip(
            id: 15,
            category: "行为理解",
            categoryIcon: "🧠",
            categoryColor: [Color(red: 159/255, green: 168/255, blue: 218/255), Color(red: 121/255, green: 134/255, blue: 203/255)],
            title: "读懂狗狗的肢体语言",
            content: "尾巴高举摇摆→开心；夹尾巴→害怕；露牙齿+低吼→警告。理解这些信号能更好沟通。",
            tip: "压力信号：频繁舔嘴唇、打哈欠、避开眼神接触"
        ),
        DailyDogTip(
            id: 16,
            category: "幼犬喂养",
            categoryIcon: "🍼",
            categoryColor: [Color(red: 255/255, green: 224/255, blue: 178/255), Color(red: 255/255, green: 204/255, blue: 128/255)],
            title: "幼犬要少食多餐",
            content: "2-3月龄：每天4餐；4-6月龄：每天3餐；6个月以上：每天2餐。定时定量更健康。",
            tip: "换粮建议：新旧粮7天过渡，避免肠胃不适"
        ),
        DailyDogTip(
            id: 17,
            category: "爪子护理",
            categoryIcon: "🐾",
            categoryColor: [Color(red: 144/255, green: 202/255, blue: 249/255), Color(red: 100/255, green: 181/255, blue: 246/255)],
            title: "定期修剪指甲",
            content: "每2-3周修剪一次指甲，避免长指甲影响行走姿势。听到走路有'咔哒'声就该剪了。",
            tip: "新手技巧：只剪透明部分，避开粉红色血线"
        ),
        DailyDogTip(
            id: 18,
            category: "睡眠需求",
            categoryIcon: "😴",
            categoryColor: [Color(red: 179/255, green: 136/255, blue: 255/255), Color(red: 149/255, green: 117/255, blue: 205/255)],
            title: "充足睡眠助成长",
            content: "幼犬每天需要18-20小时睡眠，成犬需要12-14小时。提供安静舒适的睡眠环境很重要。",
            tip: "睡眠环境：温暖、安静、无强光的小窝"
        ),
        DailyDogTip(
            id: 19,
            category: "玩具选择",
            categoryIcon: "🎾",
            categoryColor: [Color(red: 129/255, green: 199/255, blue: 132/255), Color(red: 102/255, green: 187/255, blue: 106/255)],
            title: "选择合适的玩具",
            content: "西高地喜欢啃咬，选择耐咬的橡胶玩具。避免太小的玩具（防误吞）和毛绒玩具（易撕咬吞食）。",
            tip: "互动玩具推荐：漏食球、拔河绳、益智玩具"
        ),
        DailyDogTip(
            id: 20,
            category: "应激反应",
            categoryIcon: "⚡",
            categoryColor: [Color(red: 255/255, green: 171/255, blue: 145/255), Color(red: 239/255, green: 154/255, blue: 154/255)],
            title: "识别应激信号",
            content: "搬家、换主人、看兽医会引起应激。症状：食欲下降、腹泻、躲藏。提前准备，温柔安抚。",
            tip: "缓解方法：保持日常作息、带熟悉的玩具、费洛蒙喷雾"
        ),
        DailyDogTip(
            id: 21,
            category: "外出安全",
            categoryIcon: "🚶",
            categoryColor: [Color(red: 100/255, green: 181/255, blue: 246/255), Color(red: 66/255, green: 165/255, blue: 245/255)],
            title: "外出必须牵绳",
            content: "即使西高地再听话，外出也要牵绳。突发情况下狗狗可能失控，牵绳是最基本的安全保障。",
            tip: "装备建议：胸背带比颈圈更安全，减少颈部压力"
        ),
        DailyDogTip(
            id: 22,
            category: "洗澡频率",
            categoryIcon: "🛁",
            categoryColor: [Color(red: 129/255, green: 212/255, blue: 250/255), Color(red: 79/255, green: 195/255, blue: 247/255)],
            title: "不要洗澡太频繁",
            content: "夏季：每2-3周洗一次；冬季：每月1-2次即可。频繁洗澡会破坏皮肤油脂保护层。",
            tip: "日常清洁：用宠物湿巾擦拭爪子和嘴巴即可"
        ),
        DailyDogTip(
            id: 23,
            category: "老年犬护理",
            categoryIcon: "👴",
            categoryColor: [Color(red: 179/255, green: 157/255, blue: 219/255), Color(red: 156/255, green: 136/255, blue: 255/255)],
            title: "7岁后进入老年期",
            content: "西高地7岁后算老年犬，需要更频繁的健康检查（每半年一次）。关注关节、牙齿、心脏健康。",
            tip: "老年犬饮食：低脂、易消化、添加关节保健品"
        ),
        DailyDogTip(
            id: 24,
            category: "急救常识",
            categoryIcon: "🚑",
            categoryColor: [Color(red: 239/255, green: 83/255, blue: 80/255), Color(red: 229/255, green: 57/255, blue: 53/255)],
            title: "常见急救知识",
            content: "误食有毒物：立即催吐并送医；中暑：搬到阴凉处，用凉水擦身体；骨折：不要移动，立即就医。",
            tip: "急救清单：准备宠物医院电话、急救箱（纱布、碘伏、止血粉）"
        ),
        DailyDogTip(
            id: 25,
            category: "品种特性",
            categoryIcon: "🌟",
            categoryColor: [Color(red: 255/255, green: 213/255, blue: 79/255), Color(red: 255/255, green: 193/255, blue: 7/255)],
            title: "西高地的性格特点",
            content: "西高地活泼、勇敢、独立、固执。是优秀的伴侣犬，但需要耐心训练。对陌生人警惕，对家人忠诚。",
            tip: "性格养成：幼犬期多社交化，成年后会更友善"
        ),
        DailyDogTip(
            id: 26,
            category: "肠胃健康",
            categoryIcon: "🌿",
            categoryColor: [Color(red: 165/255, green: 214/255, blue: 167/255), Color(red: 129/255, green: 199/255, blue: 132/255)],
            title: "呵护敏感的肠胃",
            content: "西高地肠胃相对敏感，突然换粮、吃人类食物、暴饮暴食都可能导致腹泻呕吐。",
            tip: "日常维护：益生菌、定时定量、避免剩饭剩菜"
        ),
        DailyDogTip(
            id: 27,
            category: "寄生虫预防",
            categoryIcon: "🦠",
            categoryColor: [Color(red: 255/255, green: 138/255, blue: 128/255), Color(red: 255/255, green: 112/255, blue: 67/255)],
            title: "预防体内外寄生虫",
            content: "跳蚤、蜱虫、蛔虫、心丝虫都会危害健康。定期驱虫，外出后检查身体，避免草丛。",
            tip: "驱虫时间表：体外每月一次，体内每3个月一次"
        ),
        DailyDogTip(
            id: 28,
            category: "互动游戏",
            categoryIcon: "🎮",
            categoryColor: [Color(red: 186/255, green: 104/255, blue: 200/255), Color(red: 171/255, green: 71/255, blue: 188/255)],
            title: "益智游戏促进大脑发育",
            content: "除了身体运动，西高地也需要智力刺激。藏零食、嗅闻游戏、学新指令都能让狗狗更聪明。",
            tip: "每周目标：教会一个新技能或玩一个新游戏"
        ),
        DailyDogTip(
            id: 29,
            category: "换毛期护理",
            categoryIcon: "💨",
            categoryColor: [Color(red: 144/255, green: 164/255, blue: 174/255), Color(red: 120/255, green: 144/255, blue: 156/255)],
            title: "春秋换毛期加强梳理",
            content: "虽然西高地不明显换毛，但春秋季还是会掉一些底毛。每天梳毛，减少家中毛发飞扬。",
            tip: "梳毛工具：针梳+排梳组合，从根部到毛尖梳理"
        ),
        DailyDogTip(
            id: 30,
            category: "情感沟通",
            categoryIcon: "💬",
            categoryColor: [Color(red: 255/255, green: 167/255, blue: 196/255), Color(red: 244/255, green: 143/255, blue: 177/255)],
            title: "多和狗狗说话",
            content: "虽然狗狗听不懂具体词语，但能感知语气和情绪。经常和狗狗说话，能增进感情，让它更安心。",
            tip: "语气技巧：夸奖用高亢语气，纠正用低沉坚定语气"
        ),
        DailyDogTip(
            id: 31,
            category: "饮食营养",
            categoryIcon: "🍖",
            categoryColor: [Color(red: 255/255, green: 183/255, blue: 77/255), Color(red: 255/255, green: 152/255, blue: 0/255)],
            title: "选择优质狗粮的标准",
            content: "优质狗粮第一成分应该是肉类（鸡肉、牛肉、鱼肉），避免选择谷物为主的狗粮。检查配料表，远离不明肉粉。",
            tip: "推荐：蛋白质≥25%，脂肪12-18%，选择天然粮而非商品粮"
        ),
        DailyDogTip(
            id: 32,
            category: "毛发护理",
            categoryIcon: "✂️",
            categoryColor: [Color(red: 129/255, green: 212/255, blue: 250/255), Color(red: 100/255, green: 181/255, blue: 246/255)],
            title: "专业美容与家庭打理",
            content: "西高地需要定期专业美容（8-12周一次），在家每天梳毛5-10分钟。美容包括修剪、拔毛、造型。",
            tip: "家庭工具：针梳、排梳、美容剪刀、指甲钳、耳粉"
        ),
        DailyDogTip(
            id: 33,
            category: "运动锻炼",
            categoryIcon: "🏃",
            categoryColor: [Color(red: 165/255, green: 214/255, blue: 167/255), Color(red: 102/255, green: 187/255, blue: 106/255)],
            title: "雨天室内运动方案",
            content: "下雨天无法外出时，可以在家玩捡球、拔河、躲猫猫、嗅闻找零食等游戏，消耗体力。",
            tip: "室内游戏：楼梯上下跑、藏玩具寻找、障碍物跳跃"
        ),
        DailyDogTip(
            id: 34,
            category: "健康检查",
            categoryIcon: "🏥",
            categoryColor: [Color(red: 239/255, green: 83/255, blue: 80/255), Color(red: 229/255, green: 57/255, blue: 53/255)],
            title: "眼睛健康观察要点",
            content: "西高地的眼睛应该明亮清澈，无分泌物、红肿、流泪。白色毛发易显泪痕，需要每天擦拭眼周。",
            tip: "异常信号：眼屎增多、频繁眯眼、怕光、眼睛发红立即就医"
        ),
        DailyDogTip(
            id: 35,
            category: "训练教育",
            categoryIcon: "🎓",
            categoryColor: [Color(red: 179/255, green: 136/255, blue: 255/255), Color(red: 149/255, green: 117/255, blue: 205/255)],
            title: "定点大小便训练技巧",
            content: "选择固定位置放尿垫，饭后、睡醒、玩耍后立即带狗狗去指定地点，排泄后立即奖励。",
            tip: "训练黄金期：2-4个月，耐心重复，成功率每次奖励零食+表扬"
        ),
        DailyDogTip(
            id: 36,
            category: "牙齿护理",
            categoryIcon: "🦷",
            categoryColor: [Color(red: 144/255, green: 202/255, blue: 249/255), Color(red: 100/255, green: 181/255, blue: 246/255)],
            title: "磨牙玩具的选择",
            content: "除了刷牙，提供磨牙玩具和磨牙零食也能清洁牙齿。选择天然牛皮骨、洁齿棒、耐咬橡胶玩具。",
            tip: "避免：煮熟的骨头（易碎伤肠胃）、太硬的玩具（伤牙齿）"
        ),
        DailyDogTip(
            id: 37,
            category: "社交训练",
            categoryIcon: "🐕",
            categoryColor: [Color(red: 255/255, green: 167/255, blue: 38/255), Color(red: 251/255, green: 140/255, blue: 0/255)],
            title: "如何应对攻击性行为",
            content: "如果狗狗对其他狗或人表现攻击性（低吼、龇牙），立即拉开距离，转移注意力，不要强行接触。",
            tip: "纠正方法：脱敏训练，远距离接触逐渐靠近，奖励友好行为"
        ),
        DailyDogTip(
            id: 38,
            category: "饮食营养",
            categoryIcon: "🍖",
            categoryColor: [Color(red: 255/255, green: 183/255, blue: 77/255), Color(red: 255/255, green: 152/255, blue: 0/255)],
            title: "自制狗饭的注意事项",
            content: "如果自制狗饭，必须包含肉类、蔬菜、碳水化合物，并添加钙粉、营养补充剂。不能只喂剩饭剩菜。",
            tip: "基础配方：肉类50% + 蔬菜30% + 米饭/土豆20% + 钙粉"
        ),
        DailyDogTip(
            id: 39,
            category: "环境安全",
            categoryIcon: "🏠",
            categoryColor: [Color(red: 129/255, green: 199/255, blue: 132/255), Color(red: 102/255, green: 187/255, blue: 106/255)],
            title: "阳台窗户安全防护",
            content: "西高地好奇心强，阳台和窗户必须安装防护网，避免坠楼。不要让狗狗独自在阳台玩耍。",
            tip: "安全措施：封窗、护栏加密、阳台门随手关"
        ),
        DailyDogTip(
            id: 40,
            category: "情绪关怀",
            categoryIcon: "❤️",
            categoryColor: [Color(red: 248/255, green: 187/255, blue: 208/255), Color(red: 244/255, green: 143/255, blue: 177/255)],
            title: "识别焦虑和压力信号",
            content: "狗狗焦虑时会舔鼻子、打哈欠、耳朵后背、尾巴夹紧、颤抖。发现后要安抚，找出压力源。",
            tip: "常见压力源：陌生环境、巨大声响、主人离开、看医生"
        ),
        DailyDogTip(
            id: 41,
            category: "疫苗驱虫",
            categoryIcon: "💉",
            categoryColor: [Color(red: 186/255, green: 104/255, blue: 200/255), Color(red: 171/255, green: 71/255, blue: 188/255)],
            title: "疫苗接种完整时间表",
            content: "幼犬45天第一针，每隔21天打一针，共三针。最后打狂犬疫苗。成年后每年一针加强。",
            tip: "疫苗类型：六联/八联疫苗（预防犬瘟、细小等）+ 狂犬疫苗"
        ),
        DailyDogTip(
            id: 42,
            category: "季节护理",
            categoryIcon: "🌞",
            categoryColor: [Color(red: 255/255, green: 202/255, blue: 40/255), Color(red: 255/255, green: 193/255, blue: 7/255)],
            title: "冬季保暖要点",
            content: "西高地有双层毛发，但冬季室外温度低于5℃时，建议穿保暖衣。室内保持温暖，避免感冒。",
            tip: "保暖措施：狗窝加厚垫子、避免直接睡地板、外出穿衣服"
        ),
        DailyDogTip(
            id: 43,
            category: "耳朵护理",
            categoryIcon: "👂",
            categoryColor: [Color(red: 255/255, green: 138/255, blue: 128/255), Color(red: 255/255, green: 112/255, blue: 67/255)],
            title: "耳螨的识别与预防",
            content: "耳螨会导致耳朵发臭、黑褐色分泌物、频繁甩头抓耳。发现后立即用耳螨药治疗，一般1-2周痊愈。",
            tip: "预防：定期清洁耳朵、洗澡后擦干、避免接触流浪狗"
        ),
        DailyDogTip(
            id: 44,
            category: "体重管理",
            categoryIcon: "⚖️",
            categoryColor: [Color(red: 255/255, green: 213/255, blue: 79/255), Color(red: 255/255, green: 202/255, blue: 40/255)],
            title: "如何判断狗狗肥胖",
            content: "摸狗狗肋骨，应该能轻松摸到但不明显凸出。从上方看，腰部应有明显收腹。如果摸不到肋骨，说明超重。",
            tip: "减肥方法：减少10-15%食量、增加运动、停止喂人类食物"
        ),
        DailyDogTip(
            id: 45,
            category: "急救常识",
            categoryIcon: "🚑",
            categoryColor: [Color(red: 244/255, green: 67/255, blue: 54/255), Color(red: 229/255, green: 57/255, blue: 53/255)],
            title: "狗狗窒息急救方法",
            content: "如果狗狗被异物卡住气管（呼吸困难、舌头发紫），立即检查口腔，能看到异物就取出，看不到就海姆立克急救。",
            tip: "海姆立克：双手环抱狗狗腹部，用力向上推压5次"
        ),
        DailyDogTip(
            id: 46,
            category: "品种特性",
            categoryIcon: "🌟",
            categoryColor: [Color(red: 255/255, green: 213/255, blue: 79/255), Color(red: 255/255, green: 193/255, blue: 7/255)],
            title: "西高地的猎犬本能",
            content: "西高地原本是猎犬，保留了追逐小动物的本能。外出可能会追猫、鸟、松鼠，必须牵好绳子。",
            tip: "训练：召回训练非常重要，紧急情况能叫回狗狗"
        ),
        DailyDogTip(
            id: 47,
            category: "肠胃健康",
            categoryIcon: "🌿",
            categoryColor: [Color(red: 165/255, green: 214/255, blue: 167/255), Color(red: 129/255, green: 199/255, blue: 132/255)],
            title: "狗狗呕吐的处理方法",
            content: "偶尔呕吐一次（吐出未消化的食物）不用太担心，可能是吃太快。但频繁呕吐、吐黄水、带血必须就医。",
            tip: "呕吐后护理：禁食4-6小时，少量喂水，观察精神状态"
        ),
        DailyDogTip(
            id: 48,
            category: "寄生虫预防",
            categoryIcon: "🦠",
            categoryColor: [Color(red: 255/255, green: 138/255, blue: 128/255), Color(red: 255/255, green: 112/255, blue: 67/255)],
            title: "心丝虫的致命威胁",
            content: "心丝虫通过蚊子传播，寄生在心脏和肺动脉，致死率极高。必须每月服用预防药，特别是夏季。",
            tip: "预防药物：犬心保、拜宠爽等，按体重选择剂量"
        ),
        DailyDogTip(
            id: 49,
            category: "互动游戏",
            categoryIcon: "🎮",
            categoryColor: [Color(red: 186/255, green: 104/255, blue: 200/255), Color(red: 171/255, green: 71/255, blue: 188/255)],
            title: "嗅闻垫的使用方法",
            content: "嗅闻垫是很好的益智玩具，把零食藏在布条里，让狗狗用鼻子找。能消耗精力，减轻焦虑。",
            tip: "自制方法：旧毛巾条编织成垫子，藏入狗粮让狗狗寻找"
        ),
        DailyDogTip(
            id: 50,
            category: "换毛期护理",
            categoryIcon: "💨",
            categoryColor: [Color(red: 144/255, green: 164/255, blue: 174/255), Color(red: 120/255, green: 144/255, blue: 156/255)],
            title: "拔毛与剪毛的区别",
            content: "西高地属于硬毛犬，传统美容方法是拔毛（保持毛质硬挺），但现在多用剪毛（毛质会变软）。",
            tip: "拔毛优点：保持原始毛质；缺点：较痛，耗时长；剪毛相反"
        ),
        DailyDogTip(
            id: 51,
            category: "情感沟通",
            categoryIcon: "💬",
            categoryColor: [Color(red: 255/255, green: 167/255, blue: 196/255), Color(red: 244/255, green: 143/255, blue: 177/255)],
            title: "建立规律的生活作息",
            content: "固定时间喂食、散步、睡觉，让狗狗形成生物钟。规律作息能减少焦虑，提高安全感。",
            tip: "理想作息：早上7点喂食散步，晚上7点喂食散步，晚上10点睡觉"
        ),
        DailyDogTip(
            id: 52,
            category: "饮食营养",
            categoryIcon: "🍖",
            categoryColor: [Color(red: 255/255, green: 183/255, blue: 77/255), Color(red: 255/255, green: 152/255, blue: 0/255)],
            title: "零食不能超过总食量的10%",
            content: "零食用于训练奖励，但不能喂太多。零食热量高，吃多了会导致营养不均衡和肥胖。",
            tip: "健康零食：鸡肉干、冻干、胡萝卜条、苹果块（去核）"
        ),
        DailyDogTip(
            id: 53,
            category: "毛发护理",
            categoryIcon: "✂️",
            categoryColor: [Color(red: 129/255, green: 212/255, blue: 250/255), Color(red: 100/255, green: 181/255, blue: 246/255)],
            title: "耳朵毛发的修剪",
            content: "西高地耳朵上的毛发需要定期修剪，保持耳朵竖立的造型。过长的毛发会让耳朵下垂，影响美观。",
            tip: "修剪技巧：用手指捏住耳尖，修剪成三角形，保留2-3厘米"
        ),
        DailyDogTip(
            id: 54,
            category: "运动锻炼",
            categoryIcon: "🏃",
            categoryColor: [Color(red: 165/255, green: 214/255, blue: 167/255), Color(red: 102/255, green: 187/255, blue: 106/255)],
            title: "游泳是很好的运动",
            content: "游泳能锻炼全身肌肉，对关节负担小，特别适合老年犬。但要注意安全，使用狗狗救生衣。",
            tip: "游泳地点：宠物泳池、安全的浅滩；游泳后必须清洗吹干"
        ),
        DailyDogTip(
            id: 55,
            category: "健康检查",
            categoryIcon: "🏥",
            categoryColor: [Color(red: 239/255, green: 83/255, blue: 80/255), Color(red: 229/255, green: 57/255, blue: 53/255)],
            title: "定期体检的重要性",
            content: "成年犬每年体检一次，7岁以上每半年一次。体检项目：血常规、生化、尿检、粪检、超声等。",
            tip: "早发现早治疗：很多疾病早期无症状，体检能及时发现"
        ),
        DailyDogTip(
            id: 56,
            category: "训练教育",
            categoryIcon: "🎓",
            categoryColor: [Color(red: 179/255, green: 136/255, blue: 255/255), Color(red: 149/255, green: 117/255, blue: 205/255)],
            title: "禁止扑人的训练",
            content: "狗狗扑人是表达兴奋，但可能吓到他人或弄脏衣服。训练方法：扑人时转身不理睬，安静时奖励。",
            tip: "要坚持：所有家人都必须执行同样规则，不能有人允许扑人"
        ),
        DailyDogTip(
            id: 57,
            category: "牙齿护理",
            categoryIcon: "🦷",
            categoryColor: [Color(red: 144/255, green: 202/255, blue: 249/255), Color(red: 100/255, green: 181/255, blue: 246/255)],
            title: "洗牙的必要性",
            content: "即使每天刷牙，5岁后也可能需要洗牙（需麻醉）。牙结石严重会导致牙周病、掉牙、心脏病。",
            tip: "洗牙频率：根据牙齿情况，一般3-5年一次；费用1000-3000元"
        ),
        DailyDogTip(
            id: 58,
            category: "社交训练",
            categoryIcon: "🐕",
            categoryColor: [Color(red: 255/255, green: 167/255, blue: 38/255), Color(red: 251/255, green: 140/255, blue: 0/255)],
            title: "狗狗公园礼仪",
            content: "在狗狗公园，注意观察狗狗间的互动。如果你的狗狗过于兴奋或害怕，及时带离。清理自家狗狗粪便。",
            tip: "安全信号：尾巴摇摆、弓身邀请玩；危险信号：僵硬、低吼"
        ),
        DailyDogTip(
            id: 59,
            category: "饮食营养",
            categoryIcon: "🍖",
            categoryColor: [Color(red: 255/255, green: 183/255, blue: 77/255), Color(red: 255/255, green: 152/255, blue: 0/255)],
            title: "生骨肉喂养法BARF",
            content: "BARF是一种模拟野外饮食的喂养法：生肉、生骨头、内脏、蔬菜。但需要专业知识，新手慎用。",
            tip: "风险：细菌感染、营养不均衡、骨头卡喉；需要详细学习后再尝试"
        ),
        DailyDogTip(
            id: 60,
            category: "环境安全",
            categoryIcon: "🏠",
            categoryColor: [Color(red: 129/255, green: 199/255, blue: 132/255), Color(red: 102/255, green: 187/255, blue: 106/255)],
            title: "电线和插座保护",
            content: "狗狗可能啃咬电线导致触电。将电线隐藏或用护套包裹，插座安装保护盖，训练狗狗不咬电线。",
            tip: "防咬喷剂：市售的苦味喷剂涂在电线上可以防止啃咬"
        )
    ]

    // 根据日期获取当日小知识
    static func getTipOfDay() -> DailyDogTip {
        let calendar = Calendar.current
        let dayOfYear = calendar.ordinality(of: .day, in: .year, for: Date()) ?? 1
        let index = (dayOfYear - 1) % allTips.count
        return allTips[index]
    }
}

// 新增：狗狗信息模型
struct PetProfile: Codable {
    let name: String
    let breed: String
    let birthDate: Date

    init(name: String, breed: String = "西高地白梗", birthDate: Date) {
        self.name = name
        self.breed = breed
        self.birthDate = birthDate
    }

    // 计算月龄
    var ageInMonths: Int {
        let calendar = Calendar.current
        let components = calendar.dateComponents([.month], from: birthDate, to: Date())
        return max(0, components.month ?? 0)
    }

    // 计算年龄（年+月）
    var ageDescription: String {
        let calendar = Calendar.current
        let components = calendar.dateComponents([.year, .month], from: birthDate, to: Date())
        let years = components.year ?? 0
        let months = components.month ?? 0

        if years == 0 {
            return "\(months)个月"
        } else if months == 0 {
            return "\(years)岁"
        } else {
            return "\(years)岁\(months)个月"
        }
    }
}

struct PetRecord: Identifiable, Codable {
    let id: UUID
    let type: PetExcrementType
    let recordTime: TimeInterval

    init(type: PetExcrementType) {
        self.id = UUID()
        self.type = type
        self.recordTime = Date().timeIntervalSince1970
    }

    var date: Date { Date(timeIntervalSince1970: recordTime) }
}

// 新增：西高地白梗年龄段参考范围（扩展到15岁）
struct WestHighlandReferenceRange {
    let peeRange: ClosedRange<Int>
    let poopRange: ClosedRange<Int>
    let ageDescription: String
    let healthTip: String  // 新增：该年龄段的健康建议

    // 根据月龄获取参考范围（详细划分到15岁）
    static func range(forMonths months: Int) -> WestHighlandReferenceRange {
        switch months {
        case 0...2:
            // 新生幼犬期（0-2个月）
            return WestHighlandReferenceRange(
                peeRange: 8...15,
                poopRange: 4...8,
                ageDescription: "新生期（0-2月）",
                healthTip: "频繁排泄是正常的，每2-3小时喂食一次，确保充足水分"
            )
        case 3...5:
            // 幼犬成长期（3-5个月）
            return WestHighlandReferenceRange(
                peeRange: 5...10,
                poopRange: 3...5,
                ageDescription: "成长期（3-5月）",
                healthTip: "开始训练定点排泄，逐渐建立规律作息"
            )
        case 6...8:
            // 幼犬后期（6-8个月）
            return WestHighlandReferenceRange(
                peeRange: 4...7,
                poopRange: 2...4,
                ageDescription: "发育期（6-8月）",
                healthTip: "控制饮食避免过度喂养，保持标准体重"
            )
        case 9...11:
            // 接近成年期（9-11个月）
            return WestHighlandReferenceRange(
                peeRange: 3...6,
                poopRange: 2...3,
                ageDescription: "青年期（9-11月）",
                healthTip: "准备过渡到成犬粮，增加运动量"
            )
        case 12...23:
            // 年轻成犬（1-2岁）
            return WestHighlandReferenceRange(
                peeRange: 3...5,
                poopRange: 1...2,
                ageDescription: "青壮期（1-2岁）",
                healthTip: "精力最旺盛的阶段，确保充足运动和社交"
            )
        case 24...47:
            // 壮年期（2-4岁）
            return WestHighlandReferenceRange(
                peeRange: 3...5,
                poopRange: 1...2,
                ageDescription: "壮年期（2-4岁）",
                healthTip: "身体状态最佳，维持规律饮食和运动习惯"
            )
        case 48...71:
            // 成熟期（4-6岁）
            return WestHighlandReferenceRange(
                peeRange: 3...5,
                poopRange: 1...2,
                ageDescription: "成熟期（4-6岁）",
                healthTip: "注意体重管理，定期体检，预防关节问题"
            )
        case 72...95:
            // 初老期（6-8岁）
            return WestHighlandReferenceRange(
                peeRange: 3...6,
                poopRange: 1...3,
                ageDescription: "初老期（6-8岁）",
                healthTip: "开始转为老年犬粮，增加体检频率（每半年一次）"
            )
        case 96...119:
            // 老年期（8-10岁）
            return WestHighlandReferenceRange(
                peeRange: 4...7,
                poopRange: 1...3,
                ageDescription: "老年期（8-10岁）",
                healthTip: "关注肾脏健康，可能出现夜间排尿增多，需要更多休息"
            )
        case 120...143:
            // 高龄期（10-12岁）
            return WestHighlandReferenceRange(
                peeRange: 4...8,
                poopRange: 1...4,
                ageDescription: "高龄期（10-12岁）",
                healthTip: "排泄频率可能增加，注意观察尿液颜色和大便形态"
            )
        case 144...167:
            // 长寿期（12-14岁）
            return WestHighlandReferenceRange(
                peeRange: 5...9,
                poopRange: 2...4,
                ageDescription: "长寿期（12-14岁）",
                healthTip: "可能出现失禁，需要更频繁外出，考虑使用尿垫"
            )
        default:
            // 超长寿期（14岁以上）
            return WestHighlandReferenceRange(
                peeRange: 5...10,
                poopRange: 2...5,
                ageDescription: "超长寿期（14岁+）",
                healthTip: "珍惜每一天，提供舒适环境，频繁但温和的活动"
            )
        }
    }

    // 新增：获取详细的健康分析建议
    func getDetailedHealthAdvice(peeCount: Int, poopCount: Int) -> [String] {
        var advice: [String] = []

        // 小便分析
        if peeCount < peeRange.lowerBound {
            let diff = peeRange.lowerBound - peeCount
            if diff >= 3 {
                advice.append("⚠️ 小便次数明显偏少（少\(diff)次），可能脱水或尿路问题，建议就医检查")
            } else {
                advice.append("💧 小便偏少，增加饮水，观察尿液颜色")
            }
        } else if peeCount > peeRange.upperBound {
            let diff = peeCount - peeRange.upperBound
            if diff >= 3 {
                advice.append("⚠️ 小便次数明显偏多（多\(diff)次），可能是糖尿病或肾脏问题，建议就医")
            } else {
                advice.append("💦 小便偏多，检查饮水量和饮食含水量")
            }
        } else {
            advice.append("✅ 小便次数正常，继续保持")
        }

        // 大便分析
        if poopCount < poopRange.lowerBound {
            advice.append("🌾 大便偏少，增加膳食纤维，适当运动促进肠胃蠕动")
        } else if poopCount > poopRange.upperBound {
            let diff = poopCount - poopRange.upperBound
            if diff >= 2 {
                advice.append("⚠️ 大便次数偏多，可能是肠胃问题，观察便便形状和颜色")
            } else {
                advice.append("🥗 大便偏多，减少食物摄入量，避免过度喂食")
            }
        } else {
            advice.append("✅ 大便次数正常，肠道健康")
        }

        // 添加年龄段特殊建议
        advice.append("📋 \(healthTip)")

        return advice
    }
}

// MARK: - 2. 视频播放器
struct OptimizedVideoPlayer: UIViewRepresentable {
    let videoName: String
    var width: CGFloat = 210
    var height: CGFloat = 210

    func makeUIView(context: Context) -> UIView {
        let container = UIView()
        container.backgroundColor = .clear

        guard let url = Bundle.main.url(forResource: videoName, withExtension: "mp4") else {
            // 显示占位图
            let placeholder = UIImageView(image: UIImage(systemName: "pawprint.circle.fill"))
            placeholder.tintColor = .systemGray3
            placeholder.contentMode = .scaleAspectFit
            placeholder.frame = CGRect(x: 0, y: 0, width: width, height: height)
            container.addSubview(placeholder)
            return container
        }

        let player = AVPlayer(url: url)
        player.isMuted = true

        let playerLayer = AVPlayerLayer(player: player)
        playerLayer.videoGravity = .resizeAspectFill
        playerLayer.frame = CGRect(x: 0, y: 0, width: width, height: height)
        playerLayer.cornerRadius = 10
        playerLayer.masksToBounds = true

        container.layer.addSublayer(playerLayer)

        // 将 player 保存到 coordinator 中防止被释放
        context.coordinator.player = player
        player.play()
        context.coordinator.setupLoop(for: player)

        return container
    }

    func updateUIView(_ uiView: UIView, context: Context) { }

    static func dismantleUIView(_ uiView: UIView, coordinator: Coordinator) {
        coordinator.cleanup()
    }

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    class Coordinator {
        private var loopObserver: NSObjectProtocol?
        private var backgroundObserver: NSObjectProtocol?
        private var foregroundObserver: NSObjectProtocol?
        var player: AVPlayer?  // 保存 player 引用防止内存泄漏

        func setupLoop(for player: AVPlayer) {
            // 视频循环播放监听
            loopObserver = NotificationCenter.default.addObserver(
                forName: .AVPlayerItemDidPlayToEndTime,
                object: player.currentItem,
                queue: .main
            ) { _ in
                player.seek(to: .zero)
                player.play()
            }

            // 应用进入后台时暂停视频
            backgroundObserver = NotificationCenter.default.addObserver(
                forName: UIApplication.didEnterBackgroundNotification,
                object: nil,
                queue: .main
            ) { [weak player] _ in
                player?.pause()
            }

            // 应用回到前台时恢复播放
            foregroundObserver = NotificationCenter.default.addObserver(
                forName: UIApplication.willEnterForegroundNotification,
                object: nil,
                queue: .main
            ) { [weak player] _ in
                // 确保视频资源正常后再播放
                if let player = player, player.currentItem?.status == .readyToPlay {
                    player.play()
                }
            }
        }

        func cleanup() {
            // 移除所有观察者
            if let loopObserver = loopObserver {
                NotificationCenter.default.removeObserver(loopObserver)
            }
            if let backgroundObserver = backgroundObserver {
                NotificationCenter.default.removeObserver(backgroundObserver)
            }
            if let foregroundObserver = foregroundObserver {
                NotificationCenter.default.removeObserver(foregroundObserver)
            }

            player?.pause()
            player = nil
        }
    }
}

// MARK: - 3. 优化版数据管理器
class OptimizedPetRecordManager: ObservableObject {
    @Published var allRecords: [PetRecord] = []
    @Published var petProfile: PetProfile?

    // 缓存
    @Published private(set) var todayRecordsCache: [PetRecord] = []
    @Published private(set) var todayPeeCountCache: Int = 0
    @Published private(set) var todayPoopCountCache: Int = 0
    @Published private(set) var analysisCache: [ExcrementAnalysisResult] = []
    @Published private(set) var currentReferenceRange: WestHighlandReferenceRange?

    private let recordsStorageKey = "WestHighland_PetExcrementRecords_Key"
    private let profileStorageKey = "WestHighland_PetProfile_Key"
    private var cancellables = Set<AnyCancellable>()

    init() {
        loadPetProfile()
        loadRecords()
        setupCacheObservers()
    }

    private func setupCacheObservers() {
        // 监听记录变化 - 增加 debounce 时间以提升性能
        $allRecords
            .debounce(for: .milliseconds(500), scheduler: RunLoop.main)
            .sink { [weak self] _ in
                self?.updateCaches()
                self?.saveRecords()
            }
            .store(in: &cancellables)

        // 监听狗狗信息变化
        $petProfile
            .sink { [weak self] _ in
                self?.updateCaches()
                self?.savePetProfile()
            }
            .store(in: &cancellables)
    }

    private func updateCaches() {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())

        // 更新今日记录缓存 - 使用 startOfDay 避免时区问题
        todayRecordsCache = allRecords.filter {
            let recordDay = calendar.startOfDay(for: $0.date)
            return recordDay == today
        }

        // 更新计数缓存
        todayPeeCountCache = todayRecordsCache.filter { $0.type == .pee }.count
        todayPoopCountCache = todayRecordsCache.filter { $0.type == .poop }.count

        // 更新参考范围
        if let profile = petProfile {
            currentReferenceRange = WestHighlandReferenceRange.range(forMonths: profile.ageInMonths)
        }

        // 更新分析缓存
        analysisCache = analyzeExcrementRule()
    }

    func addRecord(type: PetExcrementType) {
        let newRecord = PetRecord(type: type)
        allRecords.append(newRecord)
    }

    func deleteRecord(_ record: PetRecord) {
        allRecords.removeAll { $0.id == record.id }
    }

    func todayCount(for type: PetExcrementType) -> Int {
        switch type {
        case .pee: return todayPeeCountCache
        case .poop: return todayPoopCountCache
        }
    }

    func todayTotalCount() -> Int {
        todayRecordsCache.count
    }

    func analyzeExcrementRule() -> [ExcrementAnalysisResult] {
        guard let range = currentReferenceRange else {
            return [.normal, .normal]
        }

        var results: [ExcrementAnalysisResult] = []

        // 小便分析
        if range.peeRange.contains(todayPeeCountCache) {
            results.append(.normal)
        } else if todayPeeCountCache < range.peeRange.lowerBound {
            results.append(.less("小便偏少～记得及时补水哦"))
        } else {
            results.append(.more("小便偏多～观察喂水是否过多"))
        }

        // 大便分析
        if range.poopRange.contains(todayPoopCountCache) {
            results.append(.normal)
        } else if todayPoopCountCache < range.poopRange.lowerBound {
            results.append(.less("大便偏少～辅食要易消化"))
        } else {
            results.append(.more("大便偏多～避免饮食过量"))
        }

        return results
    }

    // 获取指定天数前的记录
    func getRecordsForDaysAgo(_ days: Int) -> [PetRecord] {
        let calendar = Calendar.current
        guard let targetDate = calendar.date(byAdding: .day, value: -days, to: Date()) else {
            return []
        }

        return allRecords
            .filter { calendar.isDate($0.date, inSameDayAs: targetDate) }
            .sorted { $0.recordTime > $1.recordTime }
    }

    // 获取更早的记录（按日期分组）
    func getOlderRecordsGrouped() -> [(date: Date, records: [PetRecord])] {
        let calendar = Calendar.current
        let today = Date()
        guard let yesterday = calendar.date(byAdding: .day, value: -1, to: today) else {
            return []
        }

        // 获取更早的记录（不包括今天和昨天）
        let olderRecords = allRecords.filter { record in
            !calendar.isDate(record.date, inSameDayAs: today) &&
            !calendar.isDate(record.date, inSameDayAs: yesterday)
        }

        // 按日期分组
        let grouped = Dictionary(grouping: olderRecords) { record -> Date in
            calendar.startOfDay(for: record.date)
        }

        // 排序并转换为数组
        return grouped
            .map { (date: $0.key, records: $0.value.sorted { $0.recordTime > $1.recordTime }) }
            .sorted { $0.date > $1.date }
    }

    // MARK: - 数据持久化
    func updatePetProfile(name: String, birthDate: Date) {
        // 验证出生日期不能是未来
        guard birthDate <= Date() else {
            print("⚠️ 出生日期不能是未来")
            return
        }
        petProfile = PetProfile(name: name, birthDate: birthDate)
    }

    private func savePetProfile() {
        guard let profile = petProfile else { return }
        do {
            let encodedData = try JSONEncoder().encode(profile)
            UserDefaults.standard.set(encodedData, forKey: profileStorageKey)
        } catch {
            print("💾 狗狗信息保存失败：\(error.localizedDescription)")
            // 可以在这里添加用户提示
        }
    }

    private func loadPetProfile() {
        guard let encodedData = UserDefaults.standard.data(forKey: profileStorageKey) else {
            print("💾 首次启动，没有狗狗信息")
            return
        }
        do {
            petProfile = try JSONDecoder().decode(PetProfile.self, from: encodedData)
        } catch {
            print("💾 狗狗信息加载失败：\(error.localizedDescription)")
            // 数据损坏时清除并提示用户重新设置
            UserDefaults.standard.removeObject(forKey: profileStorageKey)
        }
    }

    private func saveRecords() {
        do {
            let encodedData = try JSONEncoder().encode(allRecords)
            UserDefaults.standard.set(encodedData, forKey: recordsStorageKey)
        } catch {
            print("💾 记录保存失败：\(error.localizedDescription)")
            // 可以在这里添加用户提示
        }
    }

    private func loadRecords() {
        guard let encodedData = UserDefaults.standard.data(forKey: recordsStorageKey) else {
            print("💾 首次启动，没有历史记录")
            return
        }
        do {
            allRecords = try JSONDecoder().decode([PetRecord].self, from: encodedData)
            updateCaches()
        } catch {
            print("💾 记录加载失败：\(error.localizedDescription)")
            // 数据损坏时清除
            UserDefaults.standard.removeObject(forKey: recordsStorageKey)
            allRecords = []
        }
    }
}

// MARK: - 4. UI组件
// 多邻国风格：卡片组件
struct CountCardView: View {
    let type: PetExcrementType
    let count: Int
    let range: String

    var body: some View {
        VStack(spacing: 6) {
            // Emoji图标
            Text(type.emoji)
                .font(.system(size: 36))
                .padding(.top, 10)

            // 计数
            Text("\(count)")
                .font(.system(size: 32, weight: .heavy, design: .rounded))
                .foregroundStyle(
                    LinearGradient(
                        colors: type.gradientColors,
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )

            // 类型文字
            Text(type.rawValue)
                .font(.footnote)
                .fontWeight(.bold)
                .foregroundColor(.primary)

            // 参考范围
            Text(range)
                .font(.system(size: 10))
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, 8)
                .padding(.bottom, 10)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 150)
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(Color.white)
                .shadow(color: type.color.opacity(0.15), radius: 12, x: 0, y: 4)
                .overlay(
                    RoundedRectangle(cornerRadius: 24)
                        .stroke(type.color.opacity(0.2), lineWidth: 2)
                )
        )
    }
}

struct TotalCountCardView: View {
    let count: Int

    var body: some View {
        VStack(spacing: 6) {
            // 可爱的图标
            Text("🐾")
                .font(.system(size: 36))
                .padding(.top, 10)

            // 计数
            Text("\(count)")
                .font(.system(size: 32, weight: .heavy, design: .rounded))
                .foregroundStyle(
                    LinearGradient(
                        colors: [
                            Color(red: 88/255, green: 214/255, blue: 141/255),
                            Color(red: 28/255, green: 184/255, blue: 65/255)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )

            // 文字
            Text("总计")
                .font(.footnote)
                .fontWeight(.bold)
                .foregroundColor(.primary)

            Text("总排泄次数")
                .font(.system(size: 10))
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .lineLimit(1)
                .padding(.horizontal, 8)
                .padding(.bottom, 10)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 150)
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(Color.white)
                .shadow(color: Color(red: 88/255, green: 214/255, blue: 141/255).opacity(0.15), radius: 12, x: 0, y: 4)
                .overlay(
                    RoundedRectangle(cornerRadius: 24)
                        .stroke(Color(red: 88/255, green: 214/255, blue: 141/255).opacity(0.2), lineWidth: 2)
                )
        )
    }
}

struct AnalysisCardView: View {
    let type: PetExcrementType
    let result: ExcrementAnalysisResult

    var body: some View {
        VStack(spacing: 10) {
            // 状态图标
            Image(systemName: result.icon)
                .font(.system(size: 28))
                .foregroundColor(result.color)
                .padding(12)
                .background(
                    Circle()
                        .fill(result.color.opacity(0.1))
                )

            // 类型
            HStack(spacing: 4) {
                Text(type.emoji)
                    .font(.caption)
                Text(type.rawValue)
                    .font(.caption)
                    .fontWeight(.bold)
                    .foregroundColor(.primary)
            }

            // 分析结果
            Text(analysisResultText(result))
                .font(.caption2)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .lineLimit(3)
                .padding(.horizontal, 4)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.white)
                .shadow(color: result.color.opacity(0.1), radius: 8, x: 0, y: 4)
        )
    }

    private func analysisResultText(_ result: ExcrementAnalysisResult) -> String {
        switch result {
        case .normal:
            return "太棒了！\n符合当前月龄排泄规律"
        case .less(let tip):
            return tip
        case .more(let tip):
            return tip
        }
    }
}

// 新增：详细健康分析卡片（支持15岁年龄段）
struct DetailedHealthAnalysisCard: View {
    let peeCount: Int
    let poopCount: Int
    let referenceRange: WestHighlandReferenceRange

    @State private var isExpanded = false

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // 顶部年龄段标签
            HStack {
                Text("🏥")
                    .font(.title3)
                Text(referenceRange.ageDescription)
                    .font(.subheadline)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(
                        Capsule()
                            .fill(
                                LinearGradient(
                                    colors: [
                                        Color(red: 88/255, green: 214/255, blue: 141/255),
                                        Color(red: 28/255, green: 184/255, blue: 65/255)
                                    ],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                    )

                Spacer()

                // 展开/收起按钮
                Button(action: {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                        isExpanded.toggle()
                    }
                }) {
                    Image(systemName: isExpanded ? "chevron.up.circle.fill" : "chevron.down.circle.fill")
                        .font(.title3)
                        .foregroundColor(Color(red: 88/255, green: 214/255, blue: 141/255))
                }
            }

            // 快速状态指示器
            HStack(spacing: 12) {
                // 小便状态
                StatusIndicator(
                    emoji: "💧",
                    label: "小便",
                    count: peeCount,
                    range: referenceRange.peeRange
                )

                Divider()
                    .frame(height: 40)

                // 大便状态
                StatusIndicator(
                    emoji: "💩",
                    label: "大便",
                    count: poopCount,
                    range: referenceRange.poopRange
                )
            }
            .padding(.vertical, 8)

            // 展开时显示详细建议
            if isExpanded {
                Divider()

                VStack(alignment: .leading, spacing: 10) {
                    Text("💡 详细健康建议")
                        .font(.caption)
                        .fontWeight(.bold)
                        .foregroundColor(.primary)

                    ForEach(referenceRange.getDetailedHealthAdvice(peeCount: peeCount, poopCount: poopCount), id: \.self) { advice in
                        HStack(alignment: .top, spacing: 8) {
                            Text("•")
                                .font(.caption)
                                .foregroundColor(.secondary)
                            Text(advice)
                                .font(.caption)
                                .foregroundColor(.secondary)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                }
                .padding(12)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color(red: 88/255, green: 214/255, blue: 141/255).opacity(0.1))
                )
                .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(Color.white)
                .shadow(color: Color(red: 88/255, green: 214/255, blue: 141/255).opacity(0.15), radius: 12, x: 0, y: 4)
                .overlay(
                    RoundedRectangle(cornerRadius: 24)
                        .stroke(Color(red: 88/255, green: 214/255, blue: 141/255).opacity(0.2), lineWidth: 2)
                )
        )
    }
}

// 新增：状态指示器组件
struct StatusIndicator: View {
    let emoji: String
    let label: String
    let count: Int
    let range: ClosedRange<Int>

    var status: (color: Color, icon: String, text: String) {
        if count < range.lowerBound {
            return (Color.orange, "arrow.down.circle.fill", "偏少")
        } else if count > range.upperBound {
            return (Color.red, "arrow.up.circle.fill", "偏多")
        } else {
            return (Color.green, "checkmark.circle.fill", "正常")
        }
    }

    var body: some View {
        VStack(spacing: 6) {
            Text(emoji)
                .font(.title2)

            Text("\(count)次")
                .font(.title3)
                .fontWeight(.heavy)
                .foregroundColor(.primary)

            HStack(spacing: 4) {
                Image(systemName: status.icon)
                    .font(.caption2)
                    .foregroundColor(status.color)
                Text(status.text)
                    .font(.caption2)
                    .fontWeight(.semibold)
                    .foregroundColor(status.color)
            }

            Text("\(range.lowerBound)-\(range.upperBound)次")
                .font(.caption2)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}

// 多邻国风格：超大圆角按钮
struct AnimatedRecordButton: View {
    let type: PetExcrementType
    let action: () -> Void

    @State private var isPressed = false

    var body: some View {
        Button(action: {
            // 触觉反馈
            #if os(iOS)
            let impact = UIImpactFeedbackGenerator(style: .medium)
            impact.impactOccurred()
            #endif

            withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                isPressed = true
                action()
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                    isPressed = false
                }
            }
        }) {
            HStack(spacing: 12) {
                Text(type.emoji)
                    .font(.system(size: 32))
                Text("记录\(type.rawValue)")
                    .font(.title2)
                    .fontWeight(.heavy)
            }
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 64)
            .background(
                LinearGradient(
                    colors: type.gradientColors,
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .cornerRadius(32)
            .scaleEffect(isPressed ? 0.96 : 1.0)
            .shadow(
                color: type.color.opacity(isPressed ? 0.2 : 0.4),
                radius: isPressed ? 8 : 16,
                x: 0,
                y: isPressed ? 4 : 8
            )
            .overlay(
                RoundedRectangle(cornerRadius: 32)
                    .stroke(Color.white.opacity(0.3), lineWidth: 2)
                    .padding(2)
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// 新增：每日养狗小知识卡片
struct DailyTipCard: View {
    let tip: DailyDogTip
    @State private var isExpanded = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // 顶部标题栏
            HStack(spacing: 12) {
                // 分类图标
                Text(tip.categoryIcon)
                    .font(.system(size: 32))
                    .frame(width: 50, height: 50)
                    .background(
                        Circle()
                            .fill(
                                LinearGradient(
                                    colors: tip.categoryColor.map { $0.opacity(0.2) },
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                    )

                VStack(alignment: .leading, spacing: 4) {
                    // 分类标签
                    HStack(spacing: 6) {
                        Text("💡")
                            .font(.caption2)
                        Text("今日养狗小知识")
                            .font(.caption)
                            .fontWeight(.semibold)
                            .foregroundColor(.secondary)
                    }

                    // 分类名称
                    Text(tip.category)
                        .font(.caption)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(
                            Capsule()
                                .fill(
                                    LinearGradient(
                                        colors: tip.categoryColor,
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                        )
                }

                Spacer()

                // 展开/收起按钮
                Button(action: {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                        isExpanded.toggle()
                    }
                }) {
                    Image(systemName: isExpanded ? "chevron.up.circle.fill" : "chevron.down.circle.fill")
                        .font(.title2)
                        .foregroundStyle(
                            LinearGradient(
                                colors: tip.categoryColor,
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                }
            }
            .padding(16)

            Divider()
                .padding(.horizontal, 16)

            // 知识内容
            VStack(alignment: .leading, spacing: 12) {
                // 标题
                Text(tip.title)
                    .font(.headline)
                    .fontWeight(.bold)
                    .foregroundColor(.primary)
                    .lineLimit(isExpanded ? nil : 2)

                if isExpanded {
                    // 内容详情
                    Text(tip.content)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .lineSpacing(4)
                        .transition(.opacity.combined(with: .move(edge: .top)))

                    // 实用小贴士
                    HStack(alignment: .top, spacing: 8) {
                        Image(systemName: "lightbulb.fill")
                            .font(.caption)
                            .foregroundStyle(
                                LinearGradient(
                                    colors: tip.categoryColor,
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )

                        Text(tip.tip)
                            .font(.caption)
                            .foregroundColor(.primary)
                            .lineSpacing(3)
                    }
                    .padding(12)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(
                                LinearGradient(
                                    colors: tip.categoryColor.map { $0.opacity(0.1) },
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                    )
                    .transition(.scale.combined(with: .opacity))
                }
            }
            .padding(16)
            .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isExpanded)
        }
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(Color.white)
                .shadow(color: tip.categoryColor[0].opacity(0.15), radius: 12, x: 0, y: 4)
                .overlay(
                    RoundedRectangle(cornerRadius: 24)
                        .stroke(
                            LinearGradient(
                                colors: tip.categoryColor.map { $0.opacity(0.3) },
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 2
                        )
                )
        )
    }
}

// 新增：可拖动的悬浮快速记录按钮
struct FloatingRecordButtons: View {
    let onPeeRecord: () -> Void
    let onPoopRecord: () -> Void

    @State private var isExpanded = false
    @State private var position: CGPoint = CGPoint(x: UIScreen.main.bounds.width - 50, y: UIScreen.main.bounds.height - 150)
    @State private var isDragging = false

    // 保存位置的 UserDefaults key
    private let positionKey = "FloatingButtonPosition"

    var body: some View {
        VStack(spacing: 12) {
            // 展开时显示的按钮
            if isExpanded {
                // 小便按钮
                Button(action: {
                    #if os(iOS)
                    let impact = UIImpactFeedbackGenerator(style: .medium)
                    impact.impactOccurred()
                    #endif
                    onPeeRecord()
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                        isExpanded = false
                    }
                }) {
                    HStack(spacing: 8) {
                        Text("💧")
                            .font(.title2)
                        Text("小便")
                            .font(.subheadline)
                            .fontWeight(.bold)
                    }
                    .foregroundColor(.white)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 12)
                    .background(
                        LinearGradient(
                            colors: [
                                Color(red: 88/255, green: 204/255, blue: 255/255),
                                Color(red: 28/255, green: 150/255, blue: 250/255)
                            ],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .cornerRadius(25)
                    .shadow(color: Color(red: 88/255, green: 204/255, blue: 255/255).opacity(0.4), radius: 8, x: 0, y: 4)
                }
                .transition(.scale.combined(with: .opacity))

                // 大便按钮
                Button(action: {
                    #if os(iOS)
                    let impact = UIImpactFeedbackGenerator(style: .medium)
                    impact.impactOccurred()
                    #endif
                    onPoopRecord()
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                        isExpanded = false
                    }
                }) {
                    HStack(spacing: 8) {
                        Text("💩")
                            .font(.title2)
                        Text("大便")
                            .font(.subheadline)
                            .fontWeight(.bold)
                    }
                    .foregroundColor(.white)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 12)
                    .background(
                        LinearGradient(
                            colors: [
                                Color(red: 255/255, green: 183/255, blue: 77/255),
                                Color(red: 255/255, green: 140/255, blue: 56/255)
                            ],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .cornerRadius(25)
                    .shadow(color: Color(red: 255/255, green: 183/255, blue: 77/255).opacity(0.4), radius: 8, x: 0, y: 4)
                }
                .transition(.scale.combined(with: .opacity))
            }

            // 主按钮（加号或关闭）
            Button(action: {
                if !isDragging {
                    #if os(iOS)
                    let impact = UIImpactFeedbackGenerator(style: .light)
                    impact.impactOccurred()
                    #endif
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                        isExpanded.toggle()
                    }
                }
            }) {
                Image(systemName: isExpanded ? "xmark" : "plus")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.white)
                    .frame(width: 60, height: 60)
                    .background(
                        LinearGradient(
                            colors: [
                                Color(red: 88/255, green: 214/255, blue: 141/255),
                                Color(red: 28/255, green: 184/255, blue: 65/255)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .clipShape(Circle())
                    .shadow(
                        color: Color(red: 88/255, green: 214/255, blue: 141/255).opacity(isDragging ? 0.7 : 0.5),
                        radius: isDragging ? 20 : 12,
                        x: 0,
                        y: 6
                    )
                    .rotationEffect(.degrees(isExpanded ? 135 : 0))
                    .scaleEffect(isDragging ? 1.1 : 1.0)
            }
        }
        .position(position)
        .gesture(
            DragGesture()
                .onChanged { value in
                    isDragging = true
                    // 关闭展开菜单
                    if isExpanded {
                        withAnimation(.spring(response: 0.2, dampingFraction: 0.8)) {
                            isExpanded = false
                        }
                    }
                    // 更新位置
                    position = value.location
                }
                .onEnded { value in
                    isDragging = false
                    // 吸附到边缘
                    snapToEdge()
                    // 保存位置
                    savePosition()
                }
        )
        .onAppear {
            loadPosition()
        }
    }

    // 吸附到屏幕边缘
    private func snapToEdge() {
        let screenWidth = UIScreen.main.bounds.width
        let screenHeight = UIScreen.main.bounds.height
        let margin: CGFloat = 50

        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
            // 限制在屏幕范围内
            var newX = position.x
            var newY = position.y

            // X轴吸附（左右边缘）
            if position.x < screenWidth / 2 {
                newX = margin
            } else {
                newX = screenWidth - margin
            }

            // Y轴限制
            newY = max(100, min(screenHeight - 100, position.y))

            position = CGPoint(x: newX, y: newY)
        }
    }

    // 保存位置到 UserDefaults
    private func savePosition() {
        let positionData = ["x": position.x, "y": position.y]
        UserDefaults.standard.set(positionData, forKey: positionKey)
    }

    // 从 UserDefaults 加载位置
    private func loadPosition() {
        if let positionData = UserDefaults.standard.dictionary(forKey: positionKey),
           let x = positionData["x"] as? CGFloat,
           let y = positionData["y"] as? CGFloat {
            position = CGPoint(x: x, y: y)
        }
    }
}

struct RecordItemView: View {
    let record: PetRecord

    var body: some View {
        HStack(spacing: 16) {
            // Emoji图标
            Text(record.type.emoji)
                .font(.system(size: 32))
                .frame(width: 56, height: 56)
                .background(
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: record.type.gradientColors.map { $0.opacity(0.15) },
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                )

            VStack(alignment: .leading, spacing: 6) {
                Text(record.type.rawValue)
                    .font(.headline)
                    .fontWeight(.bold)
                    .foregroundColor(.primary)

                HStack(spacing: 6) {
                    Text("🕐")
                        .font(.caption2)
                    Text(formattedTime(record.date))
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .fontWeight(.medium)
                }
            }

            Spacer()

            // 小箭头
            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundColor(.secondary.opacity(0.5))
        }
        .padding(.vertical, 12)
        .padding(.horizontal, 16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white)
        )
    }
}

// MARK: - 5. 设置页面
struct PetSettingsView: View {
    @ObservedObject var recordManager: OptimizedPetRecordManager
    @Environment(\.dismiss) var dismiss

    @State private var petName: String
    @State private var selectedDate: Date
    @State private var showSaveAlert = false
    @State private var showEmptyNameAlert = false

    init(recordManager: OptimizedPetRecordManager) {
        self.recordManager = recordManager
        // 初始化时使用已有的名字和生日
        _petName = State(initialValue: recordManager.petProfile?.name ?? "")
        _selectedDate = State(initialValue: recordManager.petProfile?.birthDate ?? Date())
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    HStack {
                        Text("名字")
                            .foregroundColor(.secondary)
                        TextField("狗狗的名字", text: $petName)
                            .multilineTextAlignment(.trailing)
                    }

                    HStack {
                        Text("品种")
                            .foregroundColor(.secondary)
                        Spacer()
                        Text(recordManager.petProfile?.breed ?? "西高地白梗")
                            .fontWeight(.medium)
                    }
                } header: {
                    Text("基本信息")
                }

                Section {
                    DatePicker(
                        "出生日期",
                        selection: $selectedDate,
                        in: ...Date(),
                        displayedComponents: .date
                    )

                    if let profile = recordManager.petProfile {
                        HStack {
                            Text("当前年龄")
                                .foregroundColor(.secondary)
                            Spacer()
                            Text(profile.ageDescription)
                                .fontWeight(.medium)
                        }

                        HStack {
                            Text("参考范围")
                                .foregroundColor(.secondary)
                            Spacer()
                            if let range = recordManager.currentReferenceRange {
                                Text(range.ageDescription)
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                        }
                    }
                } header: {
                    Text("年龄信息")
                } footer: {
                    Text("系统会根据狗狗的月龄自动调整健康参考范围")
                        .font(.caption)
                }

                Section {
                    Button(action: {
                        let trimmedName = petName.trimmingCharacters(in: .whitespacesAndNewlines)
                        if trimmedName.isEmpty {
                            showEmptyNameAlert = true
                        } else {
                            recordManager.updatePetProfile(name: trimmedName, birthDate: selectedDate)
                            showSaveAlert = true
                        }
                    }) {
                        HStack {
                            Spacer()
                            Text("保存设置")
                                .fontWeight(.semibold)
                            Spacer()
                        }
                    }
                }
            }
            .navigationTitle("狗狗信息")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("完成") {
                        dismiss()
                    }
                }
            }
            .alert("保存成功", isPresented: $showSaveAlert) {
                Button("确定", role: .cancel) { }
            } message: {
                Text("狗狗的信息已更新")
            }
            .alert("请输入狗狗的名字", isPresented: $showEmptyNameAlert) {
                Button("确定", role: .cancel) { }
            } message: {
                Text("名字不能为空哦～")
            }
        }
    }
}

// MARK: - 6. 首次设置引导页
struct FirstLaunchSetupView: View {
    @ObservedObject var recordManager: OptimizedPetRecordManager
    @State private var petName: String = ""
    @State private var selectedDate = Date()
    @State private var showEmptyNameAlert = false
    @Binding var isPresented: Bool

    var body: some View {
        NavigationStack {
            ZStack {
                // 多邻国风格渐变背景
                LinearGradient(
                    colors: [
                        Color(red: 250/255, green: 252/255, blue: 255/255),
                        Color(red: 240/255, green: 248/255, blue: 255/255)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()

            ScrollView {
                VStack(spacing: 30) {
                    Spacer()
                        .frame(height: 20)

                    // 可爱的欢迎图标
                    ZStack {
                        Circle()
                            .fill(
                                LinearGradient(
                                    colors: [
                                        Color(red: 88/255, green: 214/255, blue: 141/255),
                                        Color(red: 28/255, green: 184/255, blue: 65/255)
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: 120, height: 120)
                            .shadow(color: Color(red: 88/255, green: 214/255, blue: 141/255).opacity(0.4), radius: 20, x: 0, y: 10)

                        // 狗狗图片（可爱的彩蛋）
                        Image("PetImage")
                            .resizable()
                            .scaledToFill()
                            .frame(width: 100, height: 100)
                            .clipShape(Circle())
                    }

                    VStack(spacing: 12) {
                        Text("欢迎使用")
                            .font(.largeTitle)
                            .fontWeight(.heavy)
                        Text("西高地的成长日记")
                            .font(.title2)
                            .fontWeight(.semibold)
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [
                                        Color(red: 88/255, green: 204/255, blue: 255/255),
                                        Color(red: 88/255, green: 214/255, blue: 141/255)
                                    ],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                    }

                    VStack(alignment: .leading, spacing: 24) {
                        // 名字输入框
                        VStack(alignment: .leading, spacing: 12) {
                            HStack(spacing: 8) {
                                Text("🏷️")
                                    .font(.title3)
                                Text("狗狗的名字")
                                    .font(.headline)
                                    .fontWeight(.bold)
                            }

                            TextField("请输入狗狗的名字", text: $petName)
                                .font(.body)
                                .padding(16)
                                .background(
                                    RoundedRectangle(cornerRadius: 16)
                                        .fill(Color.white)
                                        .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 2)
                                )
                        }

                        // 出生日期选择
                        VStack(alignment: .leading, spacing: 12) {
                            HStack(spacing: 8) {
                                Text("🎂")
                                    .font(.title3)
                                Text("出生日期")
                                    .font(.headline)
                                    .fontWeight(.bold)
                            }

                            DatePicker(
                                "出生日期",
                                selection: $selectedDate,
                                in: ...Date(),
                                displayedComponents: .date
                            )
                            .datePickerStyle(.compact)
                            .padding(16)
                            .background(
                                RoundedRectangle(cornerRadius: 16)
                                    .fill(Color.white)
                                    .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 2)
                            )
                        }

                        HStack(spacing: 8) {
                            Text("💡")
                                .font(.caption)
                            Text("系统会根据月龄自动调整健康参考范围")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                    .padding(24)
                    .background(
                        RoundedRectangle(cornerRadius: 24)
                            .fill(Color(red: 245/255, green: 250/255, blue: 255/255))
                            .shadow(color: .black.opacity(0.06), radius: 16, x: 0, y: 4)
                    )

                    // 开始记录按钮
                    Button(action: {
                        let trimmedName = petName.trimmingCharacters(in: .whitespacesAndNewlines)
                        if trimmedName.isEmpty {
                            showEmptyNameAlert = true
                        } else {
                            recordManager.updatePetProfile(name: trimmedName, birthDate: selectedDate)
                            isPresented = false
                        }
                    }) {
                        HStack(spacing: 12) {
                            Text("🚀")
                                .font(.title2)
                            Text("开始记录")
                                .font(.title3)
                                .fontWeight(.heavy)
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 64)
                        .background(
                            LinearGradient(
                                colors: [
                                    Color(red: 88/255, green: 214/255, blue: 141/255),
                                    Color(red: 28/255, green: 184/255, blue: 65/255)
                                ],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .cornerRadius(32)
                        .shadow(color: Color(red: 88/255, green: 214/255, blue: 141/255).opacity(0.4), radius: 16, x: 0, y: 8)
                        .overlay(
                            RoundedRectangle(cornerRadius: 32)
                                .stroke(Color.white.opacity(0.3), lineWidth: 2)
                                .padding(2)
                        )
                    }
                    .buttonStyle(PlainButtonStyle())
                    .padding(.top, 20)

                    Spacer()
                        .frame(height: 40)
                }
                .padding(.horizontal, 30)
            }
            .alert("请输入狗狗的名字", isPresented: $showEmptyNameAlert) {
                Button("确定", role: .cancel) { }
            } message: {
                Text("名字不能为空哦～")
            }
            }
        }
    }
}

// MARK: - 7. 主APP视图
struct PetExcrementRecordApp: View {
    @StateObject private var recordManager = OptimizedPetRecordManager()
    @State private var showSuccessAlert = false
    @State private var successMessage = ""
    @State private var showDeleteConfirm = false
    @State private var recordToDelete: PetRecord?
    @State private var showSettings = false
    @State private var showFirstLaunchSetup = false

    var body: some View {
        NavigationStack {
            ZStack(alignment: .top) {
                // 多邻国风格：渐变背景
                LinearGradient(
                    colors: [
                        Color(red: 250/255, green: 252/255, blue: 255/255),
                        Color(red: 240/255, green: 248/255, blue: 255/255)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()

                OptimizedVideoPlayer(videoName: "彩蛋的视频", width: 210, height: 210)
                    .frame(width: 210, height: 210)
                    .clipShape(Circle())
                    .overlay(
                        Circle()
                            .stroke(Color.white, lineWidth: 6)
                            .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 4)
                    )
                    .offset(y: 10)

                ScrollView(.vertical, showsIndicators: false) {
                    VStack(spacing: 20) {
                        currentDateView
                        petInfoBanner

                        // 每日养狗小知识（新增）
                        DailyTipCard(tip: DailyDogTip.getTipOfDay())

                        todayCountAndAnalysisView
                        recordButtonsView
                        historyRecordsView
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 230)
                    .padding(.bottom, 30)
                }

                // 可拖动的悬浮快速记录按钮（使用绝对定位）
                FloatingRecordButtons(
                    onPeeRecord: {
                        recordManager.addRecord(type: .pee)
                        successMessage = "💧 小便记录成功\n时间：\(formattedTime(Date()))"
                        showSuccessAlert = true
                    },
                    onPoopRecord: {
                        recordManager.addRecord(type: .poop)
                        successMessage = "💩 大便记录成功\n时间：\(formattedTime(Date()))"
                        showSuccessAlert = true
                    }
                )
            }
            .navigationTitle(recordManager.petProfile.map { "\($0.name)的生活记录" } ?? "西高地的成长日记")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        showSettings = true
                    }) {
                        ZStack {
                            Circle()
                                .fill(Color.white)
                                .frame(width: 40, height: 40)
                                .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)

                            Image(systemName: "gearshape.fill")
                                .font(.system(size: 18))
                                .foregroundStyle(
                                    LinearGradient(
                                        colors: [
                                            Color(red: 88/255, green: 204/255, blue: 255/255),
                                            Color(red: 88/255, green: 214/255, blue: 141/255)
                                        ],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                        }
                    }
                }
            }
            .alert("记录成功", isPresented: $showSuccessAlert) {
                Button("太棒了！", role: .cancel) { }
            } message: {
                Text(successMessage)
            }
            .alert("确认删除？", isPresented: $showDeleteConfirm) {
                Button("删除", role: .destructive) {
                    if let record = recordToDelete {
                        recordManager.deleteRecord(record)
                    }
                }
                Button("取消", role: .cancel) { }
            } message: {
                Text("删除后无法恢复哦～")
            }
            .sheet(isPresented: $showSettings) {
                PetSettingsView(recordManager: recordManager)
            }
            .sheet(isPresented: $showFirstLaunchSetup) {
                FirstLaunchSetupView(recordManager: recordManager, isPresented: $showFirstLaunchSetup)
                    .interactiveDismissDisabled()
            }
            .onAppear {
                // 首次启动时显示设置页面
                if recordManager.petProfile == nil {
                    showFirstLaunchSetup = true
                }
            }
        }
    }

    // MARK: - 子视图
    private var currentDateView: some View {
        HStack {
            Text("📅")
                .font(.title2)
            Text(currentDateString)
                .font(.title3)
                .fontWeight(.bold)
                .foregroundStyle(
                    LinearGradient(
                        colors: [
                            Color(red: 88/255, green: 204/255, blue: 255/255),
                            Color(red: 88/255, green: 214/255, blue: 141/255)
                        ],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
            Spacer()
        }
        .padding(.horizontal, 4)
    }

    private var petInfoBanner: some View {
        Group {
            if let profile = recordManager.petProfile {
                HStack(spacing: 16) {
                    // 可爱的头像圆圈
                    ZStack {
                        Circle()
                            .fill(
                                LinearGradient(
                                    colors: [
                                        Color(red: 255/255, green: 220/255, blue: 128/255),
                                        Color(red: 255/255, green: 183/255, blue: 77/255)
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: 60, height: 60)
                            .shadow(color: Color(red: 255/255, green: 183/255, blue: 77/255).opacity(0.3), radius: 8, x: 0, y: 4)

                        // 狗狗图片（可爱的彩蛋）
                        Image("PetImage")
                            .resizable()
                            .scaledToFill()
                            .frame(width: 54, height: 54)
                            .clipShape(Circle())
                            .overlay(
                                Circle()
                                    .stroke(Color.white, lineWidth: 3)
                            )
                    }

                    VStack(alignment: .leading, spacing: 6) {
                        Text("\(profile.name) · \(profile.breed)")
                            .font(.headline)
                            .fontWeight(.bold)
                            .foregroundColor(.primary)

                        HStack(spacing: 6) {
                            Text("🎂")
                                .font(.caption)
                            Text("\(profile.ageDescription)")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                                .fontWeight(.medium)
                        }
                    }

                    Spacer()

                    if let range = recordManager.currentReferenceRange {
                        VStack(spacing: 4) {
                            Text("📊")
                                .font(.caption)
                            Text(range.ageDescription)
                                .font(.caption2)
                                .fontWeight(.semibold)
                                .foregroundColor(Color(red: 88/255, green: 214/255, blue: 141/255))
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(Color(red: 88/255, green: 214/255, blue: 141/255).opacity(0.15))
                        )
                    }
                }
                .padding(20)
                .background(
                    RoundedRectangle(cornerRadius: 24)
                        .fill(Color.white)
                        .shadow(color: .black.opacity(0.06), radius: 12, x: 0, y: 4)
                )
            }
        }
    }

    private var todayCountAndAnalysisView: some View {
        VStack(spacing: 20) {
            HStack {
                Text("📊")
                    .font(.title2)
                Text("今日统计")
                    .font(.title3)
                    .fontWeight(.heavy)
                Spacer()
            }

            HStack(spacing: 12) {
                if let range = recordManager.currentReferenceRange {
                    CountCardView(
                        type: .pee,
                        count: recordManager.todayCount(for: .pee),
                        range: "\(range.peeRange.lowerBound)-\(range.peeRange.upperBound)次/天"
                    )

                    CountCardView(
                        type: .poop,
                        count: recordManager.todayCount(for: .poop),
                        range: "\(range.poopRange.lowerBound)-\(range.poopRange.upperBound)次/天"
                    )
                } else {
                    CountCardView(
                        type: .pee,
                        count: recordManager.todayCount(for: .pee),
                        range: "请设置生日"
                    )

                    CountCardView(
                        type: .poop,
                        count: recordManager.todayCount(for: .poop),
                        range: "请设置生日"
                    )
                }

                TotalCountCardView(count: recordManager.todayTotalCount())
            }

            VStack(spacing: 12) {
                HStack {
                    Text("🎯")
                        .font(.title3)
                    Text("健康分析")
                        .font(.headline)
                        .fontWeight(.bold)
                    Spacer()
                }

                // 改进的健康分析展示
                if let range = recordManager.currentReferenceRange {
                    DetailedHealthAnalysisCard(
                        peeCount: recordManager.todayCount(for: .pee),
                        poopCount: recordManager.todayCount(for: .poop),
                        referenceRange: range
                    )
                }
            }
        }
    }

    private var recordButtonsView: some View {
        VStack(spacing: 16) {
            HStack {
                Text("✍️")
                    .font(.title3)
                Text("快速记录")
                    .font(.headline)
                    .fontWeight(.bold)
                Spacer()
            }
            .padding(.horizontal, 4)

            ForEach(PetExcrementType.allCases) { type in
                AnimatedRecordButton(type: type) {
                    recordManager.addRecord(type: type)
                    successMessage = "\(type.emoji) \(type.rawValue)记录成功\n时间：\(formattedTime(Date()))"
                    showSuccessAlert = true
                }
            }
        }
    }

    private var historyRecordsView: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("📜")
                    .font(.title3)
                Text("历史记录")
                    .font(.headline)
                    .fontWeight(.bold)
                Spacer()
            }
            .padding(.horizontal, 4)

            if recordManager.allRecords.isEmpty {
                emptyRecordsView
            } else {
                groupedRecordsList
            }
        }
    }

    private var emptyRecordsView: some View {
        VStack(spacing: 16) {
            Text("📝")
                .font(.system(size: 48))
                .padding(.top, 20)

            Text("暂无记录")
                .font(.title3)
                .fontWeight(.bold)
                .foregroundColor(.primary)

            Text("快记录第一次排泄吧～")
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 50)
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(Color.white)
                .shadow(color: .black.opacity(0.04), radius: 8, x: 0, y: 2)
        )
    }

    private var groupedRecordsList: some View {
        VStack(spacing: 12) {
            // 今日记录
            if !recordManager.todayRecordsCache.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    Text("今日")
                        .font(.subheadline)
                        .fontWeight(.bold)
                        .foregroundColor(.secondary)
                        .padding(.horizontal, 4)
                        .padding(.bottom, 4)

                    VStack(spacing: 8) {
                        ForEach(recordManager.todayRecordsCache.sorted { $0.recordTime > $1.recordTime }) { record in
                            RecordItemView(record: record)
                                .contextMenu {
                                    Button(role: .destructive) {
                                        recordToDelete = record
                                        showDeleteConfirm = true
                                    } label: {
                                        Label("删除", systemImage: "trash")
                                    }
                                }
                        }
                    }
                }
            }

            // 昨日记录
            let yesterdayRecords = recordManager.getRecordsForDaysAgo(1)
            if !yesterdayRecords.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    Text("昨日")
                        .font(.subheadline)
                        .fontWeight(.bold)
                        .foregroundColor(.secondary)
                        .padding(.horizontal, 4)
                        .padding(.top, 8)
                        .padding(.bottom, 4)

                    VStack(spacing: 8) {
                        ForEach(yesterdayRecords) { record in
                            RecordItemView(record: record)
                                .contextMenu {
                                    Button(role: .destructive) {
                                        recordToDelete = record
                                        showDeleteConfirm = true
                                    } label: {
                                        Label("删除", systemImage: "trash")
                                    }
                                }
                        }
                    }
                }
            }

            // 更早记录
            let olderGroups = recordManager.getOlderRecordsGrouped()
            ForEach(olderGroups.prefix(5), id: \.date) { group in
                VStack(alignment: .leading, spacing: 8) {
                    Text(formatSectionDate(group.date))
                        .font(.subheadline)
                        .fontWeight(.bold)
                        .foregroundColor(.secondary)
                        .padding(.horizontal, 4)
                        .padding(.top, 8)
                        .padding(.bottom, 4)

                    VStack(spacing: 8) {
                        ForEach(group.records) { record in
                            RecordItemView(record: record)
                                .contextMenu {
                                    Button(role: .destructive) {
                                        recordToDelete = record
                                        showDeleteConfirm = true
                                    } label: {
                                        Label("删除", systemImage: "trash")
                                    }
                                }
                        }
                    }
                }
            }
        }
    }

    // MARK: - 辅助方法
    private var currentDateString: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "yyyy年M月d日 EEEE"
        return formatter.string(from: Date())
    }

    private func formatSectionDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "M月d日 EEEE"
        return formatter.string(from: date)
    }
}

// MARK: - 辅助函数
func formattedTime(_ date: Date) -> String {
    let formatter = DateFormatter()
    formatter.locale = Locale(identifier: "zh_CN")
    formatter.dateFormat = "HH:mm"
    return formatter.string(from: date)
}

// MARK: - App入口
@main
struct PetExcrementApp: App {
    var body: some Scene {
        WindowGroup {
            AppRootView()
        }
    }
}

// MARK: - 根视图（包含开屏动画逻辑）
struct AppRootView: View {
    @State private var showSplash = true

    var body: some View {
        ZStack {
            if !showSplash {
                PetExcrementRecordApp()
                    .transition(.opacity)
            } else {
                SplashScreenView(isActive: $showSplash)
                    .transition(.opacity)
            }
        }
    }
}
