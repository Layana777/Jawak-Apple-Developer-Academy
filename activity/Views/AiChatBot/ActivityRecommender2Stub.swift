// //
// //  ActivityRecommender2Stub.swift
// //  layana-test
// //
// //  Temporary stub implementation for the ML model
// //  Replace this with the actual .mlmodel file in Xcode
// //

// import Foundation
// import CoreML

// // Stub implementation to make the code compile
// // This mimics the interface of a CoreML generated model
// class ActivityRecommender2 {

//    init(configuration: MLModelConfiguration) throws {
//        // Initialize the stub model
//    }

//    func prediction(
//        mood: String,
//        available_time: String,
//        budget: String,
//        weather: String,
//        interest: String
//    ) throws -> ActivityRecommender2Output {

//        // Simple rule-based prediction for demonstration
//        // Replace with actual ML model later
//        let activity = selectActivity(
//            mood: mood,
//            time: available_time,
//            budget: budget,
//            weather: weather,
//            interest: interest
//        )

//        // Create probability dictionary
//        var probabilities: [String: Double] = [:]
//        probabilities[activity] = 0.85

//        // Add some other activities with lower probabilities
//        let otherActivities = ["walk_group", "read_novels", "watercolor", "friends_gathering", "fifa", "watch_documentary", "try_recipes"]
//        for otherActivity in otherActivities where otherActivity != activity {
//            probabilities[otherActivity] = Double.random(in: 0.1...0.4)
//        }

//        return ActivityRecommender2Output(
//            activity: activity,
//            activityProbability: probabilities
//        )
//    }

//    // Simple rule-based activity selection
//    private func selectActivity(mood: String, time: String, budget: String, weather: String, interest: String) -> String {

//        // Match based on interest first
//        switch interest {
//        case "sports":
//            if weather == "sunny" && time != "short" {
//                return mood == "energetic" ? "football" : "walk_group"
//            } else if weather == "rainy" {
//                return "swimming"
//            } else {
//                return "jogging"
//            }

//        case "reading":
//            return mood == "creative" ? "read_poetry" : "read_novels"

//        case "art":
//            if time == "long" {
//                return mood == "creative" ? "watercolor" : "photography"
//            } else {
//                return "handicrafts"
//            }

//        case "social":
//            return budget == "high" ? "cultural_events" : "friends_gathering"

//        case "cooking":
//            return time == "short" ? "try_recipes" : "make_desserts"

//        case "gaming":
//            return mood == "excited" ? "pubg" : "fifa"

//        case "culture":
//            return budget == "high" ? "visit_museum" : "watch_documentary"

//        default:
//            return "walk_group"
//        }
//    }
// }

// // Output struct that mimics CoreML output
// struct ActivityRecommender2Output {
//    let activity: String
//    let activityProbability: [String: Double]
// }

// // MARK: - AIActivityRecommender
// class AIActivityRecommender {
//    private let model: ActivityRecommender2?

//    init() {
//        let config = MLModelConfiguration()
//        do {
//            self.model = try ActivityRecommender2(configuration: config)
//        } catch {
//            print("Failed to load model: \(error)")
//            self.model = nil
//        }
//    }

//    func recommendActivity(arabicMood: String, arabicTime: String, arabicBudget: String, arabicWeather: String, arabicInterest: String) -> String? {
//        guard let model = model else { return nil }

//        let mood = translateMood(arabicMood)
//        let time = translateTime(arabicTime)
//        let budget = translateBudget(arabicBudget)
//        let weather = translateWeather(arabicWeather)
//        let interest = translateInterest(arabicInterest)

//        do {
//            let output = try model.prediction(
//                mood: mood,
//                available_time: time,
//                budget: budget,
//                weather: weather,
//                interest: interest
//            )
//            return translateActivityToArabic(output.activity)
//        } catch {
//            print("Prediction failed: \(error)")
//            return nil
//        }
//    }

//    private func translateMood(_ arabicMood: String) -> String {
//        let cleanMood = arabicMood.components(separatedBy: .whitespaces).first?.lowercased() ?? arabicMood.lowercased()
//        switch cleanMood {
//        case "سعيد", "سعيدة": return "happy"
//        case "حزين", "حزينة": return "sad"
//        case "نشيط", "نشيطة": return "energetic"
//        case "هادئ", "هادئة": return "calm"
//        case "متحمس", "متحمسة": return "excited"
//        case "متعب", "متعبة": return "tired"
//        case "مبدع", "مبدعة": return "creative"
//        default: return "happy"
//        }
//    }

//    private func translateTime(_ arabicTime: String) -> String {
//        let cleanTime = arabicTime.lowercased()
//        switch cleanTime {
//        case "قصير": return "short"
//        case "متوسط": return "medium"
//        case "طويل": return "long"
//        default: return "medium"
//        }
//    }

//    private func translateBudget(_ arabicBudget: String) -> String {
//        let cleanBudget = arabicBudget.lowercased()
//        switch cleanBudget {
//        case "قليلة": return "low"
//        case "متوسطة": return "medium"
//        case "عالية": return "high"
//        default: return "medium"
//        }
//    }

//    private func translateWeather(_ arabicWeather: String) -> String {
//        let cleanWeather = arabicWeather.components(separatedBy: .whitespaces).first?.lowercased() ?? arabicWeather.lowercased()
//        switch cleanWeather {
//        case "مشمس": return "sunny"
//        case "ممطر": return "rainy"
//        case "غائم": return "cloudy"
//        case "حار": return "hot"
//        case "بارد": return "cold"
//        default: return "sunny"
//        }
//    }

//    private func translateInterest(_ arabicInterest: String) -> String {
//        let cleanInterest = arabicInterest.components(separatedBy: .whitespaces).first?.lowercased() ?? arabicInterest.lowercased()
//        switch cleanInterest {
//        case "رياضية": return "sports"
//        case "قراءة": return "reading"
//        case "الفنية": return "art"
//        case "الاجتماعية": return "social"
//        case "الطهي": return "cooking"
//        case "الألعاب": return "gaming"
//        case "الثقافية": return "culture"
//        default: return "sports"
//        }
//    }

//    private func translateActivityToArabic(_ activity: String) -> String {
//        switch activity {
//        case "football": return "لعب كرة القدم"
//        case "walk_group": return "المشي في مجموعة"
//        case "swimming": return "السباحة"
//        case "jogging": return "الجري"
//        case "read_poetry": return "قراءة الشعر"
//        case "read_novels": return "قراءة الروايات"
//        case "watercolor": return "الرسم بالألوان المائية"
//        case "photography": return "التصوير الفوتوغرافي"
//        case "handicrafts": return "الحرف اليدوية"
//        case "cultural_events": return "الفعاليات الثقافية"
//        case "friends_gathering": return "لقاء الأصدقاء"
//        case "try_recipes": return "تجربة وصفات جديدة"
//        case "make_desserts": return "صنع الحلويات"
//        case "pubg": return "لعب PUBG"
//        case "fifa": return "لعب FIFA"
//        case "visit_museum": return "زيارة المتحف"
//        case "watch_documentary": return "مشاهدة فيلم وثائقي"
//        default: return activity
//        }
//    }
// }
