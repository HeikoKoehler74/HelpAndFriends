//
//  HomeView.swift
//  HelpAndFriends
//
//  Created by Heiko Köhler on 24.04.25.
//

import SwiftUI

struct HomeView: View {
    @StateObject var viewModel: HomeViewModel
    @State private var showingCreateSearchView = false
    @State private var selectedOwnSearchQuery: FirestoreSearchQueries?
    
    var body: some View {
        ZStack {
            BackgroundView()
            VStack {
                Spacer()
                    .frame(height: 15)
                List {
                    Section(header: Text("Navigation")) {
                        NavigationLink("Meine Freunde (coming soon)", destination: Text("Freunde")) // Platzhalter
                        NavigationLink("Meine Gruppen (coming soon)", destination: Text("Gruppen")) // Platzhalter
                        Button("Neue Suche starten") {
                            showingCreateSearchView = true
                        }
                        NavigationLink("Nachrichten", destination: ChatListView())
                    }
                    
                    Section(header: HStack {
                        Text("Meine aktuellen Suchanfragen")
                        Spacer()
                        CheckboxView(label: "Abgelaufene anzeigen", isSelected: viewModel.showExpiredOwnQueries) { isChecked in
                            viewModel.showExpiredOwnQueries = isChecked
                        }
                    }) {
                        ScrollView(showsIndicators: false) {
                            LazyVStack {
                                if viewModel.filteredOwnSearchQueries.isEmpty {
                                    Text("Du hast noch keine Suchanfragen erstellt.")
                                        .foregroundColor(.secondary)
                                } else {
                                    ForEach(viewModel.filteredOwnSearchQueries) { query in
                                        Button(action: {
                                            selectedOwnSearchQuery = query
                                        }) {
                                            VStack(alignment: .leading) {
                                                SearchRowView(searchQuery: query)
                                                Divider()
                                            }
                                            .foregroundColor(.black)
                                        }
                                    }
                                }
                            }
                        }
                        .frame(maxHeight: 200)
                    }
                    
                    Section(header: HStack {
                        Text("Favorisierte Suchanfragen")
                        Spacer()
                        CheckboxView(label: "Abgelaufene anzeigen", isSelected: viewModel.showExpiredFavoriteQueries) { isChecked in
                            viewModel.showExpiredFavoriteQueries = isChecked
                        }
                    }) {
                        ScrollView(showsIndicators: false) {
                            LazyVStack {
                                if viewModel.filteredFavoriteSearchQueries.isEmpty {
                                    Text("Du hast noch keine Suchanfragen favorisiert.")
                                        .foregroundColor(.secondary)
                                } else {
                                    ForEach(viewModel.filteredFavoriteSearchQueries) { query in
                                        NavigationLink(destination: SearchDetailView(searchQuery: query)) {
                                            VStack(alignment: .leading) {
                                                SearchRowView(searchQuery: query)
                                                Divider()
                                            }
                                        }
                                        .foregroundColor(.black)
                                    }
                                }
                            }
                        }
                        .frame(maxHeight: 200)
                    }
                    
                    if let errorMessage = viewModel.errorMessage {
                        Text("Fehler: \(errorMessage)")
                            .foregroundColor(.red)
                    }
                }
                .scrollContentBackground(.hidden)
                .sheet(item: $selectedOwnSearchQuery, onDismiss: {
                    viewModel.loadInitialData()
                }) { query in
                    NavigationView {
                        MyOwnSearchDetailView(searchQuery: query)
                    }
                }
                .sheet(isPresented: $showingCreateSearchView, onDismiss: {
                    viewModel.loadInitialData()
                }) {
                    NavigationStack {
                        CreateSearchView(isPresented: $showingCreateSearchView) {
                        }
                    }
                }
            }
        }
        .onAppear(perform: viewModel.loadInitialData)
    }
}
