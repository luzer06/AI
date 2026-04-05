import SwiftUI

@main
struct EmotionCompanionApp: App {
    @StateObject private var viewModel = CompanionViewModel()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(viewModel)
        }
    }
}
