//
//  ContentView.swift
//  Try
//
//  Created by Sara alkhouzaie on 12/05/1447 AH.
//

import SwiftUI

struct DetailPage: View {
    let activity: Activity
    @Environment(\.dismiss) var dismiss
    @State private var isFavorite = false
    @State private var showShareSheet = false
    @State private var navigateToCalendar = false
    @State private var showDatePicker = false
    @State private var selectedDate: Date
    @ObservedObject private var activityManager = ActivityManager.shared

    init(activity: Activity) {
        self.activity = activity
        _selectedDate = State(initialValue: activity.date)
        _isFavorite = State(initialValue: activity.isSaved)
    }

    var body: some View {
        ZStack {
            // 1. الخلفية - نستخدم Color من الـ Assets
            Color(.systemGroupedBackground)
                           .ignoresSafeArea()
            
            // 2. ScrollView لجعل المحتوى قابل للتمرير
            ScrollView {
                VStack(spacing: 16) {
                    // مسافة فارغة لتجنب تداخل المحتوى مع الأزرار الثابتة
                    Spacer()
                        .frame(height: 50)
                    
                    // 4. الصورة الرئيسية
                    ZStack {
                        if let imageName = activity.image {
                            // عرض الصورة كاملة
                            let _ = print("DEBUG: Image name is: \(imageName)")
                            Image(imageName)
                                .resizable()
                                .scaledToFill()
                                .aspectRatio(1, contentMode: .fill)
                                .clipped()
                                .cornerRadius(12)
                                .frame(width: 250 , height: 330)
                                
                               
                        } else {
                            // عرض الأيقونة مع الخلفية
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color("Purple").opacity(0.2))
                                .aspectRatio(1.3, contentMode: .fill)

                            Image(systemName: activity.icon)
                                .font(.system(size: 80))
                                .foregroundColor(Color("Purple"))
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .clipped()
                    .cornerRadius(12)
                    .padding(.horizontal, 40)
                    
                    // 5. صندوق المعلومات (العنوان والتاريخ)
                    HStack(alignment: .center, spacing: 12) {
                        Spacer()

                        // النصوص على اليمين
                        VStack(alignment: .trailing, spacing: 6) {
                            Text("\(activity.title) - \(activity.category)")
                                .font(.system(size: 16))
                                .fontWeight(.semibold)
                                .multilineTextAlignment(.trailing)

                            Text(activity.time)
                                .font(.system(size: 13))
                                .foregroundColor(.gray)
                                .multilineTextAlignment(.trailing)
                        }

                        // التاريخ في صندوق - على اليمين
                        Button(action: {
                            showDatePicker.toggle()
                        }) {
                            VStack(spacing: 2) {
                                Text(dayString(from: selectedDate))
                                    .font(.system(size: 18, weight: .bold))
                                    .foregroundColor(.primary)
                                Text(monthString(from: selectedDate))
                                    .font(.system(size: 12, weight: .medium))
                                    .foregroundColor(.primary)
                            }
                            .frame(width: 52, height: 52)
                            .background(Color.white)
                            .cornerRadius(10)
                            .overlay(
                                RoundedRectangle(cornerRadius: 10)
                                    .stroke(Color("Purple"), lineWidth: 2)
                            )
                        }
                    }
                    .padding(.horizontal, 5)
                    .frame(width: 332, height: 70)
                    .background(Color("Purple").opacity(0.15))
                    .cornerRadius(12)
                    .padding(.horizontal, 40)
                    
                     // خط فاصل

                    Divider()
                    .frame(height: 1)
                    .background(Color.gray.opacity(0.3))
                    .padding(.horizontal, 40)
                    .padding(.vertical, 8)

                    // Date Picker (يظهر عند الضغط على التاريخ)
                    if showDatePicker {
                        VStack(spacing: 12) {
                            Text("اختر التاريخ والوقت")
                                .font(.headline)
                                .frame(maxWidth: .infinity, alignment: .trailing)

                            DatePicker(
                                "",
                                selection: $selectedDate,
                                in: Date()...,
                                displayedComponents: [.date, .hourAndMinute]
                            )
                            .datePickerStyle(.graphical)
                            .environment(\.locale, Locale(identifier: "en"))
                            .accentColor(Color("Purple"))
                            .padding()
                            .background(Color.white)
                            .cornerRadius(12)

                            Button(action: {
                                showDatePicker = false
                            }) {
                                Text("تم")
                                    .font(.headline)
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .padding()
                                    .background(Color("Purple"))
                                    .cornerRadius(10)
                            }
                        }
                        .padding(.horizontal, 40)
                        .padding(.vertical, 8)
                        .transition(.move(edge: .top).combined(with: .opacity))
                    }

                    // 6. قسم "عن هذه الفعالية"
                    VStack(alignment: .trailing, spacing: 8) {
                        Text("عن هذه الفعالية")
                            .font(.system(size: 18))
                            .fontWeight(.bold)

                        Text(getActivityDescription(for: activity.title))
                            .font(.system(size: 14))
                            .foregroundColor(.gray)
                            .lineSpacing(5)
                            .multilineTextAlignment(.trailing)
                    }
                    .frame(maxWidth: .infinity, alignment: .trailing)
                    .padding(.horizontal, 40)
                    
                    // مسافة للزر في الأسفل
                    Spacer()
                        .frame(height: 100)
                }
            }
            
            // 7. زر الحجز في الأسفل (ثابت)
            VStack {
                Spacer()


                Button(action: {
                    scheduleActivity()
                }) {
                    Text("قم بجدولة الفعالية")
                        .font(.system(size: 16))
                        .fontWeight(.semibold)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(Color("Purple"))
                        .cornerRadius(10)
                        .padding(.horizontal, 40)
                }
                .padding(.bottom, 35)
            }
            
            // 3. HStack للأزرار في الأعلى - ثابتة (Static)
            VStack {
                HStack {
                    // زر الرجوع
                    Button(action: {
                        dismiss()
                    }) {
                        Image(systemName: "arrow.left")
                            .font(.title2)
                            .foregroundColor(.black)
                            .frame(width: 44, height: 44)
                    }

                    Spacer()

                    // زر القلب (الحفظ)
                    Button(action: {
                        toggleFavorite()
                    }) {
                        Image(systemName: isFavorite ? "heart.fill" : "heart")
                            .font(.title2)
                            .foregroundColor(isFavorite ? .red : .black)
                            .frame(width: 44, height: 44)
                    }

                    // زر المشاركة
                    Button(action: {
                        showShareSheet = true
                    }) {
                        Image(systemName: "square.and.arrow.up")
                            .font(.title2)
                            .foregroundColor(.black)
                            .frame(width: 44, height: 44)
                    }
                    .sheet(isPresented: $showShareSheet) {
                        ShareSheet(items: ["\(activity.category) - \(activity.title)\n\n📅 \(formatDate(activity.date))\n⏰ \(activity.time)\n\nاستمتع بتجربة فريدة! 🌟"])
                    }
                }
                .padding(.horizontal, 40)
                .padding(.top, 8)
                .background(Color("background"))

                Spacer()
            }
        }
        .navigationBarHidden(true)
        .fullScreenCover(isPresented: $navigateToCalendar) {
            MainTabView(initialTab: 1)
        }
    }

    // Helper functions
    func dayString(from date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "d"
        return formatter.string(from: date)
    }

    func monthString(from date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en")
        formatter.dateFormat = "MMM"
        return formatter.string(from: date)
    }

    func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ar")
        formatter.dateFormat = "d MMMM yyyy"
        return formatter.string(from: date)
    }

