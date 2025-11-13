//
//  CalendarView.swift
//  Activityapp
//
//  Created by Sara alkhouzaie on 14/05/1447 AH.
//

import SwiftUI
import Combine

// MARK: - Models
struct Activity: Identifiable, Codable {
    let id: UUID
    let title: String
    let category: String
    let date: Date
    let time: String
    let location: String?
    let duration: String?
    let isRecurring: Bool
    let participants: Int?
    let icon: String
    let image: String?
    var isSaved: Bool

    init(id: UUID = UUID(), title: String, category: String, date: Date, time: String, location: String?, duration: String?, isRecurring: Bool, participants: Int?, icon: String, image: String? = nil, isSaved: Bool) {
        self.id = id
        self.title = title
        self.category = category
        self.date = date
        self.time = time
        self.location = location
        self.duration = duration
        self.isRecurring = isRecurring
        self.participants = participants
        self.icon = icon
        self.image = image
        self.isSaved = isSaved
    }
}

// MARK: - Activity Manager
class ActivityManager: ObservableObject {
    @Published var activities: [Activity] = []

    static let shared = ActivityManager()

    private init() {
        loadActivities()
    }

    func addActivity(title: String, description: String = "", date: Date, category: String = "عام") {
        let newActivity = Activity(
            title: title,
            category: category,
            date: date,
            time: formatTime(date),
            location: nil,
            duration: nil,
            isRecurring: false,
            participants: 1,
            icon: categoryIcon(category),
            isSaved: true
        )

        activities.append(newActivity)
        saveActivities()
    }

    func removeActivity(_ activity: Activity) {
        activities.removeAll { $0.id == activity.id }
        saveActivities()
    }

    func toggleSaved(_ activity: Activity) {
        if let index = activities.firstIndex(where: { $0.id == activity.id }) {
            activities[index].isSaved.toggle()
            saveActivities()
        }
    }

    // حذف الفعاليات المنتهية من المحفوظة
    func removeExpiredSavedActivities() {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())

        // نحذف فقط الفعاليات المحفوظة التي تاريخها قبل اليوم
        activities.removeAll { activity in
            activity.isSaved && calendar.startOfDay(for: activity.date) < today
        }

