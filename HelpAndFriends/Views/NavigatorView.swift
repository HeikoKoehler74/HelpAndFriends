//
//  NavigationView.swift
//  Abschlussprojekt
//
//  Created by Heiko Köhler on 13.04.25.
//

import SwiftUI
import FirebaseAuth
import FirebaseFirestore

struct NavigatorView: View {
    @State var selection = "Home"
    @EnvironmentObject private var loginViewModel: LoginViewModel
    @EnvironmentObject var chatService: ChatService
    @EnvironmentObject var unreadMessageCounter: UnreadMessageCounter
    @State private var profileHasUnsavedChanges: Bool = false
    @State private var showingTabChangeAlert: Bool = false
    @State private var pendingTabSelection: String?
    
    var body: some View {
        ZStack {
            TabView(selection: $selection){
                Tab("Home", systemImage: "house.fill", value: "Home") {
                    NavigationStack {
                            HomeView(viewModel: HomeViewModel(
                                userRepository: UserRepository(),
                                searchQueryRepository: FirestoreSearchQueriesRepository()
                            ))
                    }
                }
                Tab("For You", systemImage: "star.fill", value: "For You") {
                    NavigationStack {
                            SearchView()
                    }
                }
                Tab("Nachrichten", systemImage: "ellipsis.message", value: "Nachrichten") {
                    NavigationStack {
                            ChatListView()
                    }
                }
                .badge(unreadMessageCounter.count)
                
                Tab("Profil", systemImage: "person.text.rectangle", value: "Profil") {
                        ProfilView(hasUnsavedChanges: $profileHasUnsavedChanges)
                }
                if let user = loginViewModel.user, user.role == "admin" {
                    Tab("Admin", systemImage: "gearshape.2", value: "Admin") {
                        NavigationStack {
                            ZStack {
                                BackgroundView()
                                AdminView()
                            }
                        }
                    }
                }
            }
            .onChange(of: selection) { oldTab, newTab in
                if oldTab == "Profil" && profileHasUnsavedChanges {
                    showingTabChangeAlert = true
                    pendingTabSelection = newTab
                    selection = oldTab
                }
            }
            .alert(isPresented: $showingTabChangeAlert) {
                Alert(
                    title: Text("Ungespeicherte Änderungen"),
                    message: Text("Du hast Änderungen im Profil vorgenommen, die noch nicht gespeichert wurden. Möchtest du den Tab wechseln, ohne zu speichern?"),
                    primaryButton: .destructive(Text("Ohne Speichern fortfahren")) {
                        if let targetTab = pendingTabSelection {
                            selection = targetTab
                            profileHasUnsavedChanges = false
                        }
                        pendingTabSelection = nil
                    },
                    secondaryButton: .cancel(Text("Abbrechen")) {
                        showingTabChangeAlert = false
                        pendingTabSelection = nil
                    }
                )
            }
            .onAppear {
                chatService.setUnreadCounter(unreadMessageCounter)
                
                if let currentUser = Auth.auth().currentUser {
                    chatService.listenForUnreadMessagesCount(forUserID: currentUser.uid)
                    chatService.markMessagesAsDelivered(forUserID: currentUser.uid)
                } else {
                    unreadMessageCounter.count = 0
                }
            }
        }
    }
}




#Preview {
    NavigatorView()
        .environmentObject(LoginViewModel())
        .environmentObject(ChatService())
        .environmentObject(UnreadMessageCounter())
}
