//
//  ChatListViewModel.swift
//  HelpAndFriends
//
//  Created by Heiko Köhler on 16.05.25.
//

import SwiftUI
import FirebaseAuth
import FirebaseFirestore

@MainActor
class ChatListViewModel: ObservableObject {
    @Published var groupedChats: [ChatGroup] = []
    private var firestore = Firestore.firestore()
    private var chatService: ChatService?
    @Published var unreadCounts: [String: Int] = [:]
    
    func setChatService(_ service: ChatService) {
        self.chatService = service
    }
    
    
    struct ChatGroup: Identifiable {
        let id = UUID()
        let searchQueryID: String
        let searchQueryTitle: String
        let otherUserID: String
        let otherUserName: String
    }
    
    func loadChats(forUserID userID: String) {
        guard let chatService = self.chatService else {
            return
        }
        
        firestore.collection("chats")
            .getDocuments { [weak self] querySnapshot, error in
                guard let self = self else { return }
                if let error = error {
                    return
                }
                
                guard let documents = querySnapshot?.documents else {
                    self.groupedChats = []
                    return
                }
                var uniqueSearchQueryIDs: Set<String> = []
                for document in documents {
                    uniqueSearchQueryIDs.insert(document.documentID)
                }
                self.groupedChats = []
                self.unreadCounts = [:]
                for searchQueryID in uniqueSearchQueryIDs {
                    self.fetchChatInfo(searchQueryID: searchQueryID, currentUserID: userID)
                    chatService.listenForUnreadMessagesCountForChat(chatID: searchQueryID, forUserID: userID) { [weak self] count in
                        guard let self = self else { return }
                        self.unreadCounts[searchQueryID] = count
                    }
                }
            }
    }
    
    
    
    private func fetchChatInfo(searchQueryID: String, currentUserID: String) {
        self.firestore.collection("chats").document(searchQueryID).collection("messages")
            .whereField("transmitterID", isEqualTo: currentUserID)
            .limit(to: 1)
            .getDocuments { querySnapshotForTransmitter, errorForTransmitter in
                if let error = errorForTransmitter {
                    print("Fehler beim Abrufen von Nachrichten für \(searchQueryID) (Sender): \(error)")
                } else if let firstMessageAsTransmitter = querySnapshotForTransmitter?.documents.first {
                    self.processChatMessage(messageData: firstMessageAsTransmitter.data(), searchQueryID: searchQueryID, currentUserID: currentUserID)
                    return
                }
                
                self.firestore.collection("chats").document(searchQueryID).collection("messages")
                    .whereField("recipientID", isEqualTo: currentUserID)
                    .limit(to: 1)
                    .getDocuments { querySnapshotForRecipient, errorForRecipient in
                        if let error = errorForRecipient {
                            print("Fehler beim Abrufen von Nachrichten für \(searchQueryID) (Empfänger): \(error.localizedDescription)")
                        } else if let firstMessageAsRecipient = querySnapshotForRecipient?.documents.first {
                            self.processChatMessage(messageData: firstMessageAsRecipient.data(), searchQueryID: searchQueryID, currentUserID: currentUserID)
                        }
                    }
            }
    }
    
    private func processChatMessage(messageData: [String: Any], searchQueryID: String, currentUserID: String) {
        let transmitterID = messageData["transmitterID"] as? String ?? ""
        let recipientID = messageData["recipientID"] as? String ?? ""
        let otherUserID = (transmitterID == currentUserID) ? recipientID : transmitterID
        
        self.fetchOtherUserNameAndSearchTitle(otherUserID: otherUserID, searchQueryID: searchQueryID) { otherUserName, searchQueryTitle in
            DispatchQueue.main.async {
                if !self.groupedChats.contains(where: { $0.searchQueryID == searchQueryID }) {
                    
                    
                    let chatGroup = ChatGroup(searchQueryID: searchQueryID, searchQueryTitle: searchQueryTitle, otherUserID: otherUserID, otherUserName: otherUserName)
                    self.groupedChats.append(chatGroup)
                }
            }
        }
    }
    
    private func fetchOtherUserNameAndSearchTitle(otherUserID: String, searchQueryID: String, completion: @escaping (String, String) -> Void) {
        let dispatchGroup = DispatchGroup()
        var otherUserName = "Unbekannt"
        var searchQueryTitle = "Unbekannt"
        
        dispatchGroup.enter()
        self.firestore.collection("users").document(otherUserID)
            .getDocument { documentSnapshot, error in
                if let error = error {
                    print("Fehler beim Abrufen des Benutzernamens für \(otherUserID): \(error.localizedDescription)")
                } else if let document = documentSnapshot, let data = document.data(), let userName = data["userName"] as? String {
                    otherUserName = userName
                }
                dispatchGroup.leave()
            }
        
        dispatchGroup.enter()
        self.firestore.collection("searchQueries").document(searchQueryID)
            .getDocument { documentSnapshot, error in
                if let error = error {
                    print("Fehler beim Abrufen des Suchtitels für \(searchQueryID): \(error.localizedDescription)")
                } else if let document = documentSnapshot, let data = document.data(), let title = data["searchTitle"] as? String {
                    searchQueryTitle = title
                }
                dispatchGroup.leave()
            }
        
        dispatchGroup.notify(queue: .main) {
            completion(otherUserName, searchQueryTitle)
        }
    }
}
