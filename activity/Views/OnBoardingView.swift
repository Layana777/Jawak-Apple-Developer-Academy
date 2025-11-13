import SwiftUI

// MARK: - Onboarding Flow
struct OnboardingView: View {
    @StateObject private var user = User(name: "", favoriteCategories: [])
    @State private var currentPage = 0
    @Binding var isOnboardingComplete: Bool
    
    var body: some View {
        ZStack {
            Color(.systemGroupedBackground)
                           .ignoresSafeArea()
            
            TabView(selection: $currentPage) {
                SplashScreen(currentPage: $currentPage)
                    .tag(0)
                
                NamePage(user: user, currentPage: $currentPage)
                    .tag(1)
                
                CategorySelectionPage(user: user, currentPage: $currentPage, isOnboardingComplete: $isOnboardingComplete)
                    .tag(2)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .animation(.easeInOut, value: currentPage)
        }
    }
}

// MARK: - Splash Screen
struct SplashScreen: View {
    @Binding var currentPage: Int
    @State private var scale: CGFloat = 0.7
    @State private var opacity = 0.0
    
    var body: some View {
        ZStack {
            Color("Background")
                .ignoresSafeArea()
            
            Image("Splash")
                .resizable()
                .scaledToFit()
                .frame(width: 300, height: 300)
                .scaleEffect(scale)
                .opacity(opacity)
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.6)) {
                scale = 1.0
                opacity = 1.0
            }
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
                withAnimation(.easeInOut(duration: 0.5)) {
                    currentPage = 1
                }
            }
        }
    }
}

// MARK: - Name Page
struct NamePage: View {
    @ObservedObject var user: User
    @Binding var currentPage: Int
    @State private var userName: String = ""
    
    var body: some View {
        ZStack {
            Color("Background")
                .ignoresSafeArea()
            
            VStack(spacing: 30) {
                Spacer()
                
                Text("مرحباً ! أدخل اسمك الكريم")
                    .font(.system(size: 20))
                    .fontWeight(.semibold)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
                
                TextField("", text: $userName)
                    .font(.system(size: 18))
                    .multilineTextAlignment(.center)
                    .padding()
                    .frame(height: 47)
                    .background(Color.white)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color("Purple"), lineWidth: 2)
                    )
                    .cornerRadius(12)
                    .padding(.horizontal, 40)
                    .environment(\.layoutDirection, .rightToLeft)
                
                Spacer()
                
                Button(action: {
                    if !userName.isEmpty {
                        user.name = userName
                        withAnimation {
                            currentPage = 2
                        }
                    }
                }) {
                    Text("التالي")
                        .font(.system(size: 18))
                        .fontWeight(.semibold)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 47)
                        .background(userName.isEmpty ? Color.gray : Color("Purple"))
                        .cornerRadius(12)
                }
                .disabled(userName.isEmpty)
                .padding(.horizontal, 40)
                .padding(.bottom, 50)
            }
        }
        .environment(\.layoutDirection, .rightToLeft)
    }
}

// MARK: - Category Selection Page
struct CategorySelectionPage: View {
    @ObservedObject var user: User
    @Binding var currentPage: Int
    @Binding var isOnboardingComplete: Bool
    @State private var selectedCategories: Set<String> = []
    
    let categories = ["رياضية", "الفنية والإبداعية", "الاجتماعية", "الألعاب الإلكترونية", "الثقافية", "الطهي", "القراءة"]
    
    var body: some View {
        ZStack {
            Color("Background")
                .ignoresSafeArea()
            
            VStack(spacing: 40) {
                Spacer()
                
                // Header Text
                Text("أختر اهتماماتك  لاكتشاف أنشطة\nجديدة ستستمتع بها")
                    .font(.system(size: 22))
                    .fontWeight(.semibold)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
                    .environment(\.layoutDirection, .rightToLeft)
                
                // Categories Flow Layout
                VStack(spacing: 12) {
                    // Row 1
                    HStack(spacing: 12) {
                        CategoryPillButton(
                            title: "الاجتماعية",
                            isSelected: selectedCategories.contains("الاجتماعية")
                        ) {
                            toggleCategory("الاجتماعية")
                        }
                        
                        CategoryPillButton(
                            title: "الفنية والإبداعية",
                            isSelected: selectedCategories.contains("الفنية والإبداعية")
                        ) {
                            toggleCategory("الفنية والإبداعية")
                        }
                        
                        CategoryPillButton(
                            title: "رياضية",
                            isSelected: selectedCategories.contains("رياضية")
                        ) {
                            toggleCategory("رياضية")
                        }
                    }
                    
                    // Row 2
                    HStack(spacing: 12) {
                        CategoryPillButton(
                            title: "الثقافية",
                            isSelected: selectedCategories.contains("الثقافية")
                        ) {
                            toggleCategory("الثقافية")
                        }
                        
                        CategoryPillButton(
                            title: "الألعاب الإلكترونية",
                            isSelected: selectedCategories.contains("الألعاب الإلكترونية")
                        ) {
                            toggleCategory("الألعاب الإلكترونية")
                        }
                    }
                    
                    // Row 3
                    HStack(spacing: 12) {
                        CategoryPillButton(
                            title: "الطهي",
                            isSelected: selectedCategories.contains("الطهي")
                        ) {
                            toggleCategory("الطهي")
                        }
                        
                        CategoryPillButton(
                            title: "القراءة",
                            isSelected: selectedCategories.contains("القراءة")
                        ) {
                            toggleCategory("القراءة")
                        }
                    }
                }
                .padding(.horizontal, 20)
                .environment(\.layoutDirection, .rightToLeft)
                
                Spacer()
                
                // Next Button
                Button(action: {
                    saveAndContinue()
                }) {
                    Text("التالي")
                        .font(.system(size: 18))
                        .fontWeight(.semibold)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(selectedCategories.isEmpty ? Color.gray : Color("Purple"))
                        )
                }
                .disabled(selectedCategories.isEmpty)
                .padding(.horizontal, 40)
                .padding(.bottom, 50)
            }
        }
        .environment(\.layoutDirection, .rightToLeft)
        .onAppear {
            selectedCategories = Set(user.favoriteCategories)
        }
    }
    
    private func toggleCategory(_ category: String) {
        if selectedCategories.contains(category) {
            selectedCategories.remove(category)
        } else {
            selectedCategories.insert(category)
        }
    }
    
    private func saveAndContinue() {
        // Save categories to user model
        user.favoriteCategories = Array(selectedCategories)

        // Save to UserManager (which handles UserDefaults)
        UserManager.shared.saveUserData(name: user.name, categories: user.favoriteCategories)

        // Mark onboarding as complete
        withAnimation {
            isOnboardingComplete = true
        }
    }
}

// MARK: - Category Pill Button
struct CategoryPillButton: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 16))
                .fontWeight(.medium)
                .foregroundColor(isSelected ? Color("Purple") : .primary)
                .padding(.horizontal, 20)
                .padding(.vertical, 14)
                .frame(height: 48)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(isSelected ? Color("Purple").opacity(0.15) : Color.white)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(isSelected ? Color("Purple") : Color.gray.opacity(0.3), lineWidth: 1.5)
                        )
                )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Preview
struct OnboardingView_Previews: PreviewProvider {
    static var previews: some View {
        OnboardingView(isOnboardingComplete: .constant(false))
            .environment(\.layoutDirection, .rightToLeft)
    }
}
