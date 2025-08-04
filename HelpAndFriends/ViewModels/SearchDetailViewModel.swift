//
//  SearchDetailViewModel.swift
//  HelpAndFriends
//
//  Created by Heiko Köhler on 12.05.25.
//

import SwiftUI
import FirebaseAuth
import FirebaseFirestore

@MainActor
class SearchDetailViewModel: ObservableObject {
    @Published var searchQuery: FirestoreSearchQueries
    @Published var isFavorite: Bool = false
    @Published var currentUserName: String?
    
    
    private let userRepository: UserRepositoryProtocol = UserRepository()
    private let searchQueriesRepository: SearchQueriesRepositoryProtocol = FirestoreSearchQueriesRepository()
    
    init(searchQuery: FirestoreSearchQueries) {
        self.searchQuery = searchQuery
        Task {
            await checkIfFavorite()
            await fetchCurrentUserName()
        }
        
    }
    
    var formattedDate: String {
        let dateFormatter = DateFormatter()
        dateFormatter.dateStyle = .medium
        dateFormatter.timeStyle = .short
        return dateFormatter.string(from: searchQuery.searchDate)
    }
    
    func checkIfFavorite() async {
        guard let userID = Auth.auth().currentUser?.uid, let searchQueryID = searchQuery.id else { return }
        do {
            let user = try await userRepository.fetchUser(withUID: userID)
            isFavorite = user?.favoriteSearchQueryIDs?.contains(searchQueryID) ?? false
        } catch {
            print("Fehler beim Überprüfen der Favoriten: \(error.localizedDescription)")
        }
    }
    
    func toggleFavorite() {
        guard let userID = Auth.auth().currentUser?.uid, let searchQueryID = searchQuery.id else { return }
        Task {
            do {
                var user = try await userRepository.fetchUser(withUID: userID)
                if user?.favoriteSearchQueryIDs?.contains(searchQueryID) ?? false {
                    user?.favoriteSearchQueryIDs?.removeAll(where: { $0 == searchQueryID })
                    isFavorite = false
                } else {
                    if user?.favoriteSearchQueryIDs == nil {
                        user?.favoriteSearchQueryIDs = []
                    }
                    user?.favoriteSearchQueryIDs?.append(searchQueryID)
                    isFavorite = true
                }
                if let updatedUser = user {
                    try await userRepository.updateUser(updatedUser)
                }
            } catch {
                print("Fehler beim Aktualisieren der Favoriten: \(error.localizedDescription)")
            }
        }
    }
    
    func fetchCurrentUserName() async {
        guard let userID = Auth.auth().currentUser?.uid else {
            currentUserName = nil
            return
        }
        do {
            let user = try await userRepository.fetchUser(withUID: userID)
            self.currentUserName = user?.userName
        } catch {
            self.currentUserName = nil
        }
    }
    
    func incrementViewCount() {
        guard let searchQueryID = searchQuery.id else { return }
        Task {
            do {
                searchQuery.searchViews += 1
                try await searchQueriesRepository.updateSearchQueryViews(searchQueryId: searchQueryID, newViewCount: searchQuery.searchViews)
            } catch {
                print("Fehler beim Aktualisieren der Aufrufe: \(error.localizedDescription)")
            }
        }
    }
}
