
import SwiftUI
import EventKit

struct Create_activity: View {
    @Binding var selectedTab: Int
    @Environment(\.dismiss) var dismiss
    @State private var activityTitle = ""
    @State private var activityDescription = ""
    @State private var activityDate: Date = Date()
    @State private var showDatePick: Bool = false
    @State private var selectedCategory = "الرياضية"
    @State private var showSuccessAlert = false

    var isModal: Bool = false

    private let categories = ["الرياضية", "الفنون", "الاجتماعية", "الألعاب", "الثقافية", "القراءة", "الطهي"]
    private let eventStore = EKEventStore()

    init(selectedTab: Binding<Int> = .constant(0), isModal: Bool = false) {
        self._selectedTab = selectedTab
        self.isModal = isModal
    }

    var body: some View {
        NavigationStack{
            ScrollView{
                VStack(spacing:25) {

                    // زر الذكاء الاصطناعي
                   NavigationLink(destination: ChatAssistantView()) {
                       HStack(spacing: 8){
                           Text("دع الذكاء الاصطناعي يقترح لك نشاطاً")
                               .font(.headline)
                           Image(systemName: "sparkles")
                               .font(.title3)
                       }
                       .foregroundColor(.white)
                       .padding(.vertical ,12)
                       .frame(maxWidth:.infinity)
                       .background(Color("Purple"))
                       .cornerRadius(12)
                       .environment(\.layoutDirection, .rightToLeft)
                   }
                   .padding(.horizontal, 20)
                   .padding(.top, 20)
//                    
                    // ========== حقل العنوان ==========
                    VStack(alignment: .trailing , spacing:8){
                        Text("العنوان")
                            .font(.headline)
                            .foregroundColor(.black)
                            .frame(maxWidth: .infinity, alignment: .leading)

                        TextField("", text: $activityTitle)
                            .textFieldStyle(.plain)
                            .padding()
                            .background(Color.white)
                            .overlay(
                                RoundedRectangle(cornerRadius: 8)
                                    .stroke(Color("Purple").opacity(0.5), lineWidth: 2)
                            )
                            .multilineTextAlignment(.leading)
                            .environment(\.layoutDirection, .rightToLeft)
                    }
                    .padding(.horizontal, 20)
                    
                    //  الوصف
                    VStack(alignment: .trailing, spacing: 8) {
                        Text("عن هذا النشاط")
                            .font(.headline)
                            .foregroundColor(.black)
                            .frame(maxWidth: .infinity, alignment: .leading)

                        TextEditor(text: $activityDescription)
                            .frame(height: 150)
                            .padding(8)
                            .background(Color.white)
                            .scrollContentBackground(.hidden)
                            .multilineTextAlignment(.leading)
                            .environment(\.layoutDirection, .rightToLeft)
                            .overlay(
                                RoundedRectangle(cornerRadius: 8)
                                    .stroke(Color("Purple").opacity(0.5), lineWidth: 2)
                            )
                    }
                    .padding(.horizontal, 20)

                    //  اختيار الفئة
                    VStack(alignment: .trailing, spacing: 8) {
                        Text("الفئة")
                            .font(.headline)
                            .foregroundColor(.black)
                            .frame(maxWidth: .infinity, alignment: .leading)

                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 12) {
                                ForEach(categories, id: \.self) { category in
                                    Button {
                                        selectedCategory = category
                                    } label: {
                                        Text(category)
                                            .font(.system(size: 15, weight: .medium))
                                            .foregroundColor(selectedCategory == category ? .white : Color("Purple"))
                                            .padding(.horizontal, 20)
                                            .padding(.vertical, 12)
                                            .background(
                                                selectedCategory == category ?
                                                Color("Purple") :
                                                Color("Purple").opacity(0.1)
                                            )
                                            .cornerRadius(20)
                                    }
                                }
                            }
                            .padding(.horizontal, 4)
                        }
                        .environment(\.layoutDirection, .rightToLeft)
                    }
                    .padding(.horizontal, 20)

                    //  التاريخ والوقت
                    VStack(alignment: .trailing, spacing: 12) {
                        Text("اختر التاريخ والوقت")
                            .font(.headline)
                            .foregroundColor(.black)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        
                        // زر لإظهار/إخفاء التقويم
                        Button {
                            withAnimation {
                                showDatePick.toggle()
                            }
                        } label: {
                            HStack {
                                // عرض التاريخ والوقت المختار
                                Text(formattedDateTime(activityDate))
                                    .font(.body)

                                Spacer()

                                Image(systemName: "chevron.down")
                                    .rotationEffect(.degrees(showDatePick ? 180 : 0))
                            }
                            .foregroundColor(.primary)
                            .padding()
                            .background(Color.white)
                            .overlay(
                                RoundedRectangle(cornerRadius: 8)
                                    .stroke(Color("Purple").opacity(0.5), lineWidth: 2)
                            )
                            .environment(\.layoutDirection, .rightToLeft)
                        }
                        
                        // التقويم + الوقت (يظهر إذا showDatePick = true)
                        if showDatePick {
                            VStack(spacing: 0) {
                                // التقويم
                                DatePicker(
                                    "",
                                    selection: $activityDate,
                                    displayedComponents: [.date, .hourAndMinute]
                                )
                                .datePickerStyle(.graphical)
                                .environment(\.locale, Locale(identifier: "en"))
                                .accentColor(Color("Purple"))  // ✅ لون التحديد
                                .padding()
                                .background(Color.white)
                            }
                            .cornerRadius(12)
                            .shadow(color: .gray.opacity(0.2), radius: 5)
                            .transition(.move(edge: .top).combined(with: .opacity))
                        }
                    }
                    .padding(.horizontal, 20)
                    
                    //  زر الإنشاء
                    Button {
                        createActivity()
                    } label: {
                        Text("انشئ الآن")
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color("Purple"))
                            .cornerRadius(12)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 20)
                    .disabled(activityTitle.isEmpty)
                    .opacity(activityTitle.isEmpty ? 0.5 : 1)
                    .environment(\.layoutDirection, .rightToLeft)
                    
                }
                .padding(.bottom, 30)
            } // نهاية ScrollView
            .background(Color(.systemGroupedBackground))
            
            .navigationTitle("إنشاء نشاط")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                if isModal {
                    ToolbarItem(placement: .navigationBarLeading) {
                        Button {
                            dismiss()
                        } label: {
                            Image(systemName: "xmark")
                                .foregroundColor(Color("Purple"))
                                .font(.title3)
                        }
                    }
                }
            }
        }
        .accentColor(Color("Purple"))
        .environment(\.layoutDirection, .rightToLeft)
        .alert("نجح الإنشاء! ✅", isPresented: $showSuccessAlert) {
            Button("رائع!") {
                // مسح الحقول
                activityTitle = ""
                activityDescription = ""
                activityDate = Date()
                selectedCategory = "الرياضية"
                showDatePick = false

                // إذا كانت modal، إغلاقها - إذا في tab، الانتقال للرئيسية
                if isModal {
                    dismiss()
                } else {
                    selectedTab = 0
                }
            }
        } message: {
            Text("تم إنشاء النشاط بنجاح وإضافته للتقويم")
        }
    }
    
    //  الدوال المساعدة
    
    //  دالة لتنسيق التاريخ والوقت
    func formattedDateTime(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US")
        formatter.dateFormat = "MMM d, yyyy 'at' h:mm a"
        return formatter.string(from: date)
    }
    
    // دالة الإنشاء
    func createActivity() {
        guard !activityTitle.isEmpty else { return }

        // إضافة النشاط إلى ActivityManager
        ActivityManager.shared.addActivity(
            title: activityTitle,
            description: activityDescription,
            date: activityDate,
            category: selectedCategory
        )

        print("📝 تم إنشاء النشاط:")
        print("العنوان: \(activityTitle)")
        print("الوصف: \(activityDescription)")
        print("الفئة: \(selectedCategory)")
        print("التاريخ والوقت: \(formattedDateTime(activityDate))")

        // إضافة الحدث إلى تقويم iOS
        addToCalendar()

        // إظهار رسالة النجاح
        showSuccessAlert = true
    }

    // دالة لإضافة الحدث إلى تقويم iOS
    func addToCalendar() {
        // طلب الإذن للوصول إلى التقويم
        eventStore.requestFullAccessToEvents { granted, error in
            DispatchQueue.main.async {
                if granted && error == nil {
                    // إنشاء الحدث
                    let event = EKEvent(eventStore: eventStore)
                    event.title = activityTitle
                    event.notes = activityDescription
                    event.startDate = activityDate
                    event.endDate = activityDate.addingTimeInterval(3600) // ساعة واحدة افتراضياً
                    event.calendar = eventStore.defaultCalendarForNewEvents

                    // حفظ الحدث
                    do {
                        try eventStore.save(event, span: .thisEvent)
                        print("✅ تم إضافة الحدث إلى التقويم")
                    } catch {
                        print("❌ خطأ في حفظ الحدث: \(error.localizedDescription)")
                    }
                } else {
                    print("⚠️ لم يتم منح الإذن للوصول إلى التقويم")
                }
            }
        }
    }
}

#Preview {
    Create_activity(selectedTab: .constant(0))
}
