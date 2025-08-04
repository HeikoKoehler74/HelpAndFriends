//
//  SearchReports.swift
//  HelpAndFriends
//
//  Created by Heiko Köhler on 21.05.25.
//

import Foundation
import FirebaseFirestore

enum ReportStatus: String, Codable, Equatable, CaseIterable {
    case newReport
    case rejectedReport
    case agreedReport
}

struct SearchReport: Identifiable, Codable, Equatable {
    @DocumentID var id: String?
    let searchQueryID: String
    let transmitterID: String
    let recipientID: String
    let transmitterName: String
    let recipientName: String
    let reportText: String
    let reportDate: Date
    var status: ReportStatus = .newReport
}
