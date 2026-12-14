import SwiftUI

@main
struct AmexPlatinumApp: App {
    @State private var store = UsageStore()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(store)
                .tint(Theme.ink)
        }
    }
}
