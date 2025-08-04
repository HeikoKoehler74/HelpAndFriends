//
//  SearchViewModel.swift
//  HelpAndFriends
//
//  Created by Heiko Köhler on 30.04.25.
//

import Foundation
import SwiftUI
import Combine
import FirebaseAuth
import FirebaseFirestore

@MainActor
class SearchViewModel: ObservableObject {
    @Published var useProximitySearch: Bool
    @Published var selectedCategories: Set<String>
    @Published var allSearchResults: [FirestoreSearchQueries] = []
    @Published var displayedSearchResults: [FirestoreSearchQueries] = []
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    @Published var userData: FirestoreUser?
    @Published var currentPage: Int = 1
    @Published var totalSearchResults: Int = 0
    
    private let searchQueriesRepository: SearchQueriesRepositoryProtocol
    private let userRepository: UserRepositoryProtocol
    private let itemsPerPage: Int = 6
    var searchResultsRangeText: String {
        guard !allSearchResults.isEmpty else {
            return "Keine Suchanfragen"
        }
        
        let startIndex = (currentPage - 1) * itemsPerPage + 1
        let endIndex = min(startIndex + itemsPerPage - 1, totalSearchResults)
        return "\(startIndex)-\(endIndex) von \(totalSearchResults)"
    }
    
    init() {
        self.searchQueriesRepository = FirestoreSearchQueriesRepository()
        self.userRepository = UserRepository()
        self.useProximitySearch = true
        self.selectedCategories = Set(["Haustier", "Handwerk", "Hobby", "Freundschaft", "Hilfe", "Sonstiges"])
    }
    
    func loadInitialSearchResults() async {
        currentPage = 1
        allSearchResults = []
        await loadSearchResults()
        updateDisplayedSearchResults()
    }
    
    func loadSearchResults() async {
        guard let currentUserID = Auth.auth().currentUser?.uid else {
            errorMessage = "Nicht authentifiziert."
            return
        }
        
        isLoading = true
        errorMessage = nil
        do {
            userData = try await userRepository.fetchUser(withUID: currentUserID)
            let fetchedQueries: [FirestoreSearchQueries]
            if useProximitySearch {
                fetchedQueries = try await searchQueriesRepository.fetchSearchQueriesInUserSquare(userId: currentUserID)
            } else {
                fetchedQueries = try await searchQueriesRepository.fetchAllSearchQueries()
            }
            allSearchResults = fetchedQueries
                .filter { $0.userID != currentUserID && selectedCategories.contains($0.searchCategory) }
            totalSearchResults = allSearchResults.count
            updateDisplayedSearchResults()
        } catch {
            errorMessage = "Fehler beim Laden der Suchanfragen: \(error.localizedDescription)"
        }
        isLoading = false
    }
    
    func updateDisplayedSearchResults() {
        guard !allSearchResults.isEmpty else {
            displayedSearchResults = []
            return
        }
        let startIndex = (currentPage - 1) * itemsPerPage
        let endIndex = min(startIndex + itemsPerPage, totalSearchResults)
        if startIndex < allSearchResults.count && endIndex <= allSearchResults.count && startIndex < endIndex {
            displayedSearchResults = Array(allSearchResults[startIndex..<endIndex])
        } else {
            displayedSearchResults = []
        }
    }
    
    func goToPage(_ page: Int) {
        guard page > 0, page <= totalPages, page != currentPage else { return }
        currentPage = page
        updateDisplayedSearchResults()
    }
    
    var totalPages: Int {
        return (totalSearchResults + itemsPerPage - 1) / itemsPerPage
    }
    
    func toggleProximitySearch() {
        useProximitySearch.toggle()
        if Auth.auth().currentUser?.uid != nil {
            Task { await loadInitialSearchResults() }
        } else {
            allSearchResults = []
            displayedSearchResults = []
            totalSearchResults = 0
        }
    }
    
    func toggleCategory(_ category: String) {
        if selectedCategories.contains(category) {
            selectedCategories.remove(category)
        } else {
            selectedCategories.insert(category)
        }
        if Auth.auth().currentUser?.uid != nil {
            Task { await loadInitialSearchResults() }
        } else {
            allSearchResults = []
            displayedSearchResults = []
            totalSearchResults = 0
        }
    }
}
