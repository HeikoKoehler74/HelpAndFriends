//
//  RegisterViewModelRepository.swift
//  HelpAndFriends
//
//  Created by Heiko Köhler on 22.04.25.
//

import FirebaseAuth
import FirebaseFirestore

protocol RegisterViewModelRepositoryProtocol {
    func createUser(withEmail email: String, password: String) async throws -> String
    func createFirestoreUser(userId: String, email: String) async throws
}

class RegisterViewModelRepository: RegisterViewModelRepositoryProtocol {
    private let auth = Auth.auth()
    private let database = Firestore.firestore()
    
    func createUser(withEmail email: String, password: String) async throws -> String {
        let result = try await auth.createUser(withEmail: email, password: password)
        return result.user.uid
    }
    
    func createFirestoreUser(userId: String, email: String) async throws {
        let newUser = FirestoreUser(
            id: userId,
            email: email,
            userName: "",
            registrationDate: Date(),
            birthday: Date(),
            isFirstLogin: true,
            role: "user",
            gender: "male",
            searchRadius: 50,
            zipCode: "",
            latitude: 0.0,
            longitude: 0.0,
            minLatitude: 0.0,
            maxLatitude: 0.0,
            minLongitude: 0.0,
            maxLongitude: 0.0,
            city: "",
            country: "",
            osmURL: "",
            isAccountBanned: false,
            favoriteSearchQueryIDs: []
        )
        try database.collection("users").document(userId).setData(from: newUser)
    }
}

