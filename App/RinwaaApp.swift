import SwiftUI

@main
struct RinwaaApp: App {
    @StateObject private var model = AppModel()
    @Environment(\.scenePhase) private var scenePhase

    var body: some Scene {
        WindowGroup {
            RootView().environmentObject(model)
                .environment(\.layoutDirection, model.language.direction)
                .environment(\.locale, model.language.locale)
                .tint(Palette.actionTint)
                .onChange(of: scenePhase) { _, phase in
                    if phase != .active { model.clearSession() }
                }
        }
    }
}

struct RootView: View {
    @EnvironmentObject private var model: AppModel
    var body: some View {
        TabView {
            SearchView().tabItem { Label(model.text("البحث", "Search"), systemImage: "magnifyingglass") }.accessibilityIdentifier("searchTab")
            CallerIDView().tabItem { Label(model.text("المكالمات", "Caller ID"), systemImage: "phone.badge.waveform") }.accessibilityIdentifier("callerIDTab")
            PrivacyView().tabItem { Label(model.text("خصوصيتك", "Privacy"), systemImage: "hand.raised") }.accessibilityIdentifier("privacyTab")
        }
        .toolbarBackground(.visible, for: .tabBar)
    }
}
