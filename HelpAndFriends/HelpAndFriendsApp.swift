//
//  HelpAndFriendsApp.swift
//  HelpAndFriends
//
//  Created by Heiko Köhler on 22.04.25.
//

import SwiftUI
import FirebaseCore
import FirebaseAuth

@main
struct HelpAndFriendsApp: App {
    @StateObject private var loginViewModel = LoginViewModel()
    @StateObject private var registerViewModel = RegisterViewModel()
    @State private var initialProfileHasUnsavedChanges: Bool = false
    
    @StateObject var unreadMessageCounter = UnreadMessageCounter()
    @StateObject var chatService = ChatService()
    
    @UIApplicationDelegateAdaptor(AppDelegate.self) private var delegate
    @AppStorage("hasCheckedDoNotShowAgain") var hasCheckedDoNotShowAgain: Bool = false
    @State private var showOnboardingViewInternally: Bool
    
    init() {
        FirebaseConfiguration.shared.setLoggerLevel(.min)
        FirebaseApp.configure()
        _showOnboardingViewInternally = State(initialValue: !_hasCheckedDoNotShowAgain.wrappedValue)
    }
    
    var body: some Scene {
        WindowGroup {
            ZStack {
                if loginViewModel.isUserLoggedIn {
                    if loginViewModel.shouldNavigateToProfile {
                        ProfilView(hasUnsavedChanges: $initialProfileHasUnsavedChanges)
                    } else {
                        NavigatorView()
                    }
                } else {
                    if showOnboardingViewInternally {
                        OnboardingView(
                            showOnboarding: $showOnboardingViewInternally,
                            doNotShowAgain: $hasCheckedDoNotShowAgain
                        )
                        .environmentObject(loginViewModel)
                    } else {
                        LoginView()
                    }
                }
            }
            .environmentObject(loginViewModel)
            .environmentObject(registerViewModel)
            .environmentObject(unreadMessageCounter)
            .environmentObject(chatService)
        }
    }
}
class AppDelegate: NSObject, UIApplicationDelegate, UNUserNotificationCenterDelegate {
    
    // MARK: - UIApplicationDelegate
    
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey : Any]? = nil) -> Bool {
        UNUserNotificationCenter.current().delegate = self
        return true
    }
    
    // MARK: - UNUserNotificationCenterDelegate
    
    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification) async -> UNNotificationPresentationOptions {
        [.banner]
    }
}