    func scheduleActivity() {
        // تنسيق الوقت من التاريخ المحدد
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ar")
        formatter.timeStyle = .short
        let formattedTime = formatter.string(from: selectedDate)

        // إنشاء نسخة من النشاط مع التاريخ المحدد
        let savedActivity = Activity(
            id: UUID(), // ID جديد لكل جدولة
            title: activity.title,
            category: activity.category,
            date: selectedDate, // استخدام التاريخ المحدد
            time: formattedTime,
            location: activity.location,
            duration: activity.duration,
            isRecurring: activity.isRecurring,
            participants: activity.participants,
            icon: activity.icon,
            image: activity.image,
            isSaved: true
        )

        // إضافة النشاط إلى ActivityManager
        activityManager.activities.append(savedActivity)
        activityManager.saveActivities()

        // الانتقال إلى CalendarView
        navigateToCalendar = true
    }

    func toggleFavorite() {
        isFavorite.toggle()

        // البحث عن النشاط في ActivityManager وتحديث حالة isSaved
        if let index = activityManager.activities.firstIndex(where: { $0.id == activity.id }) {
            activityManager.activities[index].isSaved = isFavorite
            activityManager.saveActivities()
        } else if isFavorite {
            // إذا لم يكن النشاط موجوداً وتم الضغط على القلب، نضيفه
            let savedActivity = Activity(
                id: activity.id,
                title: activity.title,
                category: activity.category,
                date: activity.date,
                time: activity.time,
                location: activity.location,
                duration: activity.duration,
                isRecurring: activity.isRecurring,
                participants: activity.participants,
                icon: activity.icon,
                image: activity.image,
                isSaved: true
            )
            activityManager.activities.append(savedActivity)
            activityManager.saveActivities()
        }
    }

