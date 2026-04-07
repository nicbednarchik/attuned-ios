import SwiftUI

@main
struct AttunedV4: App {
    @AppStorage("onb4") private var onboarded = false
    @StateObject private var router = Router()
    @StateObject private var followUpVM = FollowUpVM()
    @StateObject private var timerVM = TimerVM()

    var body: some Scene {
        WindowGroup {
            if onboarded {
                TabsView()
                    .environmentObject(router)
                    .environmentObject(followUpVM)
                    .environmentObject(timerVM)
            } else {
                OnboardingView(onboarded: $onboarded)
                    .environmentObject(router)
                    .environmentObject(followUpVM)
                    .environmentObject(timerVM)
            }
        }
    }
}