        saveActivities()
    }

    private func formatTime(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ar")
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }

    private func categoryIcon(_ category: String) -> String {
        switch category.lowercased() {
        case "رياضي", "رياضة":
            return "figure.run"
        case "ثقافي", "ثقافة":
            return "building.columns.fill"
        case "طعام":
            return "fork.knife"
        case "خارجي":
            return "leaf.fill"
        case "ترفيه":
            return "gamecontroller.fill"
        case "قراءة":
            return "book.fill"
        default:
            return "star.fill"
        }
    }

    func saveActivities() {
        if let encoded = try? JSONEncoder().encode(activities) {
            UserDefaults.standard.set(encoded, forKey: "saved_activities")
        }
    }

    private func loadActivities() {
        if let data = UserDefaults.standard.data(forKey: "saved_activities"),
           let decoded = try? JSONDecoder().decode([Activity].self, from: data) {
            activities = decoded
            // حذف الفعاليات المنتهية من المحفوظة عند تحميل التطبيق
            removeExpiredSavedActivities()
        } else {
            // إضافة بيانات تجريبية عند أول تشغيل
            loadSampleActivities()
        }
    }

    private func loadSampleActivities() {
        let calendar = Calendar.current
        let today = Date()

        // إنشاء تواريخ متنوعة (فعاليات سابقة وفعاليات قادمة)
        let sampleActivities = [
            // فعاليات سابقة (في الماضي)
            Activity(
                title: "مباراة كرة قدم",
                category: "الرياضة",
                date: calendar.date(byAdding: .day, value: -5, to: today)!,
                time: "7:00 م",
                location: nil,
                duration: "ساعتان",
                isRecurring: false,
                participants: 1,
                icon: "sportscourt.fill",
                isSaved: false
            ),
            Activity(
                title: "ورشة تصوير",
                category: "الفنون",
                date: calendar.date(byAdding: .day, value: -3, to: today)!,
                time: "3:00 م",
                location: nil,
                duration: "3 ساعات",
                isRecurring: false,
                participants: 1,
                icon: "camera.fill",
                isSaved: false
            ),
            Activity(
                title: "لقاء ثقافي",
                category: "الاجتماعية",
                date: calendar.date(byAdding: .day, value: -1, to: today)!,
                time: "5:00 م",
                location: nil,
                duration: "ساعتان",
                isRecurring: false,
                participants: 1,
                icon: "person.3.fill",
                isSaved: false
            ),
            // فعاليات قادمة
            Activity(
                title: "تعلّم السباحة",
                category: "الرياضة",
                date: calendar.date(byAdding: .day, value: 1, to: today)!,
                time: "5:00 م",
                location: nil,
                duration: "ساعة واحدة",
                isRecurring: false,
                participants: 1,
                icon: "figure.pool.swim",
                isSaved: true
            ),
            Activity(
                title: "ركوب الدراجات",
                category: "الرياضة",
                date: calendar.date(byAdding: .day, value: 3, to: today)!,
                time: "6:30 م",
                location: nil,
                duration: "ساعة واحدة",
                isRecurring: false,
                participants: 1,
                icon: "bicycle",
                isSaved: true
            ),
            Activity(
                title: "الرسم بالألوان",
                category: "الفنون",
                date: calendar.date(byAdding: .day, value: 6, to: today)!,
                time: "4:00 م",
                location: nil,
                duration: "ساعتان",
                isRecurring: false,
                participants: 1,
                icon: "paintpalette.fill",
                isSaved: true
            ),
            Activity(
                title: "تعلم البيانو",
                category: "الفنون",
                date: calendar.date(byAdding: .day, value: 9, to: today)!,
                time: "7:00 م",
                location: nil,
                duration: "ساعة واحدة",
                isRecurring: false,
                participants: 1,
                icon: "guitars.fill",
                isSaved: true
            ),
            Activity(
                title: "زيارة مؤتمر",
                category: "الاجتماعية",
                date: calendar.date(byAdding: .day, value: 11, to: today)!,
                time: "10:00 ص",
                location: nil,
                duration: "3 ساعات",
                isRecurring: false,
                participants: 1,
                icon: "flag.fill",
                isSaved: true
            ),
            Activity(
                title: "نادٍ قراءة",
                category: "الاجتماعية",
                date: calendar.date(byAdding: .day, value: 13, to: today)!,
                time: "3:00 م",
                location: nil,
                duration: "ساعتان",
                isRecurring: false,
                participants: 1,
                icon: "person.2.fill",
                isSaved: true
            ),
            Activity(
                title: "بطولة فيفا",
                category: "الألعاب",
                date: calendar.date(byAdding: .day, value: 16, to: today)!,
                time: "8:00 م",
                location: nil,
                duration: "ساعتان",
                isRecurring: false,
                participants: 1,
                icon: "gamecontroller.fill",
                isSaved: true
            ),
            Activity(
                title: "شطرنج",
                category: "الألعاب",
                date: calendar.date(byAdding: .day, value: 19, to: today)!,
                time: "5:30 م",
                location: nil,
                duration: "ساعة واحدة",
                isRecurring: false,
                participants: 1,
                icon: "brain.head.profile",
                isSaved: true
            )
        ]

        activities = sampleActivities
        saveActivities()
    }
}

// MARK: - Calendar View
struct CalendarView: View {
    @ObservedObject private var activityManager = ActivityManager.shared
    @State private var selectedDate = Date()
    @State private var currentMonth = Date()
    @State private var showingAddActivity = false
    @State private var searchText = ""
    @State private var selectedTab = 0
    @State private var showingAllActivities = false
    
