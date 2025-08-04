//
//  MyOwnSearchDetailViewModel.swift
//  HelpAndFriends
//
//  Created by Heiko Köhler on 15.05.25.
//

import SwiftUI
import FirebaseAuth
import FirebaseFirestore

@MainActor
class MyOwnSearchDetailViewModel: ObservableObject {
    @Published var searchQuery: FirestoreSearchQueries
    @Published var searchTitle: String = ""
    @Published var searchCategory: String = ""
    @Published var searchMessage: String = ""
    @Published var searchExpirationDate: Date = Date()
    @Published var errorMessage: String?
    
    let categories = ["", "Haustier", "Handwerk", "Hobby", "Freundschaft", "Hilfe", "Sonstiges"]
    
    private let searchQueryRepository: SearchQueriesRepositoryProtocol = FirestoreSearchQueriesRepository()
    
    init(searchQuery: FirestoreSearchQueries) {
        self.searchQuery = searchQuery
        self.loadInitialData()
    }
    
    func loadInitialData() {
        searchTitle = searchQuery.searchTitle
        searchCategory = searchQuery.searchCategory
        searchMessage = searchQuery.searchMessage
        searchExpirationDate = searchQuery.searchExpirationDate
    }
    
    func deactivateSearchQuery(completion: @escaping (String) -> Void) {
        guard let queryID = searchQuery.id else {
            errorMessage = "Fehler: Ungültige Suchanfrage-ID."
            completion("Fehler beim Deaktivieren der Suchanfrage.")
            return
        }
        Task {
            let now = Date()
            do {
                try await searchQueryRepository.updateSearchQueryExpirationDate(searchQueryId: queryID, newExpirationDate: now)
                DispatchQueue.main.async {
                    completion("Suchanfrage wurde deaktiviert.")
                }
            } catch {
                DispatchQueue.main.async {
                    self.errorMessage = "Fehler beim Deaktivieren der Suchanfrage: \(error.localizedDescription)"
                    completion("Fehler beim Deaktivieren der Suchanfrage.")
                }
            }
        }
    }
    
    
    func saveChanges(completion: @escaping (String) -> Void) {
        guard let queryID = searchQuery.id else {
            errorMessage = "Fehler: Ungültige Suchanfrage-ID."
            return
        }
        
        let updatedQuery = FirestoreSearchQueries(
            id: queryID,
            userID: searchQuery.userID,
            userName: searchQuery.userName,
            searchCategory: searchCategory,
            searchTitle: searchTitle,
            searchMessage: searchMessage,
            searchImages: searchQuery.searchImages,
            searchDate: searchQuery.searchDate,
            searchExpirationDate: searchExpirationDate,
            latitude: searchQuery.latitude,
            longitude: searchQuery.longitude,
            searchStatus: searchQuery.searchStatus,
            searchViews: searchQuery.searchViews,
            reportCount: searchQuery.reportCount
        )
        
        Task {
            do {
                try await searchQueryRepository.updateSearchQuery(query: updatedQuery)
                DispatchQueue.main.async {
                    self.searchQuery = updatedQuery
                    completion("Änderungen gespeichert.")
                }
            } catch {
                DispatchQueue.main.async {
                    self.errorMessage = "Fehler beim Speichern der Änderungen: \(error.localizedDescription)"
                    completion("Fehler beim Speichern der Änderungen.")
                }
            }
        }
    }
}
