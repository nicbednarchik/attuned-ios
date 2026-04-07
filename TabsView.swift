import SwiftUI

struct BottomTabBarModifier: ViewModifier {
    func body(content: Content) -> some View {
        if #available(iOS 18.0, *) {
            content.tabViewStyle(.tabBarOnly)
        } else {
            content
        }
    }
}

struct TabsView: View {
    @EnvironmentObject var router: Router

    var body: some View {
        TabView(selection: $router.tab) {
            TimerScreen()
                .tabItem { Label("Timer", systemImage: "clock.fill") }
                .tag(0)

            HomeScreen()
                .tabItem { Label("Study Modes", systemImage: "book.fill") }
                .tag(1)

            FollowUpScreen()
                .tabItem { Label("Questions", systemImage: "questionmark.circle.fill") }
                .tag(2)
        }
        .modifier(BottomTabBarModifier())
        .tint(Theme.accent)
    }
}

#Preview("Tabs") {
    TabsView()
        .environmentObject(Router())
        .environmentObject(FollowUpVM())
        .environmentObject(TimerVM())
}
