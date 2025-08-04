//
//  LoginViewModel.swift
//  Abschlussprojekt
//
//  Created by Heiko Köhler on 13.04.25.
//

import FirebaseAuth
import SwiftUI
import FirebaseFirestore

@MainActor
class LoginViewModel: ObservableObject {
    @Published var user: FirestoreUser?
    @Published var errorMessage: String?
    @Published var showAlert: Bool = false
    @Published var alertMessage: String = ""
    
    private let repository: LoginViewModelRepositoryProtocol
    
    var isUserLoggedIn: Bool {
        self.user != nil
    }
    
    var shouldNavigateToProfile: Bool {
        user?.isFirstLogin ?? false
    }
    
    init(repository: LoginViewModelRepositoryProtocol = LoginViewModelRepository()) {
        self.repository = repository
        self.checkLoginState()
    }
    
    func loginUser(withEmail email: String, password: String) {
        errorMessage = nil
        Task {
            do {
                let authUserId = try await repository.signInUser(withEmail: email, password: password)
                let fetchedUser = try await repository.readUser(userId: authUserId)
                if fetchedUser?.isAccountBanned == true {
                    alertMessage = "Dein Konto wurde gesperrt. Bitte kontaktiere den Support."
                    showAlert = true
                    self.user = nil
                    return
                }
                self.user = fetchedUser
            } catch {
                errorMessage = "Login fehlgeschlagen: \(error.localizedDescription)"
            }
        }
    }
    
    private func checkLoginState() {
        if let currentUser = Auth.auth().currentUser {
            Task {
                do {
                    let fetchedUser = try await repository.readUser(userId: currentUser.uid)
                    if fetchedUser?.isAccountBanned == true{
                        alertMessage = "Dein Konto wurde gesperrt. Bitte kontaktiere den Support."
                        showAlert = true
                        try? Auth.auth().signOut()
                        self.user = nil
                        return
                    }
                    self.user = fetchedUser
                } catch {
                    print("Fehler beim Überprüfen des Login-Zustands: \(error)")
                }
            }
        }
    }
    
    func logout() {
        errorMessage = nil
        do {
            try Auth.auth().signOut()
            self.user = nil
        } catch {
            errorMessage = "Abmeldung fehlgeschlagen: \(error.localizedDescription)"
        }
    }
    
    
}