    func getActivityDescription(for title: String) -> String {
        let descriptions: [String: String] = [
            // الأنشطة الرياضية
            "تعلّم السباحة": "تعلم فن السباحة واستمتع بالماء! نشاط رياضي مميز يساعدك على تحسين لياقتك البدنية وبناء قوتك العضلية. مناسب لجميع الأعمار والمستويات، سواء كنت مبتدئاً أو تريد تطوير مهاراتك.",

            "ركوب الدراجات": "استرخِ بنسيم الهواء واستمتع بالطبيعة من حولك! ركوب الدراجة ليس مجرد رياضة، بل تجربة فريدة تجمع بين اللياقة البدنية والاستكشاف. استمتع بإيقاع المدينة واكتشف أماكن جديدة بطريقة صحية وممتعة.",

            // الأنشطة الفنية
            "الرسم بالألوان": "عبّر عن إبداعك بالألوان! نشاط فني رائع يساعدك على الاسترخاء وتفريغ طاقتك الإبداعية. تعلم تقنيات جديدة في الرسم والتلوين، واكتشف موهبتك الفنية في بيئة داعمة وملهمة.",

            " تعلم البيانو": "اكتشف عالم الموسيقى من خلال تعلم البيانو! رحلة موسيقية ممتعة تنمي مهاراتك وتزيد من تركيزك. مناسب للمبتدئين والمحترفين، حيث ستتعلم العزف على أجمل المقطوعات الموسيقية.",

            // الأنشطة الاجتماعية
            " زيارة مؤتمر": "وسّع مداركك وتعرّف على أشخاص جدد! فرصة رائعة لحضور مؤتمر ملهم، التعلم من الخبراء، وبناء شبكة علاقات مهنية واجتماعية قيّمة. استثمر في نفسك وطوّر معارفك.",

            "نادٍي قراءة": "انضم لمجتمع القراء المتحمسين! شارك شغفك بالكتب، ناقش الأفكار، وتبادل الآراء مع محبي القراءة. تجربة ثقافية غنية تفتح لك آفاقاً جديدة وتعزز مهارات التفكير النقدي.",

            // الألعاب
            "بطولة فيفا ": "استعد للمنافسة الحماسية! شارك في بطولة فيفا المثيرة واختبر مهاراتك ضد لاعبين آخرين. فرصة رائعة للمتعة والتحدي وتكوين صداقات جديدة مع محبي الألعاب الرياضية.",

            " شطرنج": "تحدَّ عقلك وطوّر استراتيجياتك! الشطرنج لعبة العقول التي تنمي التفكير الاستراتيجي والتخطيط المسبق. مناسبة لجميع الأعمار، حيث يمكنك تعلم تكتيكات جديدة وتحسين مهاراتك.",

            // الأنشطة الثقافية
            "زيارة قصر المصمك": "اكتشف تاريخ المملكة العريق! زيارة تراثية لقصر المصمك التاريخي، حيث ستتعرف على قصة تأسيس المملكة وتستكشف معالم تاريخية فريدة. تجربة ثقافية تعليمية لا تُنسى.",

            "تعلم لغة الاسبانية": "افتح أبواب ثقافة جديدة! تعلم اللغة الإسبانية وتواصل مع ملايين الناطقين بها حول العالم. رحلة لغوية ممتعة تعزز فرصك المهنية وتوسع آفاقك الثقافية.",

            // القراءة
            "قراءة كتاب لأنك الله": "رحلة روحانية عميقة مع كتاب 'لأنك الله'! اكتشف معاني جديدة وتأمل في أسماء الله الحسنى. كتاب ملهم يجدد الإيمان ويعمق الصلة بالخالق.",

            "قراءة كتاب الرحلة المكلية ": "عش رحلة إيمانية مؤثرة! كتاب يأخذك في رحلة روحانية عميقة إلى بيت الله الحرام. قصص ملهمة وتجارب حقيقية تثري روحك وتقربك من الله.",

            // الطهي
            "تجربه صنع السينابون": "حلوى شهية بيديك! تعلم صنع السينابون الطازج بخطوات سهلة. نشاط ممتع يجمع بين المتعة والإبداع، وستستمتع بالنتيجة اللذيذة مع عائلتك وأصدقائك.",

            "أطباق صحية": "طعام صحي ولذيذ! تعلم إعداد وجبات صحية متوازنة تغذي جسمك وعقلك. اكتشف وصفات جديدة وتقنيات طهي تحافظ على القيمة الغذائية وتمنحك طاقة وحيوية."
        ]

        return descriptions[title] ?? "استمتع بتجربة فريدة ومميزة في هذا النشاط! فرصة رائعة للتعلم والنمو واكتساب مهارات جديدة. انضم إلينا واصنع ذكريات لا تُنسى."
    }
}

#Preview {
    DetailPage(activity: Activity(
        title: "التنزه بالدراجة",
        category: "الرياضة",
        date: Date(),
        time: "٧ مساءً - ٨ مساءً",
        location: nil,
        duration: "ساعة واحدة",
        isRecurring: false,
        participants: 1,
        icon: "bicycle",
        isSaved: true
    ))
}

// Share Sheet للمشاركة على واتساب، رسائل، وغيرها
struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]
    
    func makeUIViewController(context: Context) -> UIActivityViewController {
        let controller = UIActivityViewController(activityItems: items, applicationActivities: nil)
        return controller
    }
    
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}
