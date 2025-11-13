import SwiftUI

// MARK: - Models
struct BrowseActivity: Identifiable {
    let id = UUID()
    let title: String
    let category: String
    let icon: String
    let image: String?
}

struct PastActivity: Identifiable {
    let id = UUID()
    let title: String
    let subtitle: String
    let icon: String
}


// MARK: - Main View
struct ActivityHomeView: View {
    @StateObject private var userManager = UserManager.shared
    @State private var selectedCategory = "الكل"
    @State private var currentSuggestionIndex = 0
    @State private var timer: Timer?
    @ObservedObject private var activityManager = ActivityManager.shared

    let categories = ["الكل", "الرياضة", "الفنون", "الاجتماعية", "الألعاب", "الثقافية", "القراءة", "الطهي"]
    
    let allActivities = [
        // الأنشطة الرياضية
//        BrowseActivity(title: "لعب كرة القدم", category: "الرياضية", icon: "sportscourt.fill", image: nil),
//        BrowseActivity(title: "ممارسة الجري", category: "الرياضية", icon: "figure.run", image: nil),
        BrowseActivity(title: "تعلّم السباحة", category: "الرياضة", icon: "figure.pool.swim", image: "Swim"),
        BrowseActivity(title: "ركوب الدراجات", category: "الرياضة", icon: "bicycle", image: "bike"),
  /*      BrowseActivity(title: "الانضمام للياقة", category: "الرياضية", icon:*/ /*"figure.strengthtraining.traditional"),*/

        // الأنشطة الفنية والإبداعية
        BrowseActivity(title: "الرسم بالألوان", category: "الفنون", icon: "paintpalette.fill", image: "art"),
//        BrowseActivity(title: "التصميم الرقمي", category: "الفنية", icon: "pencil.tip.crop.circle", image: nil),
//        BrowseActivity(title: "التصوير الفوتوغرافي", category: "الفنية", icon: "camera.fill", image: nil),
        BrowseActivity(title: "تعلم البيانو", category: "الفنون", icon: "guitars.fill", image: "Musical"),
//        BrowseActivity(title: "الحِرف اليدوية", category: "الفنية", icon: "hammer.fill", image: nil),

        // الأنشطة الاجتماعية
//        BrowseActivity(title: "حملات تطوعية", category: "الاجتماعية", icon: "heart.fill", image: nil),
//        BrowseActivity(title: "لقاءات ثقافية", category: "الاجتماعية", icon: "person.3.fill", image: nil),
//        BrowseActivity(title: "زيارة دار المسنين", category: "الاجتماعية", icon: "figure.walk", image: nil),
        BrowseActivity(title: " زيارة مؤتمر", category: "الاجتماعية", icon: "flag.fill", image: "مؤتمر"),
        BrowseActivity(title: "نادٍي قراءة", category: "الاجتماعية", icon: "person.2.fill", image: "reading"),

        // الألعاب الإلكترونية 
        BrowseActivity(title: "بطولة فيفا ", category: "الألعاب", icon: "gamecontroller.fill", image: "fifa"),
        BrowseActivity(title: " شطرنج", category: "الألعاب", icon: "brain.head.profile", image: "chess"),
//        BrowseActivity(title: "بث الألعاب", category: "الألعاب", icon: "video.fill", image: nil),
//        BrowseActivity(title: "تصميم لعبة Unity", category: "الألعاب", icon: "cube.fill", image: nil),
//        BrowseActivity(title: "اللعب مع الأصدقاء", category: "الألعاب", icon: "person.2.wave.2.fill", image: nil),

        // الأنشطة الثقافية
        BrowseActivity(title: "زيارة قصر المصمك", category: "الثقافية", icon: "building.columns.fill", image: "masmak"),
//        BrowseActivity(title: "محاضرات ثقافية", category: "الثقافية", icon: "person.wave.2.fill", image: nil),
        BrowseActivity(title: "تعلم لغة الاسبانية", category: "الثقافية", icon: "character.bubble.fill", image: "english"),
//        BrowseActivity(title: "العادات والتقاليد", category: "الثقافية", icon: "globe.asia.australia.fill", image: nil),
//        BrowseActivity(title: "مسابقات ثقافية", category: "الثقافية", icon: "trophy.fill", image: nil),

        // أنشطة القراءة
        BrowseActivity(title: "قراءة كتاب لأنك الله", category: "القراءة", icon: "book.fill", image: "book1"),
        BrowseActivity(title: "قراءة المرحلة المكلية ", category: "القراءة", icon: "lightbulb.fill", image: "book2"),
//        BrowseActivity(title: "نادي قراءة", category: "القراءة", icon: "books.vertical.fill", image: nil),
//        BrowseActivity(title: "مقالات علمية", category: "القراءة", icon: "doc.text.fill", image: nil),
//        BrowseActivity(title: "ملخصات الكتب", category: "القراءة", icon: "note.text", image: nil),

        // أنشطة الطهي
        BrowseActivity(title: "تجربه صنع السينابون", category: "الطهي", icon: "fork.knife", image: "roll"),
        BrowseActivity(title: "أطباق صحية", category: "الطهي", icon: "leaf.fill", image: "salad"),
//        BrowseActivity(title: "الخَبز والحلويات", category: "الطهي", icon: "birthday.cake.fill", image: nil),
//        BrowseActivity(title: "الطهي مع العائلة", category: "الطهي", icon: "person.3.fill", image: nil),
//        BrowseActivity(title: "ابتكار وصفة", category: "الطهي", icon: "sparkles", image: nil)
    ]
    
