//
//  ReportRowView.swift
//  HelpAndFriends
//
//  Created by Heiko Köhler on 22.05.25.
//

import SwiftUI

struct ReportRowView: View {
    let report: SearchReport
    @EnvironmentObject var reportListViewModel: ReportListViewModel
    
    var body: some View {
        VStack(alignment: .leading) {
            HStack {
                Text(report.searchQueryID)
                    .font(.headline)
                    .fontWeight(.bold)
                Spacer()
                Text(reportListViewModel.statusTextAndColor(for: report.status).text)
                    .foregroundColor(reportListViewModel.statusTextAndColor(for: report.status).color)
                    .font(.subheadline)
                    .fontWeight(.semibold)
            }
            HStack {
                Text(report.transmitterName)
                    .font(.subheadline)
                Spacer()
                Text(report.reportDate, formatter: DateFormatter.shortDate)
                    .font(.caption)
                    .foregroundColor(.gray)
            }
        }
        .padding(.vertical, 5)
    }
}

extension DateFormatter {
    static let shortDate: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        formatter.timeStyle = .none
        return formatter
    }()
    
    static let mediumDate: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter
    }()
}

//#Preview {
//    ReportRowView()
//}
