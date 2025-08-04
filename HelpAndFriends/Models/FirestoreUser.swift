//
//  FirestoreUser.swift
//  Abschlussprojekt
//
//  Created by Heiko Köhler on 13.04.25.
//

import Foundation

struct FirestoreUser: Codable, Identifiable, Equatable {
    let id: String
    let email: String
    let userName: String
    let registrationDate: Date
    let birthday: Date
    let isFirstLogin: Bool
    let role: String
    let gender: String
    let searchRadius: Double
    let zipCode: String
    let latitude: Double?
    let longitude: Double?
    let minLatitude: Double?
    let maxLatitude: Double?
    let minLongitude: Double?
    let maxLongitude: Double?
    let city: String?
    let country: String?
    let osmURL: String?
    var isAccountBanned: Bool
    var favoriteSearchQueryIDs: [String]?
}