    // Get upcoming activities from ActivityManager (today and future)
    var upcomingActivities: [PastActivity] {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())

        // إزالة التكرار - الاحتفاظ بأول فعالية فقط لكل عنوان
        var seenTitles = Set<String>()
        let futureActivities = activityManager.activities
            .filter { activity in
                guard calendar.startOfDay(for: activity.date) >= today else { return false }
                if seenTitles.contains(activity.title) {
                    return false
                }
                seenTitles.insert(activity.title)
                return true
            }
            .sorted { $0.date < $1.date }

        return futureActivities.map { activity in
            PastActivity(
                title: activity.title,
                subtitle: formatDate(activity.date),
                icon: activity.icon
            )
        }
    }
    
    var suggestedActivities: [BrowseActivity] {
        allActivities.shuffled().prefix(3).map { $0 }
    }

    var currentSuggestion: BrowseActivity {
        let shuffled = allActivities.shuffled()
        return shuffled[currentSuggestionIndex % shuffled.count]
    }

    var filteredActivities: [BrowseActivity] {
        // الحصول على عناوين الأنشطة المجدولة
        let scheduledTitles = Set(activityManager.activities.map { $0.title })

        // فلترة حسب الفئة
        let categoryFiltered: [BrowseActivity]
        if selectedCategory == "الكل" {
            categoryFiltered = allActivities
        } else {
            categoryFiltered = allActivities.filter { $0.category == selectedCategory }
        }

        // إزالة الأنشطة المجدولة
        return categoryFiltered.filter { !scheduledTitles.contains($0.title) }
    }
    
    var body: some View {
        ZStack{
            Color(.systemGroupedBackground)
                           .ignoresSafeArea()
                       
            
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    // Header
                    HStack(alignment: .top) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("أهلاً \(userManager.userName.isEmpty ? "عزيزي" : userManager.userName)")
                                .font(.title2)
                                .fontWeight(.semibold)
                                .foregroundColor(.primary)

                            Text("وش خطتك")
                                .font(.title)
                                .fontWeight(.regular)
                                .foregroundColor(Color("Purple"))
                        }

                        Spacer()

                        NavigationLink(destination: WelcomePage()) {
                            // Profile Icon
                            ZStack {
                                Circle()
                                    .fill(Color.white)
                                    .frame(width: 48, height: 48)
                                    .shadow(color: Color.black.opacity(0.1), radius: 8, x: 0, y: 4)

                                Image(systemName: "person.fill")
                                    .font(.system(size: 24))
                                    .foregroundColor(Color("Purple"))
                            }
                        }
                    }
                    .padding(.horizontal)
                        
                  
                    
                    Divider()
                    
                    // Suggested Activity Section with auto-rotating cards
                    VStack(alignment: .trailing, spacing: 16) {
                        Text("الأنشطة المقترحة")
                            .font(.headline)
                            .multilineTextAlignment(.leading)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.horizontal)
                        
                        TabView(selection: $currentSuggestionIndex) {
                            ForEach(0..<suggestedActivities.count, id: \.self) { index in
                                SuggestionCard(activity: suggestedActivities[index], cardIndex: index)
                                    .tag(index)
                            }
                        }
                        .tabViewStyle(.page(indexDisplayMode: .automatic))
                        .frame(height: 220)
                        .onAppear {
                            startTimer()
                        }
                        .onDisappear {
                            stopTimer()
                        }
                    }
                    
                    // Categories Section
                    VStack(alignment: .leading, spacing: 12) {
                        Text("التصنيفات")
                            .font(.headline)
                            .multilineTextAlignment(.leading)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.horizontal)
                        
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 12) {
                                ForEach(categories, id: \.self) { category in
                                    CategoryButton(
                                        title: category,
                                        isSelected: selectedCategory == category
                                    ) {
                                        selectedCategory = category
                                    }
                                }
                            }
                            .padding(.horizontal)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .trailing)
                    .environment(\.layoutDirection, .rightToLeft)
                    
                    // Activities Section
                    VStack(alignment: .leading, spacing: 12) {
                        Text("الأنشطة")
                            .font(.headline)
                            .padding(.horizontal)
                        
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 12) {
                                ForEach(filteredActivities.reversed()) { activity in
                                    BrowseActivityCardButton(browseActivity: activity)
                                }
                            }
                            .padding(.horizontal)
                        }
                        .environment(\.layoutDirection, .rightToLeft)
                    }
                    
                    // Past Activities Section - Only show if there are upcoming activities
                    if !upcomingActivities.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("الفعاليات القادمة")
                                .font(.headline)
                                .multilineTextAlignment(.leading)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(.horizontal)

                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 12) {
                                    ForEach(upcomingActivities) { pastActivity in
                                        // البحث عن النشاط الكامل من activityManager بناءً على العنوان
                                        if let activity = activityManager.activities.first(where: { $0.title == pastActivity.title && Calendar.current.startOfDay(for: $0.date) >= Calendar.current.startOfDay(for: Date()) }) {
                                            PastActivityCardButton(activity: activity)
                                        }
                                    }
                                }
                                .padding(.horizontal)
                            }
                            .environment(\.layoutDirection, .rightToLeft)
                        }
                    }
                    
                    Spacer(minLength: 100)
                }
                .padding(.top)
            }
            .environment(\.layoutDirection, .rightToLeft)
        }
    }
    
    func startTimer() {
        timer = Timer.scheduledTimer(withTimeInterval: 3.0, repeats: true) { _ in
            withAnimation {
                currentSuggestionIndex = (currentSuggestionIndex + 1) % suggestedActivities.count
            }
        }
    }
    
    func stopTimer() {
        timer?.invalidate()
        timer = nil
    }

    func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ar")
        formatter.dateFormat = "EEEE، d MMMM"
        return formatter.string(from: date)
    }
}

