//
//  AnswerSearchView.swift
//  HelpAndFriends
//
//  Created by Heiko Köhler on 12.05.25.
//

import SwiftUI

struct AnswerSearchView: View {
    @Environment(\.dismiss) var dismiss
    let searchQueryID: String?
    let creatorUserID: String?
    @State private var messageText: String = ""
    
    var body: some View {
        NavigationStack {
            VStack {
                Text("Antwort auf Suchanfrage: \(searchQueryID ?? "Unbekannt")")
                    .font(.headline)
                    .padding()
                
                TextEditor(text: $messageText)
                    .frame(height: 150)
                    .border(Color.gray)
                    .padding()
                
                Button("Nachricht senden") {
                    dismiss()
                }
                .padding()
                .buttonStyle(.borderedProminent)
                
                Spacer()
            }
            .navigationTitle("Antworten")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Abbrechen") {
                        dismiss()
                    }
                }
            }
        }
    }
}

#Preview {
    AnswerSearchView(searchQueryID: "123", creatorUserID: "45678")
}
