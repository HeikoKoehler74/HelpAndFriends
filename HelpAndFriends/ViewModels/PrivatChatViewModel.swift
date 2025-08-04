//
//  PrivatChatViewModel.swift
//  HelpAndFriends
//
//  Created by Heiko Köhler on 16.05.25.
//

import SwiftUI
import FirebaseFirestore
import FirebaseAuth
import Foundation

@MainActor
class PrivateChatViewModel: ObservableObject {
    let searchQueryID: String
    let otherUserID: String
    @Published var messageText: String = ""
    @Published var messages: [ChatMessage] = []
    @Published var isEditing: Bool = false
    @Published var messageTextHeight: CGFloat = 30
    private var messageListener: ListenerRegistration?
    
    init(searchQueryID: String, otherUserID: String) {
        self.searchQueryID = searchQueryID
        self.otherUserID = otherUserID
        loadInitialMessages()
    }
    
    deinit {
        messageListener?.remove()
    }
    
    func stopListening() {
        messageListener?.remove()
        messageListener = nil
    }
    
    func loadInitialMessages() {
        messageListener = Firestore.firestore().collection("chats")
            .document(searchQueryID)
            .collection("messages")
            .order(by: "sentDate")
            .addSnapshotListener { [weak self] snapshot, error in
                guard let self = self else { return }
                if let error = error {
                    return
                }
                
                guard let documents = snapshot?.documents else {
                    self.messages = []
                    return
                }
                
                self.messages = documents.compactMap { document -> ChatMessage? in
                    let data = document.data()
                    
                    guard let text = data["text"] as? String,
                          let sentDate = data["sentDate"] as? Timestamp,
                          let transmitterID = data["transmitterID"] as? String,
                          let recipientID = data["recipientID"] as? String,
                          let transmitterName = data["transmitterName"] as? String,
                          let recipientName = data["recipientName"] as? String,
                          let statusString = data["status"] as? String,
                          let status = MessageStatus(rawValue: statusString)
                    else {
                        return nil
                    }
                    return ChatMessage(
                        id: document.documentID,
                        searchQueryID: self.searchQueryID,
                        transmitterID: transmitterID,
                        recipientID: recipientID,
                        transmitterName: transmitterName,
                        recipientName: recipientName,
                        text: text,
                        sentDate: sentDate.dateValue(),
                        status: status
                    )
                }
                self.messages.sort(by: { $0.sentDate < $1.sentDate })
            }
    }
    
    func sendMessage() {
        guard let currentUserID = Auth.auth().currentUser?.uid else {
            return
        }
        
        Task {
            do {
                let currentUserSnapshot = try await Firestore.firestore().collection("users").document(currentUserID).getDocument()
                let currentUserName = currentUserSnapshot.data()?["userName"] as? String ?? "Unbekannt"
                
                let otherUserSnapshot = try await Firestore.firestore().collection("users").document(otherUserID).getDocument()
                let otherUserName = otherUserSnapshot.data()?["userName"] as? String ?? "Unbekannt"
                
                let textToSend = messageText
                messageText = ""
                messageTextHeight = 30
                isEditing = false
                
                let messageData: [String: Any] = [
                    "searchQueryID": searchQueryID,
                    "transmitterID": currentUserID,
                    "recipientID": otherUserID,
                    "transmitterName": currentUserName,
                    "recipientName": otherUserName,
                    "text": textToSend,
                    "sentDate": Timestamp(date: Date()),
                    "status": MessageStatus.sent.rawValue
                ]
                
                let chatDocumentRef = Firestore.firestore().collection("chats").document(searchQueryID)
                let messagesCollectionRef = chatDocumentRef.collection("messages")
                
                try await chatDocumentRef.setData([:], merge: true)
                
                let addedDocumentReference = try await messagesCollectionRef.addDocument(data: messageData)
                
            } catch {
                print("Fehler beim Senden der Nachricht oder Erstellen des Chat-Dokuments: \(error)")
            }
        }
    }
    
    
}