// MARK: - Suggestion Card (Rotating Widget)
struct SuggestionCard: View {
    let activity: BrowseActivity
    let cardIndex: Int

    // Array of background images
    let backgroundImages = ["bike", "Image", "gaming"]

    // Get image based on card index to avoid duplicates
    private var cardImage: String {
        backgroundImages[cardIndex % backgroundImages.count]
    }

    var body: some View {
        // Background image
        Image(cardImage)
            .resizable()
            .scaledToFill()
            .frame(height: 220)
            .cornerRadius(16)
            .clipped()
            .padding(.horizontal)
    }
}
// MARK: - Category Button
struct CategoryButton: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundColor(isSelected ? Color("Purple") : .secondary)
                .padding(.horizontal, 24)
                .padding(.vertical, 12)
                .background(
                    Capsule()
                        .fill(isSelected ? Color("Purple").opacity(0.2) : Color(.systemGray6))
                )
        }
        .buttonStyle(.plain)
        .contentShape(Capsule())
    }
}

// MARK: - Browse Activity Card
struct BrowseActivityCard: View {
    let activity: BrowseActivity

    var body: some View {
        VStack(spacing: 0) {
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color("Purple").opacity(0.2))
                    .frame(width: 200, height: 120)

                Image(systemName: activity.icon)
                    .font(.system(size: 50))
                    .foregroundColor(Color("Purple"))
            }

