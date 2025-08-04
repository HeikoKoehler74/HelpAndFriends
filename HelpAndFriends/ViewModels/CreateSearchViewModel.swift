//
//  CreateSearchViewModel.swift
//  HelpAndFriends
//
//  Created by Heiko Köhler on 30.04.25.
//

import SwiftUI
import Combine
import FirebaseAuth

@MainActor
class CreateSearchViewModel: ObservableObject {
    @Published var searchCategory: String = ""
    @Published var searchTitle: String = ""
    @Published var searchMessage: String = ""
    @Published var searchImages: [UIImage] = [] // Für die UI-Auswahl vorbereitet
    @Published var searchExpirationDate: Date = Date().addingTimeInterval(86400 * 14) // Standardmäßig 2 Wochen
    @Published var errorMessage: String? = nil
    @Published var isSearchCreated: Bool = false
    @Binding var isPresented: Bool
    @Published var expirationDateError: String? = nil
    @Published var isCreateButtonEnabled: Bool = false
    
    private let searchQueryRepository: SearchQueriesRepositoryProtocol
    private let userRepository: UserRepositoryProtocol
    private var cancellables = Set<AnyCancellable>()
    
    init(searchQueryRepository: SearchQueriesRepositoryProtocol, userRepository: UserRepositoryProtocol, isPresented: Binding<Bool>) {
        self.searchQueryRepository = searchQueryRepository
        self.userRepository = userRepository
        _isPresented = isPresented
        
        $searchTitle
            .debounce(for: .milliseconds(300), scheduler: RunLoop.main)
            .sink { _ in self.updateCreateButtonState() }
            .store(in: &cancellables)
        
        $searchCategory
            .sink { _ in self.updateCreateButtonState() }
            .store(in: &cancellables)
        
        $searchMessage
            .debounce(for: .milliseconds(300), scheduler: RunLoop.main)
            .sink { _ in self.updateCreateButtonState() }
            .store(in: &cancellables)
        
        $searchExpirationDate
            .sink { _ in self.validateExpirationDate() }
            .store(in: &cancellables)
    }
    
    func createSearchRequest() {
        guard let userId = Auth.auth().currentUser?.uid else {
            errorMessage = "Nicht authentifiziert."
            return
        }
        
        Task {
            do {
                let firestoreUser = try await userRepository.fetchUser(withUID: userId)
                let userLatitude = firestoreUser?.latitude
                let userLongitude = firestoreUser?.longitude
                let userName = firestoreUser?.userName
                
                let newSearchQuery = FirestoreSearchQueries(
                    id: nil,
                    userID: userId,
                    userName: userName,
                    searchCategory: searchCategory,
                    searchTitle: searchTitle,
                    searchMessage: searchMessage,
                    searchImages: [],
                    searchDate: Date(),
                    searchExpirationDate: searchExpirationDate,
                    latitude: userLatitude,
                    longitude: userLongitude,
                    searchStatus: true,
                    searchViews: 0,
                    reportCount: 0
                )
                
                try await searchQueryRepository.saveSearchQuery(newSearchQuery)
                self.isSearchCreated = true
                isPresented = false
            } catch {
                self.errorMessage = "Fehler beim Erstellen der Suchanfrage: \(error.localizedDescription)"
                
            }
        }
    }
    
    func validateExpirationDate() {
        let now = Date()
        let oneYearFromNow = Calendar.current.date(byAdding: .year, value: 1, to: now)!
        
        if searchExpirationDate < now {
            expirationDateError = "Ablaufdatum liegt in der Vergangenheit, speichern nicht möglich."
        } else if searchExpirationDate > oneYearFromNow {
            expirationDateError = "Maximale Haltedauer der Anfrage von 1 Jahr überschritten."
        } else {
            expirationDateError = nil
        }
        updateCreateButtonState()
    }
    
    func updateCreateButtonState() {
        isCreateButtonEnabled = !searchTitle.isEmpty &&
        !searchCategory.isEmpty &&
        !searchMessage.isEmpty &&
        expirationDateError == nil
    }
}
