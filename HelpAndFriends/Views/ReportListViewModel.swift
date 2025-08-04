//
//  ReportListViewModel.swift
//  HelpAndFriends
//
//  Created by Heiko Köhler on 22.05.25.
//

import Foundation
import SwiftUI
import FirebaseFirestore

@MainActor
class ReportListViewModel: ObservableObject {
    @Published var allReports: [SearchReport] = []
    @Published var filteredReports: [SearchReport] = []
    @Published var isLoadingReports: Bool = false
    @Published var reportErrorMessage: String?
    @Published var selectedReportStatus: ReportStatus = .newReport
    @Published var selectedReportForDetails: SearchReport?
    
    private let repository: ReportSearchRepository
    
    init(repository: ReportSearchRepository = ReportSearchRepository()) {
        self.repository = repository
    }
    
    func loadReports() async {
        isLoadingReports = true
        reportErrorMessage = nil
        do {
            self.allReports = try await repository.fetchAllReports()
            filterReports()
        } catch {
            reportErrorMessage = "Fehler beim Laden der Reports: \(error.localizedDescription)"
        }
        isLoadingReports = false
    }
    
    func filterReports() {
        self.filteredReports = allReports.filter { $0.status == selectedReportStatus }
    }
    
    func updateReportStatus(report: SearchReport, newStatus: ReportStatus) async {
        guard let reportID = report.id else {
            reportErrorMessage = "Report-ID fehlt für Update."
            return
        }
        
        isLoadingReports = true
        reportErrorMessage = nil
        
        do {
            try await repository.updateReportStatus(reportID: reportID, newStatus: newStatus)
            
            if let index = allReports.firstIndex(where: { $0.id == reportID }) {
                allReports[index].status = newStatus
            }
            
            filterReports()
            
        } catch {
            reportErrorMessage = "Fehler beim Aktualisieren des Report-Status: \(error.localizedDescription)"
        }
        isLoadingReports = false
    }
    
    func resetData() {
        allReports = []
        filteredReports = []
        isLoadingReports = false
        reportErrorMessage = nil
        selectedReportStatus = .newReport
        selectedReportForDetails = nil
    }
    
    func statusTextAndColor(for status: ReportStatus) -> (text: String, color: Color) {
        switch status {
            case .newReport:
                return ("Neuer Report", .orange)
            case .rejectedReport:
                return ("Abgelehnt", .red)
            case .agreedReport:
                return ("Bestätigt", .green)
        }
    }
}