            Text(activity.title)
                .font(.subheadline)
                .fontWeight(.medium)
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .padding(.top, 8)
                .frame(width: 140)
        }
        .frame(width: 140)
    }
}

// MARK: - Browse Activity Card Button (with detail page)
struct BrowseActivityCardButton: View {
    let browseActivity: BrowseActivity
    @State private var showingDetail = false

    var body: some View {
        Button(action: {
            showingDetail.toggle()
        }) {
            VStack(spacing: 8) {
                ZStack {
                    if let imageName = browseActivity.image {
                        // عرض الصورة كاملة على الكارد
                        Image(imageName)
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                            .frame(width: 140, height: 100)
                            .clipped()
                            .cornerRadius(12)
                    } else {
                        // عرض الأيقونة مع الخلفية الملونة
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color("Purple").opacity(0.2))
                            .frame(width: 145, height: 125)
                        Image(systemName: browseActivity.icon)
                            .font(.system(size: 50))
                            .foregroundColor(Color("Purple"))
                    }
                }

                Text(browseActivity.title)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(.primary)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .frame(width: 145)
            }
            .frame(width: 145)
        }
        .buttonStyle(PlainButtonStyle())
        .sheet(isPresented: $showingDetail) {
            DetailPage(activity: createActivityFromBrowse())
        }
    }

    // Convert BrowseActivity to Activity for DetailPage
    func createActivityFromBrowse() -> Activity {
        let calendar = Calendar.current

        // تعيين تواريخ وأوقات مختلفة لكل فعالية (يوم، شهر، سنة، وقت)
        let activityInfo: [String: (day: Int, month: Int, year: Int, time: String)] = [
            "تعلّم السباحة": (15, 11, 2025, "5:00 م - 6:30 م"),
            "ركوب الدراجات": (1, 12, 2025, "6:00 ص - 7:30 ص"),
            "الرسم بالألوان": (10, 12, 2025, "3:00 م - 5:00 م"),
            "تعلم البيانو": (20, 12, 2025, "4:00 م - 5:30 م"),
            "زيارة مؤتمر": (5, 1, 2026, "9:00 ص - 12:00 م"),
            "نادٍ قراءة": (11, 1, 2026, "7:00 م - 9:00 م"),
            "بطولة فيفا": (18, 1, 2026, "8:00 م - 10:00 م"),
            "شطرنج": (25, 1, 2026, "5:00 م - 6:30 م"),
            "زيارة قصر المصمك": (28, 11, 2025, "12:00 م - 2:00 م"),
            "تعلم لغة الاسبانية": (15, 12, 2025, "6:00 م - 7:30 م"),
            "قراءة كتاب لأنك الله": (8, 1, 2026, "8:00 م - 9:30 م"),
            "قراءة كتاب الرحلة المكلية": (22, 1, 2026, "7:30 م - 9:00 م"),
            "تجربه صنع السينابون": (5, 12, 2025, "3:00 م - 5:00 م"),
            "أطباق صحية": (12, 1, 2026, "11:00 ص - 1:00 م")
        ]

        // الحصول على التاريخ والوقت المناسب لهذه الفعالية
        var activityDate = Date()
        var activityTime = "يمكنك جدولة هذا النشاط"

        if let info = activityInfo[browseActivity.title] {
            var components = DateComponents()
            components.day = info.day
            components.month = info.month
            components.year = info.year
            components.hour = 10
            components.minute = 0
            activityDate = calendar.date(from: components) ?? Date()
            activityTime = info.time
        }

        return Activity(
            title: browseActivity.title,
            category: browseActivity.category,
            date: activityDate,
            time: activityTime,
            location: nil,
            duration: nil,
            isRecurring: false,
            participants: nil,
            icon: browseActivity.icon,
            image: browseActivity.image,
            isSaved: false
        )
    }
}

