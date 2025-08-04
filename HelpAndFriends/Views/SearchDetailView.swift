//
//  SearchDetailView.swift
//  HelpAndFriends
//
//  Created by Heiko Köhler on 12.05.25.
//

import SwiftUI
import FirebaseAuth
import FirebaseFirestore

struct SearchDetailView: View {
    @Environment(\.dismiss) var dismiss
    @StateObject var viewModel: SearchDetailViewModel
    @State private var showingReportSheet = false
    
    init(searchQuery: FirestoreSearchQueries) {
        _viewModel = StateObject(wrappedValue: SearchDetailViewModel(searchQuery: searchQuery))
    }
    
    var body: some View {
        ZStack {
            BackgroundView()
            ScrollView {
                Color.clear.frame(height: 70)
                
                VStack(alignment: .leading) {
                    HStack {
                        Text(viewModel.searchQuery.searchTitle)
                            .font(.title2)
                            .fontWeight(.bold)
                        
                        Spacer()
                        
                        Image(systemName: viewModel.isFavorite ? "star.fill" : "star")
                            .foregroundColor(.yellow)
                            .font(.title3)
                            .onTapGesture {
                                viewModel.toggleFavorite()
                            }
                    }
                    .padding(.bottom, 5)
                    
                    Text("Kategorie: \(viewModel.searchQuery.searchCategory)")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                        .padding(.bottom, 5)
                    
                    Text("Aufrufe: \(viewModel.searchQuery.searchViews)")
                        .font(.caption)
                        .foregroundColor(.gray)
                        .padding(.bottom, 10)
                    
                    if let images = viewModel.searchQuery.searchImages, !images.isEmpty {
                        // Platzhalter Bilder
                        Text("Bilder vorhanden (\(images.count))")
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .padding(.bottom, 10)
                    }
                    
                    Text(viewModel.searchQuery.searchMessage)
                        .padding(.bottom, 20)
                    
                    Spacer()
                    
                    HStack {
                        Text("Erstellt am: \(viewModel.formattedDate)")
                            .font(.footnote)
                            .foregroundColor(.gray)
                        
                        Spacer()
                        
                        Button {
                            showingReportSheet = true
                        } label: {
                            Label("Beitrag melden", systemImage: "flag.fill")
                                .font(.caption)
                                .foregroundColor(.white)
                                .padding(.vertical, 5)
                                .padding(.horizontal, 10)
                                .background(Color.red)
                                .cornerRadius(5)
                        }
                    }
                    .padding(.bottom, 20)
                }
                .padding()
                .background(Color.white.opacity(0.8))
                .cornerRadius(8)
                .padding(.horizontal)
            }
            .navigationTitle("Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Schließen") {
                        dismiss()
                    }
                }
            }
            .sheet(isPresented: $showingReportSheet) {
                ReportSearchView(reporterUserID: Auth.auth().currentUser?.uid, reportedQueryID: viewModel.searchQuery.id, transmitterName: viewModel.currentUserName, recipientID: viewModel.searchQuery.userID, recipientName: viewModel.searchQuery.userName)
            }
            
            VStack {
                if let creatorUserID = viewModel.searchQuery.userID,
                   let searchQueryID = viewModel.searchQuery.id,
                   let otherUserName = viewModel.searchQuery.userName {
                    NavigationLink(destination: PrivateChatView(
                        searchQueryTitle: viewModel.searchQuery.searchTitle,
                        otherUserName: otherUserName,
                        searchQueryID: searchQueryID,
                        otherUserID: creatorUserID,
                        isPresented: .constant(true)
                    )) {
                        Label("Chat mit \(viewModel.searchQuery.userName ?? "Nutzer") starten", systemImage: "message.fill")
                            .font(.headline)
                            .foregroundColor(.white)
                            .padding()
                            .frame(maxWidth: .infinity)
                            .background(Color.blue)
                            .cornerRadius(10)
                    }
                    .padding(.horizontal)
                    .padding(.top)
                } else {
                    Text("Chat kann nicht gestartet werden (Daten fehlen)")
                        .font(.headline)
                        .foregroundColor(.red)
                        .padding()
                        .frame(maxWidth: .infinity)
                }
                Spacer()
            }
        }
        .onAppear {
            viewModel.incrementViewCount()
        }
    }
}


#Preview {
    SearchDetailView(searchQuery: FirestoreSearchQueries(id: "1", userID: "1234", userName: "Heiko Tester", searchCategory: "Babysitting", searchTitle: "Suche Babysitter", searchMessage: "Für mein kleines Baby ....", searchImages: nil, searchDate: Date(), searchExpirationDate: Date(), latitude: 52.520008, longitude: 13.404954, searchStatus: true, searchViews: 2, reportCount: nil))
}
