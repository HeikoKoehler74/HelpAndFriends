//
//  ChatMessage.swift
//  HelpAndFriends
//
//  Created by Heiko Köhler on 16.05.25.
//

import Foundation

enum MessageStatus: String, Codable, Equatable {
    case sent
    case delivered
    case read
}

struct ChatMessage: Identifiable, Codable, Equatable {
    let id: String
    let searchQueryID: String
    let transmitterID: String
    let recipientID: String
    let transmitterName: String
    let recipientName: String
    let text: String
    let sentDate: Date
    var status: MessageStatus = .sent
}