// MARK: - Past Activity Card
struct PastActivityCard: View {
    let activity: PastActivity

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color("Purple").opacity(0.2))
                    .frame(width: 140, height: 100)

                Image(systemName: activity.icon)
                    .font(.system(size: 40))
                    .foregroundColor(Color("Purple"))
            }

            VStack(alignment: .leading) {
                Text(activity.title)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .multilineTextAlignment(.leading)
                    .lineLimit(1)
                    .frame(maxWidth: .infinity, alignment: .leading)

                Text(activity.subtitle)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.horizontal, 8)
        }
        .frame(width: 140)
    }
}

// MARK: - Past Activity Card View (for NavigationLink)
struct PastActivityCardView: View {
    let title: String
    let subtitle: String
    let icon: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color("Purple").opacity(0.2))
                    .frame(width: 140, height: 100)

                Image(systemName: icon)
                    .font(.system(size: 40))
                    .foregroundColor(Color("Purple"))
            }

            VStack(alignment: .leading) {
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(.primary)
                    .multilineTextAlignment(.leading)
                    .lineLimit(1)
                    .frame(maxWidth: .infinity, alignment: .leading)

                Text(subtitle)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.horizontal, 8)
        }
        .frame(width: 140)
    }
}

// MARK: - Past Activity Card Button (with detail view)
struct PastActivityCardButton: View {
    let activity: Activity
    @State private var showingDetail = false

    var body: some View {
        Button(action: {
            showingDetail.toggle()
        }) {
            VStack(alignment: .leading, spacing: 8) {
                ZStack {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color("Purple").opacity(0.2))
                        .frame(width: 140, height: 100)

                    Image(systemName: activity.icon)
                        .font(.system(size: 40))
                        .foregroundColor(Color("Purple"))
                }

                VStack(alignment: .leading) {
                    Text(activity.title)
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundColor(.primary)
                        .multilineTextAlignment(.leading)
                        .lineLimit(1)
                        .frame(maxWidth: .infinity, alignment: .leading)

                    Text(formatActivityDate(activity.date))
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.leading)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding(.horizontal, 8)
            }
            .frame(width: 140)
        }
        .buttonStyle(PlainButtonStyle())
        .sheet(isPresented: $showingDetail) {
            ActivityDetailView(activity: activity)
        }
    }

    func formatActivityDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ar")
        formatter.dateFormat = "EEEE، d MMMM"
        return formatter.string(from: date)
    }
}

// MARK: - Preview
struct ActivityHomeView_Previews: PreviewProvider {
    static var previews: some View {
        ActivityHomeView()
            .environment(\.layoutDirection, .rightToLeft)
            .environment(\.locale, Locale(identifier: "ar"))
            .previewDisplayName("واجهة الأنشطة")
    }
}