    var body: some View {
        ZStack {
            // Background gradient
            LinearGradient(
                colors: [Color(.systemBackground), Color(.systemGray6)],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            ScrollView {
                VStack(spacing: 20) {
                    // Header with tabs
                    headerView

                    // Search bar
                    searchBar

                    // Calendar widget
                    calendarWidget

                    // Upcoming activities section
                    upcomingActivitiesSection
                }
                .padding(.horizontal)
                .padding(.top, 10)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Text("التخطيط")
                    .font(.system(size: 32, weight: .bold))
            }

            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: { showingAddActivity.toggle() }) {
                    Image(systemName: "plus.circle.fill")
                        .font(.title2)
                        .foregroundColor(Color("Purple"))
                }
            }
        }
        .sheet(isPresented: $showingAddActivity) {
            NavigationView {
                Create_activity(isModal: true)
            }
        }
        .sheet(isPresented: $showingAllActivities) {
            AllActivitiesView()
        }
        .onAppear {
            // حذف الفعاليات المنتهية من المحفوظة عند فتح الصفحة
            activityManager.removeExpiredSavedActivities()
        }
        .environment(\.layoutDirection, .rightToLeft)
    }
    
    // MARK: - Header View
    private var headerView: some View {
        HStack(spacing: 16) {
            TabButton(title: "الفعاليات", isSelected: selectedTab == 0) {
                selectedTab = 0
            }

            TabButton(title: "المحفوظة", isSelected: selectedTab == 1) {
                selectedTab = 1
            }

            TabButton(title: "الفعاليات السابقة", isSelected: selectedTab == 2) {
                selectedTab = 2
            }

            Spacer()
        }
        .padding(.vertical, 8)
    }
    
    // MARK: - Search Bar
    private var searchBar: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.gray)

            ZStack(alignment: .trailing) {
                TextField("ابحث عن نشاط...", text: $searchText)
                    .textFieldStyle(.plain)
                    .multilineTextAlignment(.trailing)

                if !searchText.isEmpty {
                    Button(action: { searchText = "" }) {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.gray)
                    }
                }
            }
        }
        .padding(12)
        .background(Color(.systemGray6))
        .cornerRadius(12)
        .environment(\.layoutDirection, .rightToLeft)
    }
    
    // MARK: - Calendar Widget
    private var calendarWidget: some View {
        VStack(spacing: 0) {
            // Month header
            HStack {
                Button(action: previousMonth) {
                    Image(systemName: "chevron.right")
                        .foregroundColor(.white)
                        .font(.system(size: 16, weight: .semibold))
                }
                
                Spacer()
                
                Text(monthYearString)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.white)
                
                Spacer()
                
                Button(action: nextMonth) {
                    Image(systemName: "chevron.left")
                        .foregroundColor(.white)
                        .font(.system(size: 16, weight: .semibold))
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 16)
            .background(
                LinearGradient(
                    colors: [Color("Purple"), Color("Purple").opacity(0.8)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .cornerRadius(20, corners: [.topLeft, .topRight])
            
            // Week days
            HStack(spacing: 0) {
                ForEach(["س", "ج", "خ", "ر", "ث", "ن", "ح"], id: \.self) { day in
                    Text(day)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.gray)
                        .frame(maxWidth: .infinity)
                }
            }
            .padding(.vertical, 12)
            .background(Color(.systemGray6))
            
            // Calendar grid
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 0), count: 7), spacing: 8) {
                ForEach(Array(daysInMonth.enumerated()), id: \.offset) { index, date in
                    if let date = date {
                        DayCell(
                            date: date,
                            isSelected: Calendar.current.isDate(date, inSameDayAs: selectedDate),
                            hasEvent: hasEvent(on: date),
                            isToday: Calendar.current.isDateInToday(date)
                        )
                        .onTapGesture {
                            selectedDate = date
                        }
                    } else {
                        Color.clear
                            .frame(height: 45)
                    }
                }
            }
            .padding(.horizontal, 8)
            .padding(.bottom, 16)
            .background(Color(.systemGray6))
            .cornerRadius(20, corners: [.bottomLeft, .bottomRight])
        }
        .shadow(color: Color.black.opacity(0.1), radius: 10, x: 0, y: 5)
    }
    
    // MARK: - Upcoming Activities Section
    private var upcomingActivitiesSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            // عنوان القسم مع التاريخ المحدد
            VStack(alignment: .leading, spacing: 4) {
                Text(sectionTitle)
                    .font(.system(size: 20, weight: .bold))
                    .frame(maxWidth: .infinity, alignment: .leading)

                if selectedTab == 0 && !Calendar.current.isDateInToday(selectedDate) {
                    Text(formattedSelectedDate)
                        .font(.system(size: 14))
                        .foregroundColor(.gray)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            .environment(\.layoutDirection, .rightToLeft)

            ForEach(filteredActivities) { activity in
                ActivityCard(activity: activity)
            }

            if filteredActivities.isEmpty {
                EmptyStateView(selectedDate: selectedDate)
            }
        }
    }
    
    // MARK: - Helper Properties
    private var monthYearString: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ar")
        formatter.dateFormat = "MMMM yyyy"
        return formatter.string(from: currentMonth)
    }
    
    private var daysInMonth: [Date?] {
        guard let monthInterval = Calendar.current.dateInterval(of: .month, for: currentMonth),
              let monthFirstWeek = Calendar.current.dateInterval(of: .weekOfMonth, for: monthInterval.start) else {
            return []
        }
        
        var dates: [Date?] = []
        var currentDate = monthFirstWeek.start
        
        while dates.count < 42 {
            if Calendar.current.isDate(currentDate, equalTo: currentMonth, toGranularity: .month) {
                dates.append(currentDate)
            } else {
                dates.append(nil)
            }
            currentDate = Calendar.current.date(byAdding: .day, value: 1, to: currentDate)!
        }
        
        return dates
    }
    
    private var filteredActivities: [Activity] {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        var activities = activityManager.activities

        // إزالة التكرار - الاحتفاظ بأول فعالية فقط لكل ID
        var seenIds = Set<UUID>()
        activities = activities.filter { activity in
            if seenIds.contains(activity.id) {
                return false
            }
            seenIds.insert(activity.id)
            return true
        }

        // Filter by tab
        if selectedTab == 1 {
            // المحفوظة - الفعاليات المحفوظة فقط (الحالية والمستقبلية)
            activities = activities.filter { $0.isSaved && calendar.startOfDay(for: $0.date) >= today }
        } else if selectedTab == 2 {
            // الفعاليات السابقة - الفعاليات التي انتهت (قبل اليوم)
            activities = activities.filter { calendar.startOfDay(for: $0.date) < today }
        }

        // Filter by search text
        if !searchText.isEmpty {
            activities = activities.filter { $0.title.localizedCaseInsensitiveContains(searchText) }
        } else {
            // Filter by selected date (only in "الفعاليات" tab when not searching)
            if selectedTab == 0 {
                activities = activities.filter { Calendar.current.isDate($0.date, inSameDayAs: selectedDate) }
            }
        }

        return activities.sorted { $0.date > $1.date }
    }

    private var sectionTitle: String {
        if selectedTab == 1 {
            return "الفعاليات المحفوظة"
        } else if selectedTab == 2 {
            return "الفعاليات السابقة"
        } else if Calendar.current.isDateInToday(selectedDate) {
            return "فعاليات اليوم"
        } else {
            return "فعاليات هذا اليوم"
        }
    }

    private var formattedSelectedDate: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ar")
        formatter.dateFormat = "EEEE، d MMMM"
        return formatter.string(from: selectedDate)
    }

    private func hasEvent(on date: Date) -> Bool {
        activityManager.activities.contains { Calendar.current.isDate($0.date, inSameDayAs: date) }
    }
    
    private func previousMonth() {
        currentMonth = Calendar.current.date(byAdding: .month, value: -1, to: currentMonth) ?? currentMonth
    }
    
    private func nextMonth() {
        currentMonth = Calendar.current.date(byAdding: .month, value: 1, to: currentMonth) ?? currentMonth
    }
}

