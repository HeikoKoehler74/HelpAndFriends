//
//  BackgroundView.swift
//  Abschlussprojekt
//
//  Created by Heiko Köhler on 13.04.25.
//

import SwiftUI

struct BackgroundView: View {
    var body: some View {
        
        GeometryReader { geometry in
            LinearGradient(
                gradient: Gradient(colors: [Color(#colorLiteral(red: 0.2392156869, green: 0.6745098233, blue: 0.9686274529, alpha: 1)), Color(#colorLiteral(red: 0.5843137503, green: 0.9882353544, blue: 0.9333333435, alpha: 1))]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea(.keyboard)
        }
    }
}

#Preview {
    BackgroundView()
}
