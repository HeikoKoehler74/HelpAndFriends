//
//  MessageBubbleView.swift
//  HelpAndFriends
//
//  Created by Heiko Köhler on 16.05.25.
//

import SwiftUI

struct MyMessageView: View {
    let message: ChatMessage
    let myMessageColor: Color
    
    var body: some View {
        HStack(alignment: .bottom) {
            Spacer()
            VStack(alignment: .trailing) {
                Text(message.text)
                    .padding(.horizontal)
                    .padding(.vertical, 8)
                    .background(myMessageColor)
                    .foregroundColor(.white)
                    .cornerRadius(8)
                
                HStack(spacing: 2) {
                    if message.status == .sent {
                        Text("Gesendet")
                            .font(.caption2)
                            .foregroundColor(.gray)
                    } else if message.status == .delivered {
                        Text("Zugestellt")
                            .font(.caption2)
                            .foregroundColor(.blue)
                    } else if message.status == .read {
                        Text("Gelesen")
                            .font(.caption2)
                            .foregroundColor(.green)
                    }
                    // Optional: Zeitstempel anzeigen
                    Text(message.sentDate, style: .time)
                        .font(.caption2)
                        .foregroundColor(.gray)
                }
            }
        }
    }
}

struct OtherMessageView: View {
    let message: ChatMessage
    let otherMessageColor: Color
    
    var body: some View {
        HStack {
            VStack(alignment: .leading) {
                Text(message.transmitterName)
                    .font(.caption)
                    .foregroundColor(.gray)
                Text(message.text)
                    .padding(.horizontal)
                    .padding(.vertical, 8)
                    .background(otherMessageColor)
                    .foregroundColor(.black)
                    .cornerRadius(8)
            }
            Spacer()
        }
    }
}

struct MessageBubbleView: View {
    let message: ChatMessage
    let isCurrentUser: Bool
    let myMessageColor: Color
    let otherMessageColor: Color
    
    var body: some View {
        if isCurrentUser {
            MyMessageView(message: message, myMessageColor: myMessageColor)
        } else {
            OtherMessageView(message: message, otherMessageColor: otherMessageColor)
        }
    }
}
