//
//  ReportSearchView.swift
//  HelpAndFriends
//
//  Created by Heiko Köhler on 12.05.25.
//

import SwiftUI
import FirebaseFirestore

struct ReportSearchView: View {
    @Environment(\.dismiss) var dismiss
    let reporterUserID: String?
    let reportedQueryID: String?
    let transmitterName: String?
    let recipientID: String?
    let recipientName: String?
    @StateObject private var viewModel: ReportSearchViewModel
    
    init(reporterUserID: String?, reportedQueryID: String?, transmitterName: String?, recipientID: String?, recipientName: String?) {
        self.reporterUserID = reporterUserID
        self.reportedQueryID = reportedQueryID
        self.transmitterName = transmitterName
        self.recipientID = recipientID
        self.recipientName = recipientName
        
        _viewModel = StateObject(wrappedValue: ReportSearchViewModel(
            reporterUserID: reporterUserID,
            reportedQueryID: reportedQueryID,
            transmitterName: transmitterName,
            recipientID: recipientID,
            recipientName: recipientName
        ))
    }
    
    var body: some View {
        VStack {
            Text("Bitte gib den Grund für die Meldung an:")
                .padding()
            
            TextEditor(text: $viewModel.reportReason)
                .frame(height: 100)
                .border(Color.gray)
                .padding()
            
            Button("Meldung absenden") {
                Task {
                    await viewModel.submitReport()
                }
            }
            .padding()
            .buttonStyle(.borderedProminent)
            .disabled(viewModel.isSubmitting)
            
            Spacer()
        }
        .navigationTitle("Suchanfrage melden")
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("Abbrechen") {
                    dismiss()
                }
            }
        }
        .alert(isPresented: $viewModel.showAlert) {
            Alert(
                title: Text(viewModel.alertTitle),
                message: Text(viewModel.alertMessage),
                dismissButton: .default(Text("OK")) {
                    if viewModel.alertTitle == "Meldung gesendet" {
                        dismiss()
                    }
                }
            )
        }
    }
}

#Preview {
    ReportSearchView(reporterUserID: "testUser123", reportedQueryID: "Hat heute nicht gekocht!", transmitterName: "Heiko", recipientID: "queryOwner789", recipientName: "Seine Frau")
}
