////
////  AIActivityChatView.swift
////  layana-test
////
////  Created by layana Alhudaithi on 13/05/1447 AH.
////
//
//import SwiftUI
//import AVFoundation
//import EventKit
//
//// MARK: - Theme
//
//struct AIChatTheme {
//    static let bg = Color(.systemGroupedBackground)
//    static let bubbleUser = Color(red: 0.93, green: 0.92, blue: 0.99) // لون بنفسجي فاتح للمستخدم
//    static let bubbleBot = Color.white // أبيض للبوت
//    static let stroke = Color(red: 0.55, green: 0.49, blue: 0.96)
//    static let chipFill = Color(red: 0.93, green: 0.92, blue: 0.99)
//    static let accent = Color("Purple")
//    static let textUser = Color.primary // نص المستخدم
//    static let textBot = Color.primary // نص البوت
//}
//
//// MARK: - Models
//
//enum MessageSender {
//    case user
//    case bot
//}
//
//struct Message: Identifiable {
//    let id: UUID
//    let text: String
//    let sender: MessageSender
//    let timestamp: Date
//    let quickReplies: [String]
//
//    init(text: String, sender: MessageSender, quickReplies: [String] = []) {
//        self.id = UUID()
//        self.text = text
//        self.sender = sender
//        self.timestamp = Date()
//        self.quickReplies = quickReplies
//    }
//}
//
//typealias ChatMessage = Message
//
//extension Message {
//    var isUser: Bool {
//        return sender == .user
//    }
//}
//
//// MARK: - Main View
//
//struct AIActivityChatView: View {
//    @Environment(\.dismiss) var dismiss
//    @State private var messages: [ChatMessage] = []
//    @State private var currentStep = 0
//    @State private var userInputs: [String: String] = [:]
//    @State private var userMessage = ""
//    @State private var isProcessing = false
//    @State private var suggestedActivity: String?
//    @State private var showCalendarAlert = false
//    @State private var calendarAlertMessage = ""
//
//    let recommender = AIActivityRecommender()
//    let eventStore = EKEventStore()
//    
//    let questions = [
//        ("mood", "مرحباً! 👋\n\nكيف حالتك المزاجية اليوم؟", [
//            "سعيد 😊", "حزين 😔", "نشيط ⚡️", "هادئ 😌",
//            "متحمس 🤩", "متعب 😴", "مبدع 🎨"
//        ]),
//        ("time", "ممتاز! 👌\n\nكم عندك وقت فاضي؟", [
//            "قصير", "متوسط", "طويل"
//        ]),
//        ("budget", "تمام! 💰\n\nوش وضع الميزانية؟", [
//            "قليلة", "متوسطة", "عالية"
//        ]),
//        ("weather", "عظيم! ☀️\n\nكيف الطقس عندك اليوم؟", [
//            "مشمس ☀️", "ممطر 🌧️", "غائم ☁️", "حار 🔥", "بارد ❄️"
//        ]),
//        ("interest", "آخر سؤال! 🎯\n\nوش نوع النشاط اللي تفضله؟", [
//            "رياضية 🏃‍♂️", "قراءة 📚", "الفنية والإبداعية 🎨",
//            "الاجتماعية 👥", "الطهي 🍳", "الألعاب الإلكترونية 🎮", "الثقافية 🏛️"
//        ])
//    ]
//    
//    var body: some View {
//        VStack(spacing: 0) {
//            // شريط علوي
//            HStack {
//                Spacer()
//
//                Text("مساعد اقتراح الأنشطة 🤖")
//                    .font(.headline)
//
//                Spacer()
//
//                Button(action: resetChat) {
//                    Image(systemName: "arrow.clockwise")
//                        .font(.headline)
//                        .foregroundStyle(AIChatTheme.accent)
//                }
//            }
//            .padding(.horizontal, 16)
//            .padding(.vertical, 12)
//            .background(.ultraThinMaterial)
//            
//            Divider()
//            
//            // قائمة الرسائل
//            ScrollViewReader { proxy in
//                ScrollView {
//                    LazyVStack(spacing: 16) {
//                        ForEach(messages) { msg in
//                            VStack(spacing: 12) {
//                                AIMessageBubble(message: msg)
//                                    .id(msg.id)
//                                
//                                // Quick replies
//                                if !msg.quickReplies.isEmpty {
//                                    AIFlowWrap(msg.quickReplies) { title in
//                                        AIChipButton(title: title) {
//                                            handleQuickReply(title)
//                                        }
//                                    }
//                                    .padding(.horizontal, 16)
//                                }
//                            }
//                        }
//                        
//                        // مؤشر الكتابة
//                        if isProcessing {
//                            AITypingIndicator()
//                        }
//                    }
//                    .padding(.top, 8)
//                    .onChange(of: messages.count) { _, _ in
//                        scrollToBottom(proxy: proxy)
//                    }
//                    .onChange(of: isProcessing) { _, _ in
//                        scrollToBottom(proxy: proxy)
//                    }
//                }
//            }
//            
//            // شريط الإدخال
//            if suggestedActivity == nil {
//                AIInputBar(
//                    text: $userMessage,
//                    onSend: sendMessage,
//                    isDisabled: isProcessing
//                )
//                .padding(.horizontal, 12)
//                .padding(.vertical, 10)
//                .background(AIVisualEffectBG())
//            } else {
//                // أزرار الإجراءات بعد الاقتراح
//                HStack(spacing: 12) {
//                    Button(action: addToCalendar) {
//                        Label("أضفه في التقويم", systemImage: "calendar.badge.plus")
//                            .font(.headline)
//                            .foregroundStyle(.white)
//                            .frame(maxWidth: .infinity)
//                            .padding()
//                            .background(AIChatTheme.accent)
//                            .cornerRadius(12)
//                    }
//
//                    Button(action: resetChat) {
//                        Label("اقتراح آخر", systemImage: "arrow.clockwise")
//                            .font(.headline)
//                            .foregroundStyle(AIChatTheme.accent)
//                            .frame(maxWidth: .infinity)
//                            .padding()
//                            .background(AIChatTheme.accent.opacity(0.1))
//                            .cornerRadius(12)
//                    }
//                }
//                .padding()
//                .background(AIVisualEffectBG())
//            }
//        }
//        .background(AIChatTheme.bg.ignoresSafeArea())
//        .environment(\.layoutDirection, .rightToLeft)
//        .onAppear {
//            askNextQuestion()
//        }
//        .alert(calendarAlertMessage, isPresented: $showCalendarAlert) {
//            Button("حسناً", role: .cancel) {}
//        }
//    }
//    
//    // MARK: - Helper Functions
//    
//    func scrollToBottom(proxy: ScrollViewProxy) {
//        if let last = messages.last {
//            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
//                withAnimation(.easeOut(duration: 0.3)) {
//                    proxy.scrollTo(last.id, anchor: .bottom)
//                }
//            }
//        }
//    }
//    
//    func handleQuickReply(_ option: String) {
//        // استخراج النص النظيف (بدون الإيموجي)
//        let cleanText = option.components(separatedBy: .whitespaces).first ?? option
//        userMessage = cleanText
//        sendMessage()
//    }
//    
//    func sendMessage() {
//        let text = userMessage.trimmingCharacters(in: .whitespacesAndNewlines)
//        guard !text.isEmpty, !isProcessing else { return }
//        
//        messages.append(Message(text: text, sender: .user))
//        
//        let currentQuestion = questions[currentStep]
//        userInputs[currentQuestion.0] = text
//        
//        currentStep += 1
//        userMessage = ""
//        
//        // صوت الإرسال
//        AudioServicesPlaySystemSound(1001)
//        
//        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
//            if currentStep < questions.count {
//                askNextQuestion()
//            } else {
//                generateRecommendation()
//            }
//        }
//    }
//    
//    func askNextQuestion() {
//        let question = questions[currentStep]
//        messages.append(ChatMessage(
//            text: question.1,
//            sender: .bot,
//            quickReplies: question.2
//        ))
//
//        // صوت الاستقبال
//        AudioServicesPlaySystemSound(1001)
//    }
//    
//    func generateRecommendation() {
//        isProcessing = true
//
//        guard let mood = userInputs["mood"],
//              let time = userInputs["time"],
//              let budget = userInputs["budget"],
//              let weather = userInputs["weather"],
//              let interest = userInputs["interest"] else {
//            isProcessing = false
//            return
//        }
//
//        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
//            // الحصول على النشاط المقترح
//            let activity = recommender.recommendActivity(
//                arabicMood: mood,
//                arabicTime: time,
//                arabicBudget: budget,
//                arabicWeather: weather,
//                arabicInterest: interest
//            ) ?? self.getFallbackActivity(interest: interest)
//
//            suggestedActivity = activity
//
//            // تحليل الشخصية
//            let personalityAnalysis = self.analyzePersonality(
//                mood: mood,
//                time: time,
//                budget: budget,
//                weather: weather,
//                interest: interest
//            )
//
//            // الحصول على اقتراحات تفصيلية
//            let detailedSuggestions = self.getDetailedSuggestions(
//                activity: activity,
//                interest: interest,
//                mood: mood,
//                budget: budget
//            )
//
//            let responseText = """
//            🔮 تحليل شخصيتك:
//            \(personalityAnalysis)
//
//            ✨ اقتراحي المخصص لك:
//
//            📌 \(activity)
//
//            \(detailedSuggestions)
//
//            هذا النشاط يناسبك تماماً! جاهز تضيفه للتقويم؟ 📅
//            """
//
//            messages.append(Message(text: responseText, sender: .bot))
//            AudioServicesPlaySystemSound(1001)
//
//            isProcessing = false
//        }
//    }
//
//    func analyzePersonality(mood: String, time: String, budget: String, weather: String, interest: String) -> String {
//        var traits: [String] = []
//
//        // تحليل المزاج
//        let cleanMood = mood.components(separatedBy: .whitespaces).first?.lowercased() ?? mood.lowercased()
//        switch cleanMood {
//        case "سعيد", "سعيدة", "متحمس", "متحمسة", "نشيط", "نشيطة":
//            traits.append("أنت شخص إيجابي ومتفائل ✨")
//        case "مبدع", "مبدعة":
//            traits.append("لديك روح فنية وإبداعية 🎨")
//        case "هادئ", "هادئة", "مسترخي", "مسترخية":
//            traits.append("تحب الهدوء والسكينة 🧘")
//        case "متعب", "متعبة":
//            traits.append("تحتاج لنشاط يجدد طاقتك 💫")
//        default:
//            traits.append("شخصية مميزة ومتنوعة 🌟")
//        }
//
//        // تحليل الاهتمامات
//        let cleanInterest = interest.components(separatedBy: .whitespaces).first?.lowercased() ?? interest.lowercased()
//        switch cleanInterest {
//        case "رياضية", "رياضة":
//            traits.append("تهتم باللياقة والصحة 💪")
//        case "قراءة":
//            traits.append("محب للمعرفة والثقافة 📚")
//        case "الفنية", "فنية":
//            traits.append("تمتلك حس فني راقي 🎭")
//        case "الاجتماعية", "اجتماعية":
//            traits.append("تستمتع بالتواصل مع الآخرين 👥")
//        case "الطهي", "طهي":
//            traits.append("شغوف بفنون الطبخ 👨‍🍳")
//        case "gaming", "ألعاب", "الألعاب":
//            traits.append("تحب التحديات الذهنية 🎮")
//        case "الثقافية", "ثقافية":
//            traits.append("فضولي ومحب للاستكشاف 🌍")
//        default:
//            traits.append("لديك اهتمامات متنوعة")
//        }
//
//        return traits.joined(separator: "\n")
//    }
//
//    func getDetailedSuggestions(activity: String, interest: String, mood: String, budget: String) -> String {
//        let cleanInterest = interest.components(separatedBy: .whitespaces).first?.lowercased() ?? interest.lowercased()
//
//        switch cleanInterest {
//        case "قراءة":
//            return getBookSuggestions(mood: mood)
//        case "رياضية", "رياضة":
//            return getSportsSuggestions(activity: activity, mood: mood)
//        case "الفنية", "فنية":
//            return getArtSuggestions(activity: activity)
//        case "الاجتماعية", "اجتماعية":
//            return getSocialSuggestions(budget: budget)
//        case "الطهي", "طهي":
//            return getCookingSuggestions(mood: mood)
//        case "gaming", "ألعاب", "الألعاب":
//            return getGamingSuggestions(mood: mood)
//        case "الثقافية", "ثقافية":
//            return getCulturalSuggestions(budget: budget)
//        default:
//            return "💡 استمتع بوقتك واستفد من النشاط!"
//        }
//    }
//
//    func getBookSuggestions(mood: String) -> String {
//        let cleanMood = mood.components(separatedBy: .whitespaces).first?.lowercased() ?? mood.lowercased()
//
//        switch cleanMood {
//        case "سعيد", "سعيدة", "متحمس", "متحمسة":
//            return """
//            📚 كتب مقترحة:
//            • "السعادة الحقيقية" - مارتن سليجمان
//            • "قوة الآن" - إيكهارت تول
//            • "أنت قوة مذهلة" - جين سينسيرو
//            """
//        case "حزين", "حزينة":
//            return """
//            📚 كتب ملهمة:
//            • "الرجل الذي حسب زوجته قبعة" - أوليفر ساكس
//            • "الخيميائي" - باولو كويلو
//            • "لأنك الله" - علي بن جابر الفيفي
//            """
//        case "مبدع", "مبدعة":
//            return """
//            📚 كتب إبداعية:
//            • "فن اللامبالاة" - مارك مانسون
//            • "أكل، صلِّ، أحب" - إليزابيث جيلبرت
//            • "كيف تفكر كعالم" - آدم جرانت
//            """
//        case "هادئ", "هادئة":
//            return """
//            📚 كتب هادئة:
//            • "فن الحياة البسيطة" - شونميو ماساونو
//            • "الأمير الصغير" - أنطوان دو سانت
//            • "في قلبي أنثى عبرية" - خولة حمدي
//            """
//        default:
//            return """
//            📚 كتب منوعة:
//            • "العادات الذرية" - جيمس كلير
//            • "البدء من اللا شيء" - ريان هوليداي
//            • "ذكاء عاطفي" - دانيال جولمان
//            """
//        }
//    }
//
//    func getSportsSuggestions(activity: String, mood: String) -> String {
//        return """
//        🏃 أماكن مقترحة:
//        • حديقة الملك عبدالله (للمشي والجري)
//        • نوادي رياضية قريبة منك
//        • مسارات المشي في الحي
//
//        💡 نصيحة: ابدأ بتمارين إحماء بسيطة واحرص على شرب الماء!
//        """
//    }
//
//    func getArtSuggestions(activity: String) -> String {
//        return """
//        🎨 أدوات وأماكن:
//        • متاجر جرير أو اكسترا (أدوات الرسم)
//        • مراكز ثقافية وفنية بالحي
//        • يوتيوب: قنوات "رسامين عرب" و"فنون إبداعية"
//
//        💡 جرب تبدأ بمشروع صغير وبسيط!
//        """
//    }
//
//    func getSocialSuggestions(budget: String) -> String {
//        let cleanBudget = budget.lowercased()
//        if cleanBudget.contains("قليل") || cleanBudget.contains("قليلة") {
//            return """
//            👥 أفكار اجتماعية:
//            • لقاء مع الأصدقاء في البيت
//            • نزهة في حديقة عامة
//            • مباراة ودية في الحي
//            """
//        } else if cleanBudget.contains("عالي") || cleanBudget.contains("عالية") {
//            return """
//            👥 أفكار اجتماعية:
//            • مطعم فاخر مع الأصدقاء
//            • فعالية ثقافية أو معرض
//            • رحلة قصيرة لمدينة قريبة
//            """
//        } else {
//            return """
//            👥 أفكار اجتماعية:
//            • كافيه مريح للجلسات
//            • متحف أو مركز ثقافي
//            • نشاط رياضي جماعي
//            """
//        }
//    }
//
//    func getCookingSuggestions(mood: String) -> String {
//        return """
//        👨‍🍳 وصفات مقترحة:
//        • كيكة الشوكولاتة السريعة
//        • معكرونة كاربونارا
//        • سلطة الكينوا الصحية
//
//        📺 قنوات يوتيوب: "مطبخ رمضان"، "وصفات سهلة"
//        """
//    }
//
//    func getGamingSuggestions(mood: String) -> String {
//        let cleanMood = mood.components(separatedBy: .whitespaces).first?.lowercased() ?? mood.lowercased()
//
//        if cleanMood.contains("متحمس") || cleanMood.contains("نشيط") {
//            return """
//            🎮 ألعاب مقترحة:
//            • FC 24 أو eFootball (رياضية)
//            • Fortnite أو Apex Legends (أكشن)
//            • Rocket League (ممتعة وسريعة)
//            """
//        } else if cleanMood.contains("هادئ") || cleanMood.contains("مسترخي") {
//            return """
//            🎮 ألعاب هادئة:
//            • Stardew Valley (زراعة واسترخاء)
//            • Animal Crossing (حياة هادئة)
//            • Chess أو Sudoku (تركيز وهدوء)
//            """
//        } else {
//            return """
//            🎮 ألعاب متنوعة:
//            • Minecraft (إبداع وبناء)
//            • Among Us (اجتماعية وممتعة)
//            • The Sims (محاكاة حياة)
//            """
//        }
//    }
//
//    func getCulturalSuggestions(budget: String) -> String {
//        return """
//        🏛️ أماكن ثقافية:
//        • المتحف الوطني السعودي
//        • مكتبة الملك فهد الوطنية
//        • فعاليات موسم الرياض/جدة
//
//        📺 أفلام وثائقية: Netflix، Shahid، YouTube
//        """
//    }
//
//    func getFallbackActivity(interest: String) -> String {
//        // في حالة عدم وجود نشاط من ML، نعطي نشاط افتراضي
//        let cleanInterest = interest.components(separatedBy: .whitespaces).first?.lowercased() ?? interest.lowercased()
//
//        switch cleanInterest {
//        case "قراءة": return "قراءة كتاب ملهم"
//        case "رياضية", "رياضة": return "المشي في الحديقة"
//        case "الفنية", "فنية": return "الرسم بالألوان المائية"
//        case "الاجتماعية", "اجتماعية": return "لقاء مع الأصدقاء"
//        case "الطهي", "طهي": return "تجربة وصفة جديدة"
//        case "gaming", "ألعاب", "الألعاب": return "لعبة مسلية"
//        case "الثقافية", "ثقافية": return "مشاهدة فيلم وثائقي"
//        default: return "نشاط مناسب لك"
//        }
//    }
//    
//    func addToCalendar() {
//        guard let activity = suggestedActivity else { return }
//
//        if #available(iOS 17.0, *) {
//            // iOS 17+: استخدام الطريقة الجديدة
//            Task {
//                do {
//                    let granted = try await eventStore.requestFullAccessToEvents()
//                    if granted {
//                        await saveEventToCalendar(activity: activity)
//                    } else {
//                        await MainActor.run {
//                            calendarAlertMessage = "يرجى السماح بالوصول إلى التقويم من الإعدادات"
//                            showCalendarAlert = true
//                        }
//                    }
//                } catch {
//                    await MainActor.run {
//                        calendarAlertMessage = "حدث خطأ: \(error.localizedDescription)"
//                        showCalendarAlert = true
//                    }
//                }
//            }
//        } else {
//            // iOS 16 والأقدم: استخدام الطريقة القديمة
//            eventStore.requestAccess(to: .event) { granted, error in
//                DispatchQueue.main.async {
//                    if granted {
//                        Task {
//                            await self.saveEventToCalendar(activity: activity)
//                        }
//                    } else {
//                        self.calendarAlertMessage = error?.localizedDescription ?? "يرجى السماح بالوصول إلى التقويم من الإعدادات"
//                        self.showCalendarAlert = true
//                    }
//                }
//            }
//        }
//    }
//
//    func saveEventToCalendar(activity: String) async {
//        let event = EKEvent(eventStore: eventStore)
//        event.title = activity
//        event.startDate = Date().addingTimeInterval(3600) // بعد ساعة من الآن
//        event.endDate = Date().addingTimeInterval(5400) // مدة ساعة ونصف
//        event.calendar = eventStore.defaultCalendarForNewEvents
//        event.notes = """
//        النشاط المقترح من مساعد اقتراح الأنشطة 🤖
//
//        المزاج: \(userInputs["mood"] ?? "")
//        الوقت المتاح: \(userInputs["time"] ?? "")
//        الميزانية: \(userInputs["budget"] ?? "")
//        الطقس: \(userInputs["weather"] ?? "")
//        الاهتمام: \(userInputs["interest"] ?? "")
//        """
//
//        do {
//            try eventStore.save(event, span: .thisEvent)
//            await MainActor.run {
//                calendarAlertMessage = "✅ تم إضافة '\(activity)' للتقويم بنجاح!"
//                showCalendarAlert = true
//
//                // إضافة رسالة تأكيد في المحادثة
//                messages.append(ChatMessage(
//                    text: "تمام! ✨ تم إضافة النشاط للتقويم بنجاح 📅",
//                    sender: .bot
//                ))
//                AudioServicesPlaySystemSound(1001)
//            }
//        } catch {
//            await MainActor.run {
//                calendarAlertMessage = "❌ فشل حفظ الحدث: \(error.localizedDescription)"
//                showCalendarAlert = true
//            }
//        }
//    }
//
//    func resetChat() {
//        messages.removeAll()
//        userInputs.removeAll()
//        currentStep = 0
//        suggestedActivity = nil
//        askNextQuestion()
//    }
//}
//
//// MARK: - Message Bubble
//
//struct AIMessageBubble: View {
//    let message: ChatMessage
//    var isUser: Bool { message.isUser }
//    
//    var body: some View {
//        HStack(alignment: .bottom, spacing: 8) {
//            // رسائل المستخدم على اليمين، البوت على اليسار
//            if !isUser { Spacer(minLength: 36) }
//            
//            // أيقونة البوت على اليسار
//            if !isUser {
//                Text("🤖")
//                    .font(.title3)
//                    .frame(width: 28, height: 28)
//                    .padding(.bottom, 6)
//            }
//            
//            VStack(alignment: .trailing, spacing: 4) {
//                Text(message.text)
//                    .font(.body)
//                    .foregroundStyle(isUser ? AIChatTheme.textUser : AIChatTheme.textBot)
//                    .multilineTextAlignment(.trailing)
//                    .frame(maxWidth: .infinity, alignment: .trailing)
//                    .padding(.vertical, 10)
//                    .padding(.horizontal, 14)
//                    .background(isUser ? AIChatTheme.bubbleUser : AIChatTheme.bubbleBot)
//                    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
//                    .overlay(
//                        RoundedRectangle(cornerRadius: 18, style: .continuous)
//                            .stroke(AIChatTheme.stroke.opacity(isUser ? 0.3 : 0.55), lineWidth: 1)
//                    )
//                
//                Text(timeString(from: message.timestamp))
//                    .font(.caption2)
//                    .foregroundStyle(.secondary)
//                    .padding(.horizontal, 4)
//            }
//            .frame(maxWidth: .infinity, alignment: .trailing)
//            .padding(.horizontal, 16)
//            
//            if isUser { Spacer(minLength: 36) }
//        }
//    }
//    
//    private func timeString(from date: Date) -> String {
//        let formatter = DateFormatter()
//        formatter.timeStyle = .short
//        formatter.locale = Locale(identifier: "ar")
//        return formatter.string(from: date)
//    }
//}
//
//// MARK: - Typing Indicator
//
//struct AITypingIndicator: View {
//    @State private var numberOfDots = 1
//    @State private var timer: Timer?
//    
//    var body: some View {
//        HStack(alignment: .bottom, spacing: 8) {
//            Spacer(minLength: 36)
//            
//            Text("🤖")
//                .font(.title3)
//                .frame(width: 28, height: 28)
//                .padding(.bottom, 6)
//            
//            HStack(spacing: 4) {
//                ForEach(0..<3) { index in
//                    Circle()
//                        .fill(AIChatTheme.accent.opacity(index < numberOfDots ? 1 : 0.3))
//                        .frame(width: 8, height: 8)
//                }
//            }
//            .padding(.vertical, 12)
//            .padding(.horizontal, 16)
//            .background(AIChatTheme.bubbleBot)
//            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
//            .overlay(
//                RoundedRectangle(cornerRadius: 18, style: .continuous)
//                    .stroke(AIChatTheme.stroke.opacity(0.55), lineWidth: 1)
//            )
//            .onAppear {
//                startAnimation()
//            }
//            .onDisappear {
//                stopAnimation()
//            }
//            
//            Spacer(minLength: 0)
//        }
//        .frame(maxWidth: .infinity, alignment: .leading)
//        .padding(.horizontal, 16)
//    }
//    
//    private func startAnimation() {
//        timer?.invalidate()
//        timer = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { _ in
//            withAnimation {
//                numberOfDots = numberOfDots % 3 + 1
//            }
//        }
//    }
//    
//    private func stopAnimation() {
//        timer?.invalidate()
//        timer = nil
//    }
//}
//
//// MARK: - Input Bar
//
//struct AIInputBar: View {
//    @Binding var text: String
//    var onSend: () -> Void
//    var isDisabled: Bool
//    
//    var body: some View {
//        HStack(spacing: 10) {
//            Button(action: {
//                guard !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
//                onSend()
//            }) {
//                Image(systemName: "paperplane.circle.fill")
//                    .font(.system(size: 28, weight: .semibold))
//            }
//            .tint(text.isEmpty ? .gray : AIChatTheme.accent)
//            .disabled(isDisabled)
//            
//            TextField("اكتب إجابتك…", text: $text, axis: .vertical)
//                .textFieldStyle(.plain)
//                .multilineTextAlignment(.trailing)
//                .padding(.horizontal, 14)
//                .padding(.vertical, 12)
//                .background(
//                    RoundedRectangle(cornerRadius: 24, style: .continuous)
//                        .stroke(AIChatTheme.stroke.opacity(0.5), lineWidth: 1)
//                )
//                .lineLimit(1...5)
//                .disabled(isDisabled)
//        }
//    }
//}
//
//// MARK: - FlowWrap
//
//struct AIFlowWrap<Content: View>: View {
//    let items: [String]
//    let content: (String) -> Content
//    
//    init(_ items: [String], @ViewBuilder content: @escaping (String) -> Content) {
//        self.items = items
//        self.content = content
//    }
//    
//    var body: some View {
//        AIFlowLayout(spacing: 8) {
//            ForEach(items, id: \.self) { item in
//                content(item)
//            }
//        }
//    }
//}
//
//// Flow layout helper
//struct AIFlowLayout: Layout {
//    var spacing: CGFloat = 8
//    
//    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
//        let result = FlowResult(
//            in: proposal.replacingUnspecifiedDimensions().width,
//            subviews: subviews,
//            spacing: spacing
//        )
//        return result.size
//    }
//    
//    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
//        let result = FlowResult(
//            in: bounds.width,
//            subviews: subviews,
//            spacing: spacing
//        )
//        for (index, subview) in subviews.enumerated() {
//            subview.place(at: CGPoint(x: bounds.minX + result.frames[index].minX, y: bounds.minY + result.frames[index].minY), proposal: .unspecified)
//        }
//    }
//    
//    struct FlowResult {
//        var frames: [CGRect] = []
//        var size: CGSize = .zero
//        
//        init(in maxWidth: CGFloat, subviews: Subviews, spacing: CGFloat) {
//            var x: CGFloat = 0
//            var y: CGFloat = 0
//            var lineHeight: CGFloat = 0
//            
//            for subview in subviews {
//                let size = subview.sizeThatFits(.unspecified)
//                
//                if x + size.width > maxWidth && x > 0 {
//                    x = 0
//                    y += lineHeight + spacing
//                    lineHeight = 0
//                }
//                
//                frames.append(CGRect(x: x, y: y, width: size.width, height: size.height))
//                
//                lineHeight = max(lineHeight, size.height)
//                x += size.width + spacing
//            }
//            
//            self.size = CGSize(
//                width: maxWidth,
//                height: y + lineHeight
//            )
//        }
//    }
//}
//
//// MARK: - ChipButton
//
//struct AIChipButton: View {
//    let title: String
//    var action: () -> Void
//    
//    var body: some View {
//        Button(action: action) {
//            Text(title)
//                .font(.callout)
//                .padding(.vertical, 8)
//                .padding(.horizontal, 14)
//                .background(
//                    Capsule(style: .continuous)
//                        .fill(AIChatTheme.chipFill)
//                )
//                .overlay(
//                    Capsule(style: .continuous)
//                        .stroke(AIChatTheme.stroke.opacity(0.5), lineWidth: 1)
//                )
//        }
//        .tint(.primary)
//    }
//}
//
//// MARK: - VisualEffectBG
//
//struct AIVisualEffectBG: View {
//    var body: some View {
//        Rectangle()
//            .fill(.ultraThinMaterial)
//            .overlay(Divider().opacity(0.25), alignment: .top)
//    }
//}
//
//// MARK: - Preview
//
//#Preview {
//    AIActivityChatView()
//}
