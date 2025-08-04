//
//  ChatService.swift
//  HelpAndFriends
//
//  Created by Heiko Köhler on 16.05.25.
//

import Foundation
import FirebaseFirestore

@MainActor
class ChatService: ObservableObject {
    private var unreadCounter: UnreadMessageCounter?
    private var totalUnreadListener: ListenerRegistration?
    
    func setUnreadCounter(_ counter: UnreadMessageCounter) {
        self.unreadCounter = counter
    }
    
    func stopListeningForTotalUnreadMessages() {
        totalUnreadListener?.remove()
        totalUnreadListener = nil
    }
    
    
    func markMessagesAsDelivered(forUserID userID: String) {
        Firestore.firestore().collectionGroup("messages")
            .whereField("recipientID", isEqualTo: userID)
            .whereField("status", isEqualTo: MessageStatus.sent.rawValue)
            .getDocuments { snapshot, error in
                if let error = error {
                    return
                }
                
                guard let snapshot = snapshot, !snapshot.documents.isEmpty else {
                    return
                }
                
                let batch = Firestore.firestore().batch()
                var updatedCount = 0
                
                for document in snapshot.documents {
                    let messageRef = document.reference
                    batch.updateData(["status": MessageStatus.delivered.rawValue], forDocument: messageRef)
                    updatedCount += 1
                }
                
                if updatedCount > 0 {
                    batch.commit { error in
                        if let error = error {
                            print("Fehler beim Commit des Batch-Updates für Nachrichtenstatus: \(error.localizedDescription)")
                        } else {
                            print("Batch-Update erfolgreich! Nachrichtenstatus für Benutzer \(userID) auf 'delivered' aktualisiert.")
                        }
                    }
                }
            }
    }
    
    func markMessagesAsRead(forChatID chatID: String, forUserID userID: String) {
        
        Firestore.firestore().collection("chats").document(chatID).collection("messages")
            .whereField("recipientID", isEqualTo: userID)
            .whereField("status", isNotEqualTo: MessageStatus.read.rawValue)
            .getDocuments { snapshot, error in
                if let error = error {
                    return
                }
                
                guard let snapshot = snapshot, !snapshot.documents.isEmpty else {
                    return
                }
                
                let batch = Firestore.firestore().batch()
                var updatedCount = 0
                
                for document in snapshot.documents {
                    let messageRef = document.reference
                    batch.updateData(["status": MessageStatus.read.rawValue], forDocument: messageRef)
                    updatedCount += 1
                }
                
                if updatedCount > 0 {
                    batch.commit { error in
                        if let error = error {
                            print("Fehler beim Commit des Batch-Updates für Nachrichtenstatus in Chat \(chatID): \(error.localizedDescription)")
                        } else {
                            print("Batch-Update erfolgreich! Nachrichtenstatus in Chat \(chatID) für Benutzer \(userID) auf 'read' aktualisiert.")
                        }
                    }
                }
            }
    }
    
    func listenForUnreadMessagesCount(forUserID userID: String) {
        guard let unreadCounter = self.unreadCounter else {
            return
        }
        stopListeningForTotalUnreadMessages()
        
        totalUnreadListener = Firestore.firestore().collectionGroup("messages")
            .whereField("recipientID", isEqualTo: userID)
            .whereField("status", isNotEqualTo: MessageStatus.read.rawValue)
            .addSnapshotListener { snapshot, error in
                if let error = error {
                    return
                }
                
                let unreadCount = snapshot?.documents.count ?? 0
                unreadCounter.count = unreadCount
            }
    }
    
    func listenForUnreadMessagesCountForChat(chatID: String, forUserID userID: String, completion: @escaping (Int) -> Void) {
        Firestore.firestore().collection("chats").document(chatID).collection("messages")
            .whereField("recipientID", isEqualTo: userID)
            .whereField("status", isNotEqualTo: MessageStatus.read.rawValue)
            .addSnapshotListener { snapshot, error in
                if let error = error {
                    return
                }
                let unreadCount = snapshot?.documents.count ?? 0
                completion(unreadCount)
            }
    }
}

class UnreadMessageCounter: ObservableObject {
    @Published var count: Int = 0
}
