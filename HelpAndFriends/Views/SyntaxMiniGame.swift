//
//  SyntaxMiniGame.swift
//  HelpAndFriends
//
//  Created by Heiko Köhler on 28.05.25.
//

import SwiftUI
import SpriteKit

struct SyntaxMiniGame: View {
    @Environment(\.dismiss) var dismiss
    
    var scene: SKScene {
        let scene = GameScene()
        scene.size = CGSize(width: UIScreen.main.bounds.width, height: UIScreen.main.bounds.height)
        scene.scaleMode = .resizeFill
        scene.dismissAction = {
            self.dismiss()
        }
        return scene
    }
    
    var body: some View {
        SpriteView(scene: scene)
            .ignoresSafeArea()
            .toolbar(.hidden, for: .navigationBar)
            .toolbar(.hidden, for: .tabBar)
    }
}

#Preview {
    SyntaxMiniGame()
}
