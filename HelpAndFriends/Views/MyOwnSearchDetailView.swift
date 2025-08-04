//
//  MyOwnSearchView.swift
//  HelpAndFriends
//
//  Created by Heiko Köhler on 15.05.25.
//

import SwiftUI
import FirebaseAuth
import FirebaseFirestore

struct MyOwnSearchDetailView: View {
    @Environment(\.dismiss) var dismiss
    @StateObject var viewModel: MyOwnSearchDetailViewModel
    @State private var showingAlert = false
    @State private var alertMessage = ""
    @State private var hasUnsavedChanges = false
    @State private var showingConfirmationAlert = false
    
    init(searchQuery: FirestoreSearchQueries) {
        _viewModel = StateObject(wrappedValue: MyOwnSearchDetailViewModel(searchQuery: searchQuery))
    }
    
    var body: some View {
        ZStack {
            BackgroundView()
            Form {
                Section(header: Text("Details der Suchanfrage")) {
                    TextField("Titel", text: $viewModel.searchTitle)
                        .onChange(of: viewModel.searchTitle) { _, _ in
                            hasUnsavedChanges = true
                        }
                    Picker("Kategorie", selection: $viewModel.searchCategory) {
                        ForEach(viewModel.categories, id: \.self) { category in
                            Text(category.isEmpty ? "Auswählen" : category)
                        }
                    }
                    .onChange(of: viewModel.searchCategory) { _, _ in
                        hasUnsavedChanges = true
                    }
                    TextEditor(text: $viewModel.searchMessage)
                        .frame(height: 150)
                        .border(Color.gray, width: 1)
                        .onChange(of: viewModel.searchMessage) { _, _ in
                            hasUnsavedChanges = true
                        }
                    DatePicker("Ablaufdatum", selection: $viewModel.searchExpirationDate, displayedComponents: .date)
                        .onChange(of: viewModel.searchExpirationDate) { _, _ in
                            hasUnsavedChanges = true
                        }
                }
                
                Section {
                    Button("Suchanfrage deaktivieren") {
                        viewModel.deactivateSearchQuery { message in
                            alertMessage = message
                            showingAlert = true
                            DispatchQueue.main.asyncAfter(deadline: .now() + 5) {
                                showingAlert = false
                                dismiss()
                            }
                        }
                    }
                }
                
                Section {
                    Button("Änderungen speichern") {
                        viewModel.saveChanges { message in
                            hasUnsavedChanges = false
                        }
                    }
                    .disabled(!hasUnsavedChanges)
                }
                
                if let errorMessage = viewModel.errorMessage {
                    Text("Fehler: \(errorMessage)")
                        .foregroundColor(.red)
                }
            }
            .navigationTitle("Meine Suche")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Schließen") {
                        if hasUnsavedChanges {
                            showingConfirmationAlert = true
                        } else {
                            dismiss()
                        }
                    }
                }
            }
        }
        .scrollContentBackground(.hidden)
        .alert(isPresented: $showingAlert) {
            Alert(title: Text("Hinweis"), message: Text(alertMessage), dismissButton: .default(Text("OK")))
        }
        .alert(isPresented: $showingConfirmationAlert) {
            Alert(
                title: Text("Nicht gespeicherte Änderungen"),
                message: Text("Du hast ungespeicherte Änderungen. Möchtest du wirklich schließen?"),
                primaryButton: .destructive(Text("Schließen")) {
                    dismiss()
                },
                secondaryButton: .cancel(Text("Abbrechen"))
            )
        }
        .onAppear {
            viewModel.loadInitialData()
        }
    }
}
