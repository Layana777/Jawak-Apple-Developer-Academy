import SwiftUI

struct MainTabView: View {
    @State private var selectedTab: Int

    init(initialTab: Int = 0) {
        _selectedTab = State(initialValue: initialTab)
    }

    var body: some View {
        TabView(selection: $selectedTab) {
            NavigationView { ActivityHomeView() }
                .tabItem { Label("الرئيسية", systemImage: "house.fill") }
                .tag(0)
            
            NavigationView { CalendarView() }
                .tabItem { Label("التقويم", systemImage: "calendar") }
                .tag(1)

            NavigationView { Create_activity(selectedTab: $selectedTab) }
                .tabItem { Label("إنشاء نشاط", systemImage: "plus.circle.fill") }
                .tag(2)
            
          
        }
        .tint(Color("Purple"))
        .environment(\.layoutDirection, .rightToLeft)
    }
}



#Preview {
    MainTabView()
}
