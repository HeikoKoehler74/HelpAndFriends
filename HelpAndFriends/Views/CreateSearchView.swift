//
//  CreateSearchView.swift
//  HelpAndFriends
//
//  Created by Heiko Köhler on 30.04.25.
//

import SwiftUI

struct CreateSearchView: View {
    @StateObject var viewModel: CreateSearchViewModel
    @Environment(\.dismiss) var dismiss
    @Binding var isPresented: Bool
    var onDismiss: () -> Void
    let categories = ["", "Haustier", "Handwerk", "Hobby", "Freundschaft", "Hilfe", "Sonstiges"]
    
    init(isPresented: Binding<Bool>, onDismiss: @escaping () -> Void) {
        _isPresented = isPresented
        _viewModel = StateObject(wrappedValue: CreateSearchViewModel(
            searchQueryRepository: FirestoreSearchQueriesRepository(),
            userRepository: UserRepository(),
            isPresented: isPresented
        ))
        self.onDismiss = onDismiss
    }
    
    var body: some View {
        Form {
            Section(header: Text("Details der Suche")) { }
            Section(header: HStack {
                Spacer()
                Text("\(viewModel.searchTitle.count)/25 Zeichen")
                    .font(.caption2)
                    .foregroundColor(.secondary)
                
            }) {
                TextField("Titel", text: $viewModel.searchTitle)
                    .onChange(of: viewModel.searchTitle) { _, newValue in
                        if newValue.count > 25 {
                            viewModel.searchTitle = String(newValue.prefix(25))
                        }
                    }
            }
            
            Picker("Kategorie", selection: $viewModel.searchCategory) {
                ForEach(categories, id: \.self) { category in
                    Text(category.isEmpty ? "Auswählen" : category)
                }
            }
            
            Section(header: HStack {
                Text("Beschreibung")
                Spacer()
                Text("\(viewModel.searchMessage.count)/250 Zeichen")
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }) {
                TextEditor(text: $viewModel.searchMessage)
                    .frame(height: 150)
                    .border(Color.gray, width: 1)
                    .onChange(of: viewModel.searchMessage) { _, newValue in
                        if newValue.count > 250 {
                            viewModel.searchMessage = String(newValue.prefix(250))
                        }
                    }
            }
            
            
            DatePicker("Ablaufdatum", selection: $viewModel.searchExpirationDate, displayedComponents: .date)
            if let expirationDateError = viewModel.expirationDateError {
                Text(expirationDateError)
                    .foregroundColor(.red)
                    .font(.caption)
            }
            
            
            // Optional: Implementierung zur Bildauswahl
            
            if let errorMessage = viewModel.errorMessage {
                Text("Fehler: \(errorMessage)")
                    .foregroundColor(.red)
            }
        }
        .navigationTitle("Neue Suche")
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button("Abbrechen") {
                    isPresented = false
                    onDismiss()
                }
            }
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("Erstellen") {
                    viewModel.createSearchRequest()
                    isPresented = false
                    onDismiss()
                }
                .disabled(!viewModel.isCreateButtonEnabled)
            }
        }
        .onAppear {
            viewModel.validateExpirationDate()
        }
    }
}


#Preview {
    CreateSearchView(isPresented: .constant(true), onDismiss: {})
}
