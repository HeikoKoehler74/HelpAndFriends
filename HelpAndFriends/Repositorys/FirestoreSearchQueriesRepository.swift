//
//  SearchQueriesRepository.swift
//  HelpAndFriends
//
//  Created by Heiko Köhler on 30.04.25.
//

import FirebaseAuth
import FirebaseFirestore

protocol SearchQueriesRepositoryProtocol {
    func fetchAllSearchQueries() async throws -> [FirestoreSearchQueries]
    func fetchSearchQueries(forUserID userID: String) async throws -> [FirestoreSearchQueries]
    func fetchFavoriteSearchQueries(forUserWithID userID: String, favoriteIDs: [String]) async throws -> [FirestoreSearchQueries]
    func saveSearchQuery(_ searchQuery: FirestoreSearchQueries) async throws
    func deleteSearchQuery(queryID: String) async throws
    func fetchSearchQueriesInUserSquare(userId: String) async throws -> [FirestoreSearchQueries]
    func updateSearchQueryViews(searchQueryId: String, newViewCount: Int) async throws
    func updateSearchQueryExpirationDate(searchQueryId: String, newExpirationDate: Date) async throws
    func updateSearchQuery(query: FirestoreSearchQueries) async throws
    
}

class FirestoreSearchQueriesRepository: SearchQueriesRepositoryProtocol {
    private let db = Firestore.firestore()
    private let collectionName = "searchQueries"
    
    func fetchAllSearchQueries() async throws -> [FirestoreSearchQueries] {
        return try await db.collection(collectionName).getDocuments().documents.compactMap { document in
            try document.data(as: FirestoreSearchQueries.self)
        }
    }
    
    func fetchSearchQueries(forUserID userID: String) async throws -> [FirestoreSearchQueries] {
        return try await db.collection(collectionName)
            .whereField("userID", isEqualTo: userID)
            .getDocuments().documents.compactMap { document in
                try document.data(as: FirestoreSearchQueries.self)
            }
    }
    
    func fetchFavoriteSearchQueries(forUserWithID userID: String, favoriteIDs: [String]) async throws -> [FirestoreSearchQueries] {
        guard !favoriteIDs.isEmpty else {
            return []
        }
        return try await db.collection(collectionName)
            .whereField(FieldPath.documentID(), in: favoriteIDs)
            .getDocuments().documents.compactMap { document in
                try document.data(as: FirestoreSearchQueries.self)
            }
    }
    
    func fetchSearchQueriesInUserSquare(userId: String) async throws -> [FirestoreSearchQueries] {
        let db = Firestore.firestore()
        
        guard let userDocument = try await db.collection("users").document(userId).getDocument().data(),
              let minLat = userDocument["minLatitude"] as? Double,
              let maxLat = userDocument["maxLatitude"] as? Double,
              let minLon = userDocument["minLongitude"] as? Double,
              let maxLon = userDocument["maxLongitude"] as? Double else {
            throw NSError(domain: "Fehler beim Abrufen der Benutzer-Suchgrenzen", code: -2)
        }
        
        let snapshot = try await db.collection("searchQueries")
            .whereField("latitude", isGreaterThanOrEqualTo: minLat)
            .whereField("latitude", isLessThanOrEqualTo: maxLat)
            .whereField("longitude", isGreaterThanOrEqualTo: minLon)
            .whereField("longitude", isLessThanOrEqualTo: maxLon)
            .getDocuments()
        
        return snapshot.documents.compactMap { document in
            try? document.data(as: FirestoreSearchQueries.self)
        }
    }
    
    func saveSearchQuery(_ searchQuery: FirestoreSearchQueries) async throws {
        do {
            let documentReference = try db.collection(collectionName).addDocument(from: searchQuery)
            let documentID = documentReference.documentID
            try await documentReference.updateData(["id": documentID])
        } catch {
            throw error
        }
    }
    
    func deleteSearchQuery(queryID: String) async throws {
        do {
            try await db.collection(collectionName).document(queryID).delete()
        } catch {
            throw error
        }
    }
    
    func updateSearchQueryViews(searchQueryId: String, newViewCount: Int) async throws {
        do {
            try await db.collection(collectionName).document(searchQueryId).updateData(["searchViews": newViewCount])
        } catch {
            throw error
        }
    }
    
    func updateSearchQueryExpirationDate(searchQueryId: String, newExpirationDate: Date) async throws {
        do {
            try await db.collection(collectionName).document(searchQueryId).updateData(["searchExpirationDate": newExpirationDate])
        } catch {
            throw error
        }
    }
    
    func updateSearchQuery(query: FirestoreSearchQueries) async throws {
        guard let queryID = query.id else {
            throw NSError(domain: "FirestoreError", code: -1, userInfo: [NSLocalizedDescriptionKey: "Ungültige Suchanfrage-ID"])
        }
        do {
            let data: [String: Any] = try Firestore.Encoder().encode(query)
                .filter { $0.key != "id" }
            
            try await db.collection(collectionName).document(queryID).updateData(data)
        } catch {
            throw error
        }
    }
}
