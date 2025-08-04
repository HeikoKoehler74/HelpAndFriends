//
//  ReportDetailSheet.swift
//  HelpAndFriends
//
//  Created by Heiko Köhler on 22.05.25.
//

import SwiftUI

struct ReportDetailSheet: View {
    let report: SearchReport
    let dismissAction: () -> Void
    
    var body: some View {
        VStack {
            Text("Report Details für \(report.searchQueryID)")
                .font(.title)
                .padding()
            Text("Melder: \(report.transmitterName)")
            Text("Empfänger: \(report.recipientName)")
            Text("Text: \(report.reportText)")
            Text("Status: \(report.status.rawValue)")
            Text("Datum: \(report.reportDate, formatter: DateFormatter.mediumDate)")
            Spacer()
            Button("Schließen") {
                dismissAction()
            }
            .padding()
        }
    }
}

//#Preview {
//    ReportDetailSheet()
//}
