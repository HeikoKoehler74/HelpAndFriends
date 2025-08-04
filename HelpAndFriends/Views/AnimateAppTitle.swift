//
//  AnimateAppTitle.swift
//  HelpAndFriends
//
//  Created by Heiko Köhler on 27.05.25.
//

import SwiftUI

struct AnimateAppTitle: View {
    let text = "Help & Friends"
    @State private var shimmerProgress: CGFloat = 0.0
    
    var body: some View {
        Text(text)
            .font(.system(size: 50, weight: .bold, design: .rounded))
            .foregroundColor(.white)
            .multilineTextAlignment(.center)
            .padding(20)
            .overlay(
                GeometryReader { geometry in
                    let shimmerWidth = geometry.size.width * 1.0
                    let startX = -shimmerWidth
                    let endX = geometry.size.width + shimmerWidth
                    let currentX = startX + shimmerProgress * (endX - startX)
                    
                    LinearGradient(gradient: Gradient(colors: [.clear, .blue.opacity(0.7), .clear]), startPoint: .leading, endPoint: .trailing)
                        .frame(width: shimmerWidth)
                        .frame(height: geometry.size.height)
                        .offset(x: currentX)
                        .mask(
                            Text(text)
                                .font(.system(size: 50, weight: .bold, design: .rounded))
                                .multilineTextAlignment(.center)
                                .padding(20)
                        )
                }
            )
            .frame(minWidth: 0, maxWidth: .infinity, minHeight: 0, maxHeight: .infinity)
            .onAppear {
                shimmerProgress = 0.0
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    withAnimation(.easeInOut(duration: 2.0).repeatCount(30, autoreverses: false)) {
                        shimmerProgress = 1.0
                    }
                }
            }
    }
}



#Preview {
    LoginView()
        .environmentObject(LoginViewModel())
}
