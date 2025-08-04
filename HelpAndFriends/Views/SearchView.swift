//
//  SearchView.swift
//  HelpAndFriends
//
//  Created by Heiko Köhler on 30.04.25.
//

import SwiftUI
import FirebaseAuth

struct SearchView: View {
    @AppStorage("useProximitySearch") private var useProximitySearchSaved: Bool = true
    @AppStorage("selectedCategories") private var selectedCategoriesSaved: String = "Haustier,Handwerk,Hobby,Freundschaft,Hilfe,Sonstiges"
    
    @StateObject var viewModel: SearchViewModel
    let categories = ["Haustier", "Handwerk", "Hobby", "Freundschaft", "Hilfe", "Sonstiges"]
    
    init() {
        _viewModel = StateObject(wrappedValue: SearchViewModel())
    }
    
    var proximitySearchLabel: String {
        guard viewModel.useProximitySearch else {
            return "Umkreissuche (Inaktiv)"
        }
        if let userData = viewModel.userData {
            return "\(userData.searchRadius) km um \(userData.city ?? "Unbekannt")"
        } else {
            return "Umkreissuche (Aktiv)"
        }
    }
    
    
    var body: some View {
        ZStack {
            BackgroundView()
            VStack {
                VStack(alignment: .leading) {
                    Text("Umkreissuche:")
                        .font(.headline)
                        .padding(.horizontal)
                        .padding(.top)
                    HStack {
                        CheckboxView(
                            label: proximitySearchLabel,
                            isSelected: viewModel.useProximitySearch
                        ) { isChecked in
                            viewModel.useProximitySearch = isChecked
                            Task { await viewModel.loadSearchResults() }
                            useProximitySearchSaved = isChecked
                        }
                    }
                    .padding(.horizontal)
                    .padding(.bottom , 10)
                    
                    Text("Kategorien filtern:")
                        .font(.headline)
                        .padding(.horizontal)
                    
                    VStack(alignment: .leading) {
                        ForEach(categories, id: \.self) { category in
                            HStack {
                                CheckboxView(
                                    label: category,
                                    isSelected: viewModel.selectedCategories.contains(category)
                                ) { isChecked in
                                    viewModel.toggleCategory(category)
                                    selectedCategoriesSaved = viewModel.selectedCategories.joined(separator: ",")
                                }
                                Spacer()
                            }
                            .padding(.horizontal)
                        }
                    }
                    .padding(.bottom , 10)
                }
                .background(Color.white.opacity(0.8))
                .cornerRadius(8)
                .padding()
                
                if viewModel.isLoading {
                    ProgressView("Lade Suchanfragen...")
                } else if let errorMessage = viewModel.errorMessage {
                    Text("Fehler: \(errorMessage)")
                        .foregroundColor(.red)
                } else if viewModel.displayedSearchResults.isEmpty {
                    Text("Keine Suchanfragen gefunden.")
                        .foregroundColor(.gray)
                } else {
                    NavigationStack {
                        List {
                            Section(header: HStack {
                                Spacer()
                                Text(viewModel.searchResultsRangeText)
                                    .foregroundColor(.primary)
                            }) {
                                ForEach(viewModel.displayedSearchResults) { query in
                                    NavigationLink(destination: SearchDetailView(searchQuery: query)) {
                                        SearchRowView(searchQuery: query)
                                    }
                                    .cornerRadius(8)
                                }
                            }
                        }
                        .scrollContentBackground(.hidden)
                        
                    }
                    
                    // Seitenzahl-Navigation
                    if viewModel.totalSearchResults > viewModel.displayedSearchResults.count {
                        HStack {
                            Button {
                                viewModel.currentPage -= 1
                                viewModel.updateDisplayedSearchResults()
                            } label: {
                                Image(systemName: "arrowshape.left.fill")
                            }
                            .disabled(viewModel.currentPage == 1)
                            
                            ForEach(1...viewModel.totalPages, id: \.self) { pageNumber in
                                Text("\(pageNumber)")
                                    .font(viewModel.currentPage == pageNumber ? .headline : .subheadline)
                                    .onTapGesture {
                                        viewModel.currentPage = pageNumber
                                        viewModel.updateDisplayedSearchResults()
                                    }
                            }
                            
                            Button {
                                viewModel.currentPage += 1
                                viewModel.updateDisplayedSearchResults()
                            } label: {
                                Image(systemName: "arrowshape.right.fill")
                            }
                            .disabled(viewModel.currentPage == viewModel.totalPages)
                        }
                        .padding(.vertical)
                    }
                }
                
                Spacer()
            }
            .padding(.top)
        }
        .onAppear {
            viewModel.useProximitySearch = useProximitySearchSaved
            viewModel.selectedCategories = Set(selectedCategoriesSaved.components(separatedBy: ","))
            Task { await viewModel.loadInitialSearchResults() }
        }
    }
}


#Preview {
    SearchView()
}
