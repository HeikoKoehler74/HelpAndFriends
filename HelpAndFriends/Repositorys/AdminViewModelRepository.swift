//
//  AdminViewModelRepository.swift
//  HelpAndFriends
//
//  Created by Heiko Köhler on 28.04.25.
//

import FirebaseAuth
import FirebaseFirestore

protocol AdminViewModelRepositoryProtocol {
    func getAllUsers() async throws -> [FirestoreUser]
    func bannUser(userId: String) async throws
    func getUserDetails(userId: String) async throws -> FirestoreUser?
    func findUserByUsername(username: String) async throws -> FirestoreUser?
}

class AdminViewModelRepository: AdminViewModelRepositoryProtocol {
    private let auth = Auth.auth()
    private let database = Firestore.firestore()
    
    func getAllUsers() async throws -> [FirestoreUser] {
        let snapshot = try await database.collection("users").getDocuments()
        return try snapshot.documents.compactMap { document in
            try document.data(as: FirestoreUser.self)
        }
    }
    
    func bannUser(userId: String) async throws {
        let userRef = database.collection("users").document(userId)
        let userDoc = try await userRef.getDocument()
        guard let isCurrentlyBanned = userDoc.data()?["isAccountBanned"] as? Bool else{
            return
        }
        try await userRef.updateData(["isAccountBanned": !isCurrentlyBanned])
    }
    
    func getUserDetails(userId: String) async throws -> FirestoreUser? {
        return try await withCheckedThrowingContinuation { continuation in
            database.collection("users").document(userId).getDocument { snapshot, error in
                if let error = error {
                    continuation.resume(throwing: error)
                    return
                }
                
                guard let snapshot = snapshot, snapshot.exists else {
                    continuation.resume(returning: nil)
                    return
                }
                
                do {
                    let user = try snapshot.data(as: FirestoreUser.self)
                    continuation.resume(returning: user)
                } catch {
                    continuation.resume(throwing: error)
                }
            }
        }
    }
    
    func findUserByUsername(username: String) async throws -> FirestoreUser? {
        let snapshot = try await database.collection("users")
            .whereField("userName", isEqualTo: username)
            .limit(to: 1)
            .getDocuments()
        return try snapshot.documents.first?.data(as: FirestoreUser.self)
    }
    
}
