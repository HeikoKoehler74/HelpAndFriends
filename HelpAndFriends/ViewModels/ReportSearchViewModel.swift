//
//  ReportSearchViewModel.swift
//  HelpAndFriends
//
//  Created by Heiko Köhler on 21.05.25.
//

import Foundation
import SwiftUI

@MainActor
class ReportSearchViewModel: ObservableObject {
    @Published var reportReason: String = ""
    @Published var showAlert: Bool = false
    @Published var alertTitle: String = ""
    @Published var alertMessage: String = ""
    @Published var isSubmitting: Bool = false
    
    private let repository = ReportSearchRepository()
    let reporterUserID: String?
    let reportedQueryID: String?
    let transmitterName: String?
    let recipientID: String?
    let recipientName: String?
    
    init(reporterUserID: String?, reportedQueryID: String?, transmitterName: String?, recipientID: String?, recipientName: String?) {
        self.reporterUserID = reporterUserID
        self.reportedQueryID = reportedQueryID
        self.transmitterName = transmitterName
        self.recipientID = recipientID
        self.recipientName = recipientName
    }
    
    func submitReport() async {
        guard let reporterUserID = reporterUserID,
              let reportedQueryID = reportedQueryID,
              let transmitterName = transmitterName,
              let recipientID = recipientID,
              let recipientName = recipientName else {
            alertTitle = "Fehler"
            alertMessage = "Es fehlen wichtige Informationen, um die Meldung abzuschicken."
            showAlert = true
            return
        }
        
        guard !reportReason.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            alertTitle = "Fehler"
            alertMessage = "Bitte gib einen Grund für die Meldung an."
            showAlert = true
            return
        }
        
        isSubmitting = true
        
        let newReport = SearchReport(
            searchQueryID: reportedQueryID,
            transmitterID: reporterUserID,
            recipientID: recipientID,
            transmitterName: transmitterName,
            recipientName: recipientName,
            reportText: reportReason,
            reportDate: Date(),
            status: .newReport
        )
        
        do {
            try await repository.saveReport(report: newReport)
            alertTitle = "Meldung gesendet"
            alertMessage = "Vielen Dank! Deine Meldung wurde erfolgreich übermittelt."
            showAlert = true
            reportReason = ""
        } catch {
            alertTitle = "Fehler"
            alertMessage = "Beim Senden der Meldung ist ein Fehler aufgetreten: \(error.localizedDescription)"
            showAlert = true
        }
        isSubmitting = false
    }
}
