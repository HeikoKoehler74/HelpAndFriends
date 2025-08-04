//
//  FirestoreSearchQueries.swift
//  HelpAndFriends
//
//  Created by Heiko Köhler on 30.04.25.
//

import Foundation

struct FirestoreSearchQueries: Codable, Identifiable {
    var id: String?
    let userID: String?
    let userName: String?
    let searchCategory: String
    let searchTitle: String
    let searchMessage: String
    let searchImages: [String]?
    let searchDate: Date
    var searchExpirationDate: Date
    let latitude: Double?
    let longitude: Double?
    let searchStatus: Bool
    var searchViews: Int
    var reportCount: Int?
}
