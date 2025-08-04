//
//  AdminViewModel.swift
//  HelpAndFriends
//
//  Created by Heiko Köhler on 28.04.25.
//
import FirebaseAuth
import SwiftUI
import FirebaseFirestore
import UserNotifications

@MainActor
class AdminViewModel: ObservableObject {
    @Published var users: [FirestoreUser] = []
    @Published var errorMessage: String?
    @Published var isLoading = false
    @Published var selectedUser: FirestoreUser?
    @Published var showingAlert = false
    @Published var userToBanned: String?
    @Published var searchTerm: String = ""
    @Published var searchedUser: FirestoreUser?
    @Published var isSearching: Bool = false
    @Published var searchErrorMessage: String?
    
    private let adminRepo: AdminViewModelRepositoryProtocol
    private let userRepo: UserRepositoryProtocol
    
    init(adminRepo: AdminViewModelRepositoryProtocol = AdminViewModelRepository(),
         userRepo: UserRepositoryProtocol = UserRepository()) {
        self.adminRepo = adminRepo
        self.userRepo = userRepo
    }
    
    func loadUsers() async {
        isLoading = true
        errorMessage = nil
        do {
            users = try await adminRepo.getAllUsers()
        } catch {
            errorMessage = "Fehler beim Laden der Benutzer: \(error.localizedDescription)"
        }
        isLoading = false
    }
    
    func showUserDetails(user: FirestoreUser) {
        self.selectedUser = user
    }
    
    func initiateUserDisable(userId: String) {
        userToBanned = userId
        showingAlert = true
    }
    
    func bannUser() async {
        guard let userId = userToBanned else { return }
        isLoading = true
        errorMessage = nil
        do {
            try await adminRepo.bannUser(userId: userId)
            if let index = users.firstIndex(where: { $0.id == userId }) {
                users[index].isAccountBanned.toggle()
            }
            if searchedUser?.id == userId {
                searchedUser?.isAccountBanned.toggle()
            }
        } catch {
            errorMessage = "Fehler beim Sperren/Entsperren des Benutzers: \(error.localizedDescription)"
        }
        isLoading = false
        userToBanned = nil
        showingAlert = false
    }
    
    private func sendBannedUserNotification(toUserId: String) async {
        let center = UNUserNotificationCenter.current()
        let authStatus = await center.notificationSettings().authorizationStatus
        
        if authStatus == .denied {
            return
        }
        guard let userId = userToBanned, let userIndex = users.firstIndex(where: { $0.id == userId }) else {
            return
        }
        let isCurrentlyBanned = users[userIndex].isAccountBanned
        
        let content = UNMutableNotificationContent()
        content.title = isCurrentlyBanned ? "Dein Konto wurde gesperrt" : "Dein Konto wurde entsperrt"
        content.body = isCurrentlyBanned ? "Dein Konto wurde aufgrund eines Verstoßes gegen unsere Nutzungsbedingungen gesperrt. Für weitere Informationen kontaktiere bitte den Support." : "Dein Konto wurde entsperrt. Du kannst dich jetzt wieder anmelden."
        content.sound = .default
        
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
        let request = UNNotificationRequest(identifier: "bannedUser-\(toUserId)", content: content, trigger: trigger)
        
        do {
            try await center.add(request)
        } catch {
            errorMessage = "Fehler beim Senden der Benachrichtigung: \(error.localizedDescription)"
        }
    }
    
    func fetchUserDetails(userId: String) async {
        isLoading = true
        errorMessage = nil
        do {
            if let user = try await adminRepo.getUserDetails(userId: userId) {
                self.selectedUser = user
            } else {
                errorMessage = "Benutzerdetails nicht gefunden."
            }
        } catch {
            errorMessage = "Fehler beim Abrufen der Benutzerdetails: \(error.localizedDescription)"
        }
        isLoading = false
    }
    
    func resetData() {
        users = []
        isLoading = false
        errorMessage = nil
        showingAlert = false
        userToBanned = nil
        selectedUser = nil
        searchTerm = ""
        searchedUser = nil
        isSearching = false
        searchErrorMessage = nil
    }
    
    func searchUserByUsername() async {
        guard !searchTerm.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            searchedUser = nil
            searchErrorMessage = nil
            return
        }
        
        isSearching = true
        searchErrorMessage = nil
        searchedUser = nil
        do {
            self.searchedUser = try await adminRepo.findUserByUsername(username: searchTerm)
            
            if searchedUser == nil {
                searchErrorMessage = "Keinen User mit Name \"\(searchTerm)\" gefunden."
            }
            
        } catch {
            searchErrorMessage = "Fehler bei der Benutzersuche: \(error.localizedDescription)"
        }
        isSearching = false
    }
}