// MARK: - Day Cell
struct DayCell: View {
    let date: Date
    let isSelected: Bool
    let hasEvent: Bool
    let isToday: Bool
    
    var body: some View {
        VStack(spacing: 4) {
            Text("\(Calendar.current.component(.day, from: date))")
                .font(.system(size: 16, weight: isSelected ? .bold : .regular))
                .foregroundColor(isSelected ? .white : (isToday ? Color("Purple") : .primary))
            
            if hasEvent {
                Circle()
                    .fill(isSelected ? Color.white : Color.green)
                    .frame(width: 4, height: 4)
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: 45)
        .background(
            Group {
                if isSelected {
                    RoundedRectangle(cornerRadius: 10)
                        .fill(
                            LinearGradient(
                                colors: [Color("Purple"), Color("Purple").opacity(0.7)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                } else if isToday {
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(Color("Purple"), lineWidth: 2)
                }
            }
        )
    }
}

// MARK: - Activity Card
struct ActivityCard: View {
    let activity: Activity
    @State private var showingDetail = false
    @State private var showingDeleteAlert = false
    @ObservedObject private var activityManager = ActivityManager.shared

    var body: some View {
        HStack(spacing: 12) {
            // Icon (على اليمين)
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [Color("Purple").opacity(0.2), Color("Purple").opacity(0.1)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 60, height: 60)

                Image(systemName: activity.icon)
                    .font(.system(size: 24))
                    .foregroundColor(Color("Purple"))
            }

            // Activity info (في الوسط - من اليمين)
            VStack(alignment: .trailing, spacing: 6) {

                VStack( spacing: 10) {
                    Text(activity.title)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.primary)
                     .frame(maxWidth: .infinity, alignment: .leading)
                 


                    HStack(spacing: 12) {
                    if let duration = activity.duration {
                        HStack(spacing: 4) {
                            Text(duration)
                                .font(.system(size: 13))
                            Image(systemName: "clock")
                                .font(.system(size: 12))
                        }
                        .foregroundColor(.gray)
                    }

                    HStack(spacing: 4) {
                        Text(activity.time)
                            .font(.system(size: 13))
                        Image(systemName: "calendar")
                            .font(.system(size: 12))
                    }
                    .foregroundColor(.gray)
                }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    
                    }
                 

               

                if let location = activity.location {
                    HStack(spacing: 4) {
                        Text(location)
                            .font(.system(size: 13))
                            .lineLimit(1)
                        Image(systemName: "mappin.circle.fill")
                            .font(.system(size: 12))
                    }
                    .foregroundColor(.gray)
                }
            }

            Spacer()

            // Chevron (على اليسار)
            Image(systemName: "chevron.left")
                .foregroundColor(.gray)
                .font(.system(size: 14))
                .frame(width: 30, height: 30)
        }
        .padding(16)
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 2)
        .onTapGesture {
            showingDetail.toggle()
        }
        .contextMenu {
            // خيار الحفظ
            Button(action: {
                activityManager.toggleSaved(activity)
            }) {
                Label(
                    activity.isSaved ? "إلغاء الحفظ" : "حفظ في المفضلة",
                    systemImage: activity.isSaved ? "heart.slash.fill" : "heart.fill"
                )
            }

            // خيار الحذف
            Button(role: .destructive, action: {
                showingDeleteAlert = true
            }) {
                Label("حذف النشاط", systemImage: "trash.fill")
            }
        }
        .swipeActions(edge: .trailing) {
            Button(role: .destructive) {
                activityManager.removeActivity(activity)
            } label: {
                Label("حذف", systemImage: "trash.fill")
            }
        }
        .alert("حذف النشاط", isPresented: $showingDeleteAlert) {
            Button("إلغاء", role: .cancel) { }
            Button("حذف", role: .destructive) {
                activityManager.removeActivity(activity)
            }
        } message: {
            Text("هل أنت متأكد من حذف هذا النشاط؟")
        }
        .sheet(isPresented: $showingDetail) {
            ActivityDetailView(activity: activity)
        }
    }
}

// MARK: - Tab Button
struct TabButton: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 13, weight: isSelected ? .semibold : .regular))
                .foregroundColor(isSelected ? .white : .gray)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(
                    Group {
                        if isSelected {
                            Capsule()
                                .fill(Color("Purple"))
                        } else {
                            Capsule()
                                .fill(Color(.systemGray6))
                        }
                    }
                )
        }
    }
}

