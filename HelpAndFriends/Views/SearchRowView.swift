//
//  SearchRowView.swift
//  HelpAndFriends
//
//  Created by Heiko Köhler on 30.04.25.
//

import SwiftUI

struct SearchRowView: View {
    let searchQuery: FirestoreSearchQueries
    
    var body: some View {
        HStack {
            VStack(alignment: .leading) {
                HStack {
                    Text(searchQuery.searchTitle)
                        .font(.headline)
                        .multilineTextAlignment(.leading) 
                    Text("\(searchQuery.searchViews) \(searchQuery.searchViews == 1 ? "View" : "Views")")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                Text("Erstellt am: \(searchQuery.searchDate, format: Date.FormatStyle(date: .numeric, time: .omitted))")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            VStack(alignment: .trailing) {
                let currentDate = Date()
                let expirationDate = searchQuery.searchExpirationDate
                
                if currentDate > expirationDate {
                    Text("Abgelaufen")
                        .font(.subheadline)
                        .foregroundColor(.red)
                    Text("am \(expirationDate, format: Date.FormatStyle(date: .numeric, time: .omitted))")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                } else {
                    Text("Aktiv")
                        .font(.subheadline)
                        .foregroundColor(.green)
                    Text("bis zum \(expirationDate, format: Date.FormatStyle(date: .numeric, time: .omitted))")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding(.vertical, 4)
    }
}


#Preview {
    SearchRowView(searchQuery: FirestoreSearchQueries(id: "1", userID: "1234", userName: "Heiko der Tester", searchCategory: "Babysitting", searchTitle: "Suche Babysitter", searchMessage: "Für mein kleines Baby ....", searchImages: nil, searchDate: Date(), searchExpirationDate: Date(), latitude: 52.520008, longitude: 13.404954, searchStatus: true, searchViews: 2, reportCount: nil))
}
