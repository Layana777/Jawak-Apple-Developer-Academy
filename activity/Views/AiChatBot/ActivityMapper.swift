//import Foundation
//
//// ملف الترجمة من الأكواد الإنجليزية إلى العربية والعكس
//
//struct ActivityMapper {
//    
//    // MARK: - Interest Mapping (الاهتمامات)
//    // قاموس يحول من عربي → إنجليزي
//    static let interestToCode: [String: String] = [
//        "رياضية": "sports",
//        "قراءة": "reading",
//        "الفنية والإبداعية": "art",
//        "الفنية_والإبداعية": "art",
//        "الاجتماعية": "social",
//        "الطهي": "cooking",
//        "الالعاب الكترونية": "gaming",
//        "الالعاب_الكترونية": "gaming",
//        "الثقافية": "culture"
//    ]
//    
//    // قاموس يحول من إنجليزي → عربي
//    static let codeToInterest: [String: String] = [
//        "sports": "رياضية",
//        "reading": "قراءة",
//        "art": "الفنية والإبداعية",
//        "social": "اجتماعية",
//        "cooking": "الطهي",
//        "gaming": "الألعاب الإلكترونية",
//        "culture": "ثقافية"
//    ]
//    
//    // MARK: - Mood Mapping (المزاج)
//    //من عربي الى انجليزي
//    static let moodToCode: [String: String] = [
//        "سعيد": "happy",
//        "سعيدة": "happy",
//        "حزين": "sad",
//        "حزينة": "sad",
//        "نشيط": "energetic",
//        "نشيطة": "energetic",
//        "مسترخي": "relaxed",
//        "مسترخية": "relaxed",
//        "متوتر": "stressed",
//        "متوترة": "stressed",
//        "متحمس": "excited",
//        "متحمسة": "excited",
//        "ملل": "bored",
//        "مملة": "bored",
//        "مبدع": "creative",
//        "مبدعة": "creative",
//        "متعب": "tired",
//        "متعبة": "tired",
//        "متحفز": "motivated",
//        "متحفزة": "motivated",
//        "هادئ": "calm",
//        "هادئة": "calm",
//        "قلق": "anxious",
//        "قلقة": "anxious",
//        "اجتماعي": "social",
//        "اجتماعية": "social",
//        "مركز": "focused",
//        "مركزة": "focused",
//        "مرح": "playful",
//        "مرحة": "playful",
//        "حنين": "nostalgic",
//        "مغامر": "adventurous",
//        "مغامرة": "adventurous",
//        "مسالم": "peaceful",
//        "مسالمة": "peaceful",
//        "جائع": "hungry",
//        "جائعة": "hungry"
//    ]
//    
//    
//    //من انجليزي الى عربي
//    static let codeToMood: [String: String] = [
//        "happy": "سعيد",
//        "sad": "حزين",
//        "energetic": "نشيط",
//        "relaxed": "مسترخي",
//        "stressed": "متوتر",
//        "excited": "متحمس",
//        "bored": "ملل",
//        "creative": "مبدع",
//        "tired": "متعب",
//        "motivated": "متحفز",
//        "calm": "هادئ",
//        "anxious": "قلق",
//        "social": "اجتماعي",
//        "focused": "مركز",
//        "playful": "مرح",
//        "nostalgic": "حنين",
//        "adventurous": "مغامر",
//        "peaceful": "مسالم",
//        "hungry": "جائع"
//    ]
//    
//    // MARK: - Time Mapping (الوقت)
//    static let timeToCode: [String: String] = [
//        "قصير": "short",
//        "قليل": "short",
//        "متوسط": "medium",
//        "طويل": "long",
//        "كثير": "long"
//    ]
//    
//    static let codeToTime: [String: String] = [
//        "short": "قصير",
//        "medium": "متوسط",
//        "long": "طويل"
//    ]
//    
//    // MARK: - Budget Mapping (الميزانية)
//    static let budgetToCode: [String: String] = [
//        "قليلة": "low",
//        "قليل": "low",
//        "متوسطة": "medium",
//        "متوسط": "medium",
//        "عالية": "high",
//        "عالي": "high",
//        "كثير": "high",
//        "كثيرة": "high"
//    ]
//    
//    static let codeToBudget: [String: String] = [
//        "low": "قليلة",
//        "medium": "متوسطة",
//        "high": "عالية"
//    ]
//    
//    // MARK: - Weather Mapping (الطقس)
//    static let weatherToCode: [String: String] = [
//        "مشمس": "sunny",
//        "شمس": "sunny",
//        "ممطر": "rainy",
//        "مطر": "rainy",
//        "غائم": "cloudy",
//        "غيوم": "cloudy",
//        "حار": "hot",
//        "حرارة": "hot",
//        "بارد": "cold",
//        "برد": "cold",
//        "أي": "any",
//        "عادي": "any"
//    ]
//    
//    static let codeToWeather: [String: String] = [
//        "sunny": "مشمس",
//        "rainy": "ممطر",
//        "cloudy": "غائم",
//        "hot": "حار",
//        "cold": "بارد",
//        "any": "أي طقس"
//    ]
//    
//    // MARK: - Activity Mapping (الأنشطة)
//    static let codeToActivity: [String: String] = [
//        // رياضية
//        "walk_group": "المشي الجماعي",
//        "football": "كرة القدم",
//        "cycling": "ركوب الدراجات",
//        "swimming": "السباحة",
//        "yoga": "تمارين اليوغا",
//        "basketball": "كرة السلة",
//        "jogging": "الجري في الحديقة",
//        
//        
//        // قراءة
//        "read_novels": "قراءة روايات عربية",
//        "read_selfdev": "قراءة كتب تطوير الذات",
//        "read_poetry": "قراءة الشعر العربي",
//        "read_articles": "قراءة مقالات علمية",
//        "read_history": "قراءة كتب تاريخية",
//        "read_newspaper": "قراءة الصحف اليومية",
//        
//        // الفنية والإبداعية
//        "watercolor": "الرسم بالألوان المائية",
//        "photography": "التصوير الفوتوغرافي",
//        "handicrafts": "صناعة الحرف اليدوية",
//        "graphic_design": "تصميم الجرافيك",
//        "music_instrument": "العزف على آلة موسيقية",
//        "calligraphy": "الخط العربي",
//        "clay_sculpture": "النحت بالطين",
//        
//        // الاجتماعية
//        "friends_gathering": "تنظيم لقاءات الأصدقاء",
//        "volunteering": "المشاركة في العمل التطوعي",
//        "cultural_events": "حضور المناسبات الثقافية",
//        "family_visit": "زيارات عائلية",
//        "group_discussions": "تنظيم نقاشات جماعية",
//        "join_club": "الانضمام إلى نادٍ اجتماعي",
//        
//        // الألعاب الإلكترونية
//        "fifa": "فيفا أو بيس",
//        "minecraft": "ماينكرافت",
//        "pubg": "ببجي أو فورتنايت",
//        "puzzle_games": "ألعاب الألغاز الذهنية",
//        "racing_games": "سباقات السيارات",
//        "chess_online": "لعبة الشطرنج الإلكترونية",
//        
//        // الثقافية
//        "watch_documentary": "مشاهدة أفلام وثائقية",
//        "learn_language": "تعلم لغة جديدة",
//        "visit_museum": "زيارة المتاحف",
//        "attend_lectures": "حضور محاضرات عامة",
//        "cultural_competition": "المشاركة في مسابقات ثقافية",
//        "city_history": "الاطلاع على تاريخ المدن",
//        
//        // الطهي
//        "try_recipes": "تجربة وصفات جديدة",
//        "make_desserts": "إعداد الحلويات",
//        "group_cooking": "الطهي الجماعي مع الأصدقاء",
//        "plate_decoration": "تزيين الأطباق",
//        "world_cuisine": "تعلم الأكلات العالمية"
//    ]
//    
//    // MARK: - Helper Functions
//    
//    /// تحويل من عربي إلى كود إنجليزي
//    static func toEnglishCode(arabic: String, type: InputType) -> String? {
//        let cleaned = arabic.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
//        
//        switch type {
//        case .mood:
//            return moodToCode[cleaned]
//        case .time:
//            return timeToCode[cleaned]
//        case .budget:
//            return budgetToCode[cleaned]
//        case .weather:
//            return weatherToCode[cleaned]
//        case .interest:
//            return interestToCode[cleaned]
//        }
//    }
//    
//    /// تحويل من كود إنجليزي إلى عربي
//    static func toArabic(code: String, type: OutputType) -> String {
//        switch type {
//        case .mood:
//            return codeToMood[code] ?? code
//        case .time:
//            return codeToTime[code] ?? code
//        case .budget:
//            return codeToBudget[code] ?? code
//        case .weather:
//            return codeToWeather[code] ?? code
//        case .interest:
//            return codeToInterest[code] ?? code
//        case .activity:
//            return codeToActivity[code] ?? code
//        }
//    }
//    
//    /// محاولة ذكية للترجمة (يدعم أخطاء إملائية بسيطة)
//    static func smartTranslate(arabic: String, type: InputType) -> String? {
//        let cleaned = arabic.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
//        
//        // محاولة مباشرة
//        if let code = toEnglishCode(arabic: cleaned, type: type) {
//            return code
//        }
//        
//        // محاولة البحث الجزئي
//        let allMappings: [String: String]
//        switch type {
//        case .mood: allMappings = moodToCode
//        case .time: allMappings = timeToCode
//        case .budget: allMappings = budgetToCode
//        case .weather: allMappings = weatherToCode
//        case .interest: allMappings = interestToCode
//        }
//        
//        for (key, value) in allMappings {
//            if key.contains(cleaned) || cleaned.contains(key) {
//                return value
//            }
//        }
//        
//        return nil
//    }
//    
//    enum InputType {
//        case mood, time, budget, weather, interest
//    }
//    
//    enum OutputType {
//        case mood, time, budget, weather, interest, activity
//    }
//}