// MARK: - Empty State
struct EmptyStateView: View {
    let selectedDate: Date

    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "calendar.badge.exclamationmark")
                .font(.system(size: 60))
                .foregroundColor(.gray.opacity(0.5))

            Text(emptyMessage)
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.gray)

            Text("أضف فعالية جديدة لهذا اليوم")
                .font(.system(size: 14))
                .foregroundColor(.gray.opacity(0.8))
                .multilineTextAlignment(.center)
        }
        .padding(.vertical, 40)
        .frame(maxWidth: .infinity)
    }

    private var emptyMessage: String {
        if Calendar.current.isDateInToday(selectedDate) {
            return "لا توجد فعاليات اليوم"
        } else {
            return "لا توجد فعاليات في هذا اليوم"
        }
    }
}

// MARK: - Activity Detail View
struct ActivityDetailView: View {
    let activity: Activity
    @Environment(\.presentationMode) var presentationMode
    @ObservedObject private var activityManager = ActivityManager.shared
    @State private var showingShareSheet = false
    @State private var showingDeleteAlert = false

    var body: some View {
        ZStack {
            // Background
            Color(.systemBackground)
                .ignoresSafeArea()

            // المحتوى
            ScrollView {
                VStack(spacing: 24) {
                    // مسافة للأزرار العلوية
                    Spacer()
                        .frame(height: 60)

                    // Header image/icon
                    ZStack {
                        RoundedRectangle(cornerRadius: 20)
                            .fill(
                                LinearGradient(
                                    colors: [Color("Purple").opacity(0.3), Color("Purple").opacity(0.1)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(height: 200)

                        Image(systemName: activity.icon)
                            .font(.system(size: 80))
                            .foregroundColor(Color("Purple"))
                    }
                    .padding(.horizontal)

                    // Activity details
                    VStack(alignment: .trailing, spacing: 20) {
                        
                        VStack(spacing: 10){
                            Text(activity.title)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .font(.system(size: 28, weight: .bold))

                            
                        }
                       
                        DetailRow(icon: "tag.fill", title: "الفئة", value: activity.category)
                        DetailRow(icon: "calendar", title: "التاريخ", value: formatDate(activity.date))
                        DetailRow(icon: "clock.fill", title: "الوقت", value: activity.time)

                        if let location = activity.location {
                            DetailRow(icon: "mappin.circle.fill", title: "الموقع", value: location)
                        }

                        if let duration = activity.duration {
                            DetailRow(icon: "hourglass", title: "المدة", value: duration)
                        }
                    }
                    .padding(.horizontal)
                    .environment(\.layoutDirection, .rightToLeft)

                    Spacer()
                        .frame(height: 80)
                }
                .padding(.vertical)
            }

            // الأزرار الثابتة في الأعلى
            VStack {
                HStack {
                    // زر X للإغلاق (على اليسار)
                    Button(action: {
                        presentationMode.wrappedValue.dismiss()
                    }) {
                        ZStack {
                            Circle()
                                .fill(Color(.systemGray6))
                                .frame(width: 36, height: 36)

                            Image(systemName: "xmark")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(.primary)
                        }
                    }

                    Spacer()

                    HStack(spacing: 12) {
                        // زر الحذف
                        Button(action: {
                            showingDeleteAlert = true
                        }) {
                            ZStack {
                                Circle()
                                    .fill(Color.red.opacity(0.1))
                                    .frame(width: 36, height: 36)

                                Image(systemName: "trash")
                                    .font(.system(size: 16, weight: .medium))
                                    .foregroundColor(.red)
                            }
                        }

                        // زر الحفظ
                        Button(action: {
                            activityManager.toggleSaved(activity)
                        }) {
                            ZStack {
                                Circle()
                                    .fill(activity.isSaved ? Color.pink.opacity(0.15) : Color(.systemGray6))
                                    .frame(width: 36, height: 36)

                                Image(systemName: activity.isSaved ? "heart.fill" : "heart")
                                    .font(.system(size: 16, weight: .medium))
                                    .foregroundColor(activity.isSaved ? .pink : .gray)
                            }
                        }
  
                        Button(action: {
                            showingShareSheet = true
                        }) {
                            ZStack {
                                Circle()
                                    .fill(Color("Purple").opacity(0.1))
                                    .frame(width: 36, height: 36)

                                Image(systemName: "square.and.arrow.up")
                                    .font(.system(size: 16, weight: .medium))
                                    .foregroundColor(Color("Purple"))
                            }
                        }
                        .sheet(isPresented: $showingShareSheet) {
                            ShareSheet(items: ["\(activity.title)\n\n📅 \(formatDate(activity.date))\n⏰ \(activity.time)"])
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
                .background(
                    Color(.systemBackground)
                        .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
                )

                Spacer()
            }
        }
        .alert("حذف النشاط", isPresented: $showingDeleteAlert) {
            Button("إلغاء", role: .cancel) { }
            Button("حذف", role: .destructive) {
                activityManager.removeActivity(activity)
                presentationMode.wrappedValue.dismiss()
            }
        } message: {
            Text("هل أنت متأكد من حذف هذا النشاط؟")
        }
        .environment(\.layoutDirection, .rightToLeft)
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ar")
        formatter.dateFormat = "EEEE, d MMMM yyyy"
        return formatter.string(from: date)
    }
}

// MARK: - Detail Row
struct DetailRow: View {
    let icon: String
    let title: String
    let value: String
    
    var body: some View {
        HStack(spacing: 16) {
            Text(value)
                .font(.system(size: 16))
                .foregroundColor(.primary)
            
            Spacer()
            
            Text(title)
                .font(.system(size: 14))
                .foregroundColor(.gray)
            
            Image(systemName: icon)
                .foregroundColor(Color("Purple"))
                .frame(width: 24)
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

// MARK: - Add Activity View
struct AddActivityView: View {
    @Environment(\.presentationMode) var presentationMode

    var body: some View {
        NavigationView {
            VStack {
                Text("إضافة نشاط جديد")
                    .font(.title2)
                    .padding()

                Spacer()

                Text("سيتم إضافة واجهة إضافة النشاط هنا")
                    .foregroundColor(.gray)

                Spacer()
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("إلغاء") {
                        presentationMode.wrappedValue.dismiss()
                    }
                }
            }
        }
    }
}

// MARK: - All Activities View
struct AllActivitiesView: View {
    @Environment(\.dismiss) var dismiss
    @ObservedObject private var activityManager = ActivityManager.shared
    @State private var searchText = ""

    var body: some View {
        ZStack {
            // Background
            Color(.systemGroupedBackground)
                .ignoresSafeArea()

            ScrollView {
                    VStack(spacing: 16) {
                        // Search bar
                        HStack {
                            if !searchText.isEmpty {
                                Button(action: { searchText = "" }) {
                                    Image(systemName: "xmark.circle.fill")
                                        .foregroundColor(.gray)
                                }
                            }

                            ZStack {
                                TextField("", text: $searchText)
                                    .multilineTextAlignment(.trailing)
                                    .environment(\.layoutDirection, .rightToLeft)
                                
                                if searchText.isEmpty {
                                    HStack {
                                        Spacer()
                                        Text("ابحث عن نشاط...")
                                            .foregroundColor(.gray.opacity(0.6))
                                            .allowsHitTesting(false)
                                    }
                                }
                            }

                            Image(systemName: "magnifyingglass")
                                .foregroundColor(.gray)
                        }
                        .padding(12)
                        .background(Color(.systemBackground))
                        .cornerRadius(12)
                        .padding(.horizontal)
                        .padding(.top, 8)
                        .environment(\.layoutDirection, .rightToLeft)

                        // Activities list
                        LazyVStack(spacing: 12) {
                            ForEach(filteredActivities) { activity in
                                ActivityCard(activity: activity)
                                    .padding(.horizontal)
                            }
                        }
                        .padding(.top, 8)

                        if filteredActivities.isEmpty {
                            VStack(spacing: 16) {
                                Image(systemName: "calendar.badge.exclamationmark")
                                    .font(.system(size: 60))
                                    .foregroundColor(.gray.opacity(0.5))

                                Text("لا توجد فعاليات")
                                    .font(.system(size: 18, weight: .semibold))
                                    .foregroundColor(.gray)
                            }
                            .padding(.vertical, 60)
                        }
                    }
                    .padding(.bottom, 20)
                }
            }
            .navigationTitle("جميع الفعاليات")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: { dismiss() }) {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.gray)
                            .font(.title2)
                    }
                }
            }
            .environment(\.layoutDirection, .rightToLeft)
    }

    private var filteredActivities: [Activity] {
        if searchText.isEmpty {
            return activityManager.activities
        }
        return activityManager.activities.filter { $0.title.localizedCaseInsensitiveContains(searchText) }
    }
}

// MARK: - Corner Radius Extension
extension View {
    func cornerRadius(_ radius: CGFloat, corners: UIRectCorner) -> some View {
        clipShape(RoundedCorner(radius: radius, corners: corners))
    }
}

struct RoundedCorner: Shape {
    var radius: CGFloat = .infinity
    var corners: UIRectCorner = .allCorners
    
    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(
            roundedRect: rect,
            byRoundingCorners: corners,
            cornerRadii: CGSize(width: radius, height: radius)
        )
        return Path(path.cgPath)
    }
}

// MARK: - Preview
struct CalendarView_Previews: PreviewProvider {
    static var previews: some View {
        CalendarView()
            .environment(\.locale, Locale(identifier: "ar"))
    }
}
