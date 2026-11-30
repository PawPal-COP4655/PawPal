import SwiftUI
import UIKit
import UserNotifications

final class PawPalAppDelegate: NSObject, UIApplicationDelegate, UNUserNotificationCenterDelegate {
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil) -> Bool {
        UNUserNotificationCenter.current().delegate = self
        return true
    }

    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification) async -> UNNotificationPresentationOptions {
        [.banner, .sound]
    }
}

@main
struct PawPalApp: App {
    @UIApplicationDelegateAdaptor(PawPalAppDelegate.self) private var delegate
    @StateObject private var store = PawPalStore()
    @Environment(\.scenePhase) private var scenePhase

    var body: some Scene {
        WindowGroup {
            ContentView(store: store)
                .tint(PawPalColors.darkGreen)
                .preferredColorScheme(.light)
                .task(id: scenePhase) {
                    if scenePhase == .active {
                        await store.restoreReminders()
                    }
                }
        }
    }
}
