//
//  UserRepository.swift
//  HelpAndFriends
//
//  Created by Heiko Köhler on 30.04.25.
//

import FirebaseFirestore

protocol UserRepositoryProtocol {
    func fetchUser(withUID uid: String) async throws -> FirestoreUser?
    func updateUser(_ user: FirestoreUser) async throws
    func updateUserFavorite(userID: String, searchQueryID: String, shouldAdd: Bool) async throws
}

class UserRepository: UserRepositoryProtocol {
    private let db = Firestore.firestore()
    private let collectionName = "users"
    
    func fetchUser(withUID uid: String) async throws -> FirestoreUser? {
        let document = try await db.collection(collectionName).document(uid).getDocument()
        return try document.data(as: FirestoreUser.self)
    }
    
    func updateUser(_ user: FirestoreUser) async throws {
        let uid = user.id
        var data: [String: Any] = [:]
        
        data["favoriteSearchQueryIDs"] = user.favoriteSearchQueryIDs
        
        try await db.collection(collectionName).document(uid).updateData(data)
    }
    
    func updateUserFavorite(userID: String, searchQueryID: String, shouldAdd: Bool) async throws {
        let userDocument = db.collection(collectionName).document(userID)
        let updateOperation: [String: Any]
        
        if shouldAdd {
            updateOperation = ["favoriteSearchQueryIDs": FieldValue.arrayUnion([searchQueryID])]
        } else {
            updateOperation = ["favoriteSearchQueryIDs": FieldValue.arrayRemove([searchQueryID])]
        }
        
        try await userDocument.updateData(updateOperation)
    }
}
