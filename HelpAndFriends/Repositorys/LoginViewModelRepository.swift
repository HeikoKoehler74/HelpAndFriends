//
//  LoginViewModelRepository.swift
//  HelpAndFriends
//
//  Created by Heiko Köhler on 22.04.25.
//

import FirebaseAuth
import FirebaseFirestore

protocol LoginViewModelRepositoryProtocol {
    func signInUser(withEmail email: String, password: String) async throws -> String
    func readUser(userId: String) async throws -> FirestoreUser?
    func checkFirstLogin(userId: String) async throws -> Bool
    func setFirstLoginCompleted(userId: String) async throws
}

class LoginViewModelRepository: LoginViewModelRepositoryProtocol {
    private let auth = Auth.auth()
    private let database = Firestore.firestore()
    
    func signInUser(withEmail email: String, password: String) async throws -> String {
        let result = try await auth.signIn(withEmail: email, password: password)
        return result.user.uid
    }
    
    func readUser(userId: String) async throws -> FirestoreUser? {
        let document = try await database.collection("users").document(userId).getDocument()
        return try document.data(as: FirestoreUser.self)
    }
    
    func checkFirstLogin(userId: String) async throws -> Bool {
        let document = try await database.collection("users").document(userId).getDocument()
        if let data = document.data(), let isFirstLogin = data["isFirstLogin"] as? Bool {
            return isFirstLogin
        }
        return true
    }
    
    func setFirstLoginCompleted(userId: String) async throws {
        try await database.collection("users").document(userId).updateData(["isFirstLogin": false])
    }
}
