//
//  PrivatChatView.swift
//  HelpAndFriends
//
//  Created by Heiko Köhler on 16.05.25.
//

import SwiftUI
import FirebaseAuth

struct PrivateChatView: View {
    @EnvironmentObject var chatService: ChatService
    let searchQueryTitle: String
    let otherUserName: String
    @Binding var isPresented: Bool
    @StateObject var viewModel: PrivateChatViewModel
    let myMessageColor = Color(red: 0.2392156869, green: 0.6745098233, blue: 0.9686274529)
    let otherMessageColor = Color(red: 0.5843137503, green: 0.9882353544, blue: 0.9333333435)
    
    init(searchQueryTitle: String, otherUserName: String, searchQueryID: String, otherUserID: String, isPresented: Binding<Bool>) {
        self.searchQueryTitle = searchQueryTitle
        self.otherUserName = otherUserName
        _isPresented = isPresented
        _viewModel = StateObject(wrappedValue: PrivateChatViewModel(searchQueryID: searchQueryID, otherUserID: otherUserID))
    }
    
    var body: some View {
        ZStack {
            GeometryReader { geometry in
                LinearGradient(
                    gradient: Gradient(colors: [Color(#colorLiteral(red: 0.2392156869, green: 0.6745098233, blue: 0.9686274529, alpha: 0.298013245)), Color(#colorLiteral(red: 0.5843137503, green: 0.9882353544, blue: 0.9333333435, alpha: 0.298013245))]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea(.keyboard)
            }
            
            VStack(spacing: 0) {
                VStack(alignment: .center) {
                    Text("Privatchat mit \(otherUserName)")
                        .font(.headline)
                        .padding(.bottom, 5)
                    Text(searchQueryTitle)
                        .font(.subheadline)
                        .foregroundColor(.white)
                        .padding(.bottom, 10)
                }
                .padding()
                .frame(maxWidth: .infinity, alignment: .center)
                .background(Color(#colorLiteral(red: 0.1411764771, green: 0.3960784376, blue: 0.5647059083, alpha: 1)).opacity(0.5))
                
                .cornerRadius(15)
                .padding(.horizontal)
                .padding(.top)
                
                ScrollView {
                    ScrollViewReader { scrollViewProxy in
                        VStack(alignment: .leading) {
                            ForEach(viewModel.messages) { message in
                                MessageBubbleView(message: message, isCurrentUser: message.transmitterID == Auth.auth().currentUser?.uid, myMessageColor: myMessageColor, otherMessageColor: otherMessageColor)
                                    .padding(.horizontal)
                                    .padding(.bottom, 8)
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .onAppear {
                            if let lastMessage = viewModel.messages.last {
                                scrollViewProxy.scrollTo(lastMessage.id, anchor: .bottom)
                            }
                            if let currentUser = Auth.auth().currentUser {
                                chatService.markMessagesAsRead(forChatID: viewModel.searchQueryID, forUserID: currentUser.uid)
                            }
                        }
                        .onChange(of: viewModel.messages) { _, newMessages in
                            if let lastMessage = newMessages.last {
                                scrollViewProxy.scrollTo(lastMessage.id, anchor: .bottom)
                            }
                        }
                    }
                }
                .frame(maxHeight: .infinity)
                .padding(.top, 3)
                
                // Eingabebereich
                HStack(alignment: .bottom) {
                    TextField("Nachricht", text: $viewModel.messageText, axis: .vertical)
                        .lineLimit(1...4)
                        .frame(height: viewModel.messageTextHeight)
                        .padding(.horizontal)
                        .padding(.vertical, 8)
                        .background(Color(.white))
                        .cornerRadius(8)
                        .onTapGesture {
                            viewModel.isEditing = true
                        }
                        .onChange(of: viewModel.messageText) { _, newValue in
                            let lines = newValue.components(separatedBy: .newlines).count
                            viewModel.messageTextHeight = CGFloat(min(lines, 4)) * 20 + 30
                            viewModel.isEditing = !newValue.isEmpty
                        }
                    
                    if viewModel.isEditing && !viewModel.messageText.isEmpty {
                        Button {
                            viewModel.sendMessage()
                        } label: {
                            Image(systemName: "arrow.up.circle.fill")
                                .font(.title2)
                                .foregroundColor(.blue)
                        }
                        .padding(.trailing)
                    }
                }
                .padding()
            }
        }
    }
}


#Preview {
    PrivateChatView(searchQueryTitle: "Suche netten Babysitter für Freitagabend", otherUserName: "Meine Frau", searchQueryID: "someChatID", otherUserID: "someUserID", isPresented: .constant(true))
}
