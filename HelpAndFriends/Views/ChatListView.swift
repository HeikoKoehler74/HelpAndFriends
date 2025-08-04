//
//  ChatListView.swift
//  HelpAndFriends
//
//  Created by Heiko Köhler on 16.05.25.
//

import SwiftUI
import FirebaseAuth
import FirebaseFirestore

struct ChatListView: View {
    @StateObject var viewModel = ChatListViewModel()
    @EnvironmentObject var unreadMessageCounter: UnreadMessageCounter
    @EnvironmentObject var chatService: ChatService
    
    var body: some View {
        ZStack {
            BackgroundView()
            
            VStack(spacing: 0) {
                Text("Meine Chats")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(.primary)
                    .padding(.bottom, 5)
                    .padding(.horizontal)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.top, 10)
                
                List {
                    ForEach(viewModel.groupedChats, id: \.searchQueryID) { chatGroup in
                        NavigationLink(destination: PrivateChatView(
                            searchQueryTitle: chatGroup.searchQueryTitle,
                            otherUserName: chatGroup.otherUserName,
                            searchQueryID: chatGroup.searchQueryID,
                            otherUserID: chatGroup.otherUserID,
                            isPresented: .constant(true)
                        )) {
                            HStack {
                                VStack(alignment: .leading) {
                                    Text(chatGroup.searchQueryTitle)
                                        .font(.headline)
                                    Text("Chat mit \(chatGroup.otherUserName)")
                                        .font(.subheadline)
                                        .foregroundColor(.gray)
                                }
                                Spacer()
                                if let unreadCount = viewModel.unreadCounts[chatGroup.searchQueryID], unreadCount > 0 {
                                    Text("\(unreadCount)")
                                        .font(.caption)
                                        .foregroundColor(.white)
                                        .padding(5)
                                        .background(Color.red)
                                        .clipShape(Circle())
                                }
                            }
                        }
                    }
                }
                .scrollContentBackground(.hidden)
            }
        }
        .onAppear {
            viewModel.setChatService(chatService)
            
            if let currentUser = Auth.auth().currentUser {
                viewModel.loadChats(forUserID: currentUser.uid)
            } else {
                print("Kein Benutzer angemeldet, kann Chats nicht laden.")
            }
        }
        
    }
}


//#Preview {
//    ChatListView()
//}
