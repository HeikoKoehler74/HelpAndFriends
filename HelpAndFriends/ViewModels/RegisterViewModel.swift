//
//  RegisterViewModel.swift
//  HelpAndFriends
//
//  Created by Heiko Köhler on 22.04.25.
//

import SwiftUI

@MainActor
class RegisterViewModel: ObservableObject {
    @Published var email = ""
    @Published var password = ""
    @Published var passwordConfirmation = ""
    @Published var errorMessage: String?
    
    private let repository: RegisterViewModelRepositoryProtocol
    
    init(repository: RegisterViewModelRepositoryProtocol = RegisterViewModelRepository()) {
        self.repository = repository
    }
    
    func registerUser() async -> String? {
        errorMessage = nil
        guard !email.isEmpty, email.contains("@") else {
            errorMessage = "Bitte gib eine gültige E-Mail-Adresse ein."
            return nil
        }
        guard !password.isEmpty, password.count >= 6 else {
            errorMessage = "Das Passwort muss mindestens 6 Zeichen lang sein."
            return nil
        }
        guard password == passwordConfirmation else {
            errorMessage = "Die Passwörter stimmen nicht überein."
            return nil
        }
        
        do {
            let userId = try await repository.createUser(withEmail: email, password: password)
            try await repository.createFirestoreUser(userId: userId, email: email)
            return userId
        } catch {
            errorMessage = "Registrierung fehlgeschlagen: \(error.localizedDescription)"
            return nil
        }
    }
    
}
