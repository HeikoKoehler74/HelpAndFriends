//
//  HomeViewModel.swift
//  HelpAndFriends
//
//  Created by Heiko Köhler on 30.04.25.
//

import SwiftUI
import Combine
import FirebaseAuth

@MainActor
class HomeViewModel: ObservableObject {
    @Published var ownSearchQueries: [FirestoreSearchQueries] = []
    @Published var favoriteSearchQueries: [FirestoreSearchQueries] = []
    @Published var errorMessage: String? = nil
    @Published var showExpiredOwnQueries: Bool = false
    @Published var showExpiredFavoriteQueries: Bool = false
    
    private let userRepository: UserRepositoryProtocol
    private let searchQueryRepository: SearchQueriesRepositoryProtocol
    
    init(userRepository: UserRepositoryProtocol, searchQueryRepository: SearchQueriesRepositoryProtocol) {
        self.userRepository = userRepository
        self.searchQueryRepository = searchQueryRepository
    }
    
    var filteredOwnSearchQueries: [FirestoreSearchQueries] {
        filterSearchQueries(ownSearchQueries, showExpired: showExpiredOwnQueries)
    }
    
    var filteredFavoriteSearchQueries: [FirestoreSearchQueries] {
        filterSearchQueries(favoriteSearchQueries, showExpired: showExpiredFavoriteQueries)
    }
    
    private func filterSearchQueries(_ queries: [FirestoreSearchQueries], showExpired: Bool) -> [FirestoreSearchQueries] {
        if showExpired {
            return queries
        } else {
            let currentDate = Date()
            return queries.filter { $0.searchExpirationDate > currentDate }
        }
    }
    
    func loadInitialData() {
        loadOwnSearchQueries()
        loadFavoriteSearchQueries()
    }
    
    private func loadOwnSearchQueries() {
        guard let userId = Auth.auth().currentUser?.uid else {
            errorMessage = "Nicht authentifiziert."
            return
        }
        Task {
            do {
                let firestoreQueries = try await searchQueryRepository.fetchSearchQueries(forUserID: userId)
                DispatchQueue.main.async {
                    self.ownSearchQueries = firestoreQueries
                        .sorted(by: { $0.searchExpirationDate < $1.searchExpirationDate })
                        .map {
                            FirestoreSearchQueries(id: $0.id, userID: $0.userID, userName: $0.userName, searchCategory: $0.searchCategory, searchTitle: $0.searchTitle, searchMessage: $0.searchMessage, searchImages: $0.searchImages, searchDate: $0.searchDate, searchExpirationDate: $0.searchExpirationDate, latitude: $0.latitude, longitude: $0.longitude, searchStatus: $0.searchStatus, searchViews: $0.searchViews, reportCount: $0.reportCount)
                        }
                }
            } catch {
                DispatchQueue.main.async {
                    self.errorMessage = "Fehler beim Laden deiner Suchanfragen: \(error.localizedDescription)"
                }
            }
        }
    }
    
    
    private func loadFavoriteSearchQueries() {
        guard let userId = Auth.auth().currentUser?.uid else {
            return
        }
        Task {
            do {
                if let user = try await userRepository.fetchUser(withUID: userId) {
                    let favoriteIDs = user.favoriteSearchQueryIDs ?? []
                    let favoriteQueries = try await searchQueryRepository.fetchFavoriteSearchQueries(forUserWithID: userId, favoriteIDs: favoriteIDs)
                    DispatchQueue.main.async {
                        self.favoriteSearchQueries = favoriteQueries
                            .sorted(by: { $0.searchExpirationDate < $1.searchExpirationDate })
                            .map {
                                FirestoreSearchQueries(id: $0.id, userID: $0.userID, userName: $0.userName, searchCategory: $0.searchCategory, searchTitle: $0.searchTitle, searchMessage: $0.searchMessage, searchImages: $0.searchImages, searchDate: $0.searchDate, searchExpirationDate: $0.searchExpirationDate, latitude: $0.latitude, longitude: $0.longitude, searchStatus: $0.searchStatus, searchViews: $0.searchViews, reportCount: $0.reportCount)
                            }
                    }
                }
            } catch {
                DispatchQueue.main.async {
                    self.errorMessage = "Fehler beim Laden der favorisierten Suchanfragen: \(error.localizedDescription)"
                }
            }
        }
    }
    
    func deleteSearchQuery(query: FirestoreSearchQueries) {
        guard let queryID = query.id else {
            errorMessage = "Fehler: Ungültige Suchanfrage-ID."
            return
        }
        Task {
            do {
                try await searchQueryRepository.deleteSearchQuery(queryID: queryID)
                DispatchQueue.main.async {
                    self.loadInitialData()
                }
            } catch {
                DispatchQueue.main.async {
                    self.errorMessage = "Fehler beim Löschen der Suchanfrage: \(error.localizedDescription)"
                }
            }
        }
    }
}
