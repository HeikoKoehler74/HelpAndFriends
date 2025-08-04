//
//  ReportSearchRepository.swift
//  HelpAndFriends
//
//  Created by Heiko Köhler on 21.05.25.
//

import FirebaseAuth
import FirebaseFirestore

class ReportSearchRepository {
    private let db = Firestore.firestore()
    private let collectionPath = "searchReports"
    
    func saveReport(report: SearchReport) async throws {
        let documentReference = try await db.collection(collectionPath).addDocument(from: report)
    }
    
    func fetchReportsGroupedBySearchQueryID() async throws -> [String: [SearchReport]] {
        let querySnapshot = try await db.collection(collectionPath)
            .order(by: "searchQueryID")
            .getDocuments()
        
        var reportsByQueryID: [String: [SearchReport]] = [:]
        
        for document in querySnapshot.documents {
            do {
                let report = try document.data(as: SearchReport.self)
                
                let searchQueryID = report.searchQueryID
                reportsByQueryID[searchQueryID, default: []].append(report)
                
            } catch {
                print("Fehler beim Decodieren von Dokument \(document.documentID): \(error)")
            }
        }
        
        return reportsByQueryID
    }
    
    func fetchAllReports() async throws -> [SearchReport] {
        let querySnapshot = try await db.collection(collectionPath)
            .getDocuments()
        
        return try querySnapshot.documents.compactMap { document in
            try document.data(as: SearchReport.self)
        }
    }
    
    func updateReportStatus(reportID: String, newStatus: ReportStatus) async throws {
        let documentRef = db.collection(collectionPath).document(reportID)
        
        try await documentRef.updateData([
            "status": newStatus.rawValue
        ])
    }
}
