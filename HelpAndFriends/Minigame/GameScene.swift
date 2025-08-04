//
//  GameScene.swift
//  HelpAndFriends
//
//  Created by Heiko Köhler on 28.05.25.
//

import SpriteKit
import GameplayKit

class GameScene: SKScene, SKPhysicsContactDelegate {
    
    var paddle: SKSpriteNode!
    var ball: SKSpriteNode!
    var scoreLabel: SKLabelNode!
    var gameOverLabel: SKLabelNode!
    var restartButton: SKLabelNode!
    var activeBalls: [SKSpriteNode] = []
    var goldenBrickNode: SKSpriteNode?
    var bricksVerticalOffset: CGFloat = 0.0
    let maxBalls = 3
    
    var score: Int = 0 {
        didSet {
            scoreLabel.text = "Punkte: \(score)"
        }
    }
    
    var isGameOver: Bool = false
    var dismissAction: (() -> Void)?
    
    enum PhysicsCategory {
        static let none: UInt32 = 0
        static let all: UInt32 = UInt32.max
        static let ball: UInt32 = 0b1
        static let paddle: UInt32 = 0b10
        static let brick: UInt32 = 0b100
        static let wall: UInt32 = 0b1000
        static let bottom: UInt32 = 0b10000
        static let goldenBrick: UInt32 = 0b100000
    }
    
    override func didMove(to view: SKView) {
        physicsWorld.contactDelegate = self
        physicsWorld.gravity = .zero
        
        self.isUserInteractionEnabled = true
        
        setupBackground()
        setupWallsAndBottom()
        setupPaddle()
        setupScoreLabel()
        setupGameOverAndRestartElements()
        
        startGame()
    }
    
    // MARK: - Setup Funktionen
    
    func setupBackground() {
        backgroundColor = SKColor(red: 0.31, green: 0.09, blue: 0.81, alpha: 1.0)
    }
    
    func setupWallsAndBottom() {
        let topWall = SKNode()
        topWall.physicsBody = SKPhysicsBody(edgeFrom: CGPoint(x: frame.minX, y: frame.maxY), to: CGPoint(x: frame.maxX, y: frame.maxY))
        topWall.physicsBody?.categoryBitMask = PhysicsCategory.wall
        addChild(topWall)
        
        let leftWall = SKNode()
        leftWall.physicsBody = SKPhysicsBody(edgeFrom: CGPoint(x: frame.minX, y: frame.minY), to: CGPoint(x: frame.minX, y: frame.maxY))
        leftWall.physicsBody?.categoryBitMask = PhysicsCategory.wall
        addChild(leftWall)
        
        let rightWall = SKNode()
        rightWall.physicsBody = SKPhysicsBody(edgeFrom: CGPoint(x: frame.maxX, y: frame.minY), to: CGPoint(x: frame.maxX, y: frame.maxY))
        rightWall.physicsBody?.categoryBitMask = PhysicsCategory.wall
        addChild(rightWall)
        
        let bottomRect = CGRect(x: frame.minX, y: frame.minY, width: frame.width, height: 1)
        let bottom = SKNode()
        bottom.physicsBody = SKPhysicsBody(edgeLoopFrom: bottomRect)
        bottom.physicsBody?.isDynamic = false
        bottom.physicsBody?.categoryBitMask = PhysicsCategory.bottom
        bottom.physicsBody?.contactTestBitMask = PhysicsCategory.ball
        addChild(bottom)
    }
    
    func setupSyntaxInstitutText() {
        for node in children {
            if node.physicsBody?.categoryBitMask == PhysicsCategory.brick || node.physicsBody?.categoryBitMask == PhysicsCategory.goldenBrick {
                node.removeFromParent()
            }
        }
        
        goldenBrickNode = nil
        let text = ["I","❤️","SYNTAX", "INSTITUT"]
        let blockSize: CGSize = CGSize(width: 35, height: 35)
        let spacing: CGFloat = 5
        var allPossibleBrickPositions: [SKSpriteNode] = []
        var startY: CGFloat = frame.maxY - 100 - bricksVerticalOffset
        
        for (lineIndex, line) in text.enumerated() {
            let lineLength = CGFloat(line.count) * (blockSize.width + spacing) - spacing
            let startX: CGFloat = (frame.width - lineLength) / 2
            startY -= (lineIndex == 0 ? 0 : (blockSize.height + spacing))
            
            for (charIndex, char) in line.enumerated() {
                if char != " " {
                    let brick = SKSpriteNode(color: SKColor(red: 0.14, green: 0.82, blue: 0.92, alpha: 1.0), size: blockSize)
                    brick.position = CGPoint(x: startX + CGFloat(charIndex) * (blockSize.width + spacing) + (blockSize.width / 2),
                                             y: startY - (blockSize.height / 2))
                    if brick.position.y < paddle.position.y + paddle.size.height + 50 {
                        continue
                    }
                    
                    brick.physicsBody = SKPhysicsBody(rectangleOf: blockSize)
                    brick.physicsBody?.isDynamic = false
                    brick.physicsBody?.categoryBitMask = PhysicsCategory.brick
                    brick.physicsBody?.contactTestBitMask = PhysicsCategory.ball
                    
                    let charLabel = SKLabelNode(fontNamed: "Chalkduster")
                    charLabel.text = String(char)
                    charLabel.fontSize = 14
                    charLabel.fontColor = .white
                    charLabel.verticalAlignmentMode = .center
                    charLabel.horizontalAlignmentMode = .center
                    brick.addChild(charLabel)
                    
                    allPossibleBrickPositions.append(brick)
                }
            }
        }
        
        if let randomGoldenBrick = allPossibleBrickPositions.randomElement() {
            randomGoldenBrick.color = SKColor(red: 0.99609375, green: 0.83984375, blue: 0.0, alpha: 1.0)
            randomGoldenBrick.physicsBody?.categoryBitMask = PhysicsCategory.goldenBrick
            randomGoldenBrick.physicsBody?.contactTestBitMask = PhysicsCategory.ball
            goldenBrickNode = randomGoldenBrick
        }
        
        for brick in allPossibleBrickPositions {
            addChild(brick)
        }
    }
    
    func createBall(at position: CGPoint) -> SKSpriteNode {
        let newBall = SKSpriteNode(color: SKColor.red, size: CGSize(width: 15, height: 15))
        newBall.position = position
        newBall.physicsBody = SKPhysicsBody(circleOfRadius: newBall.size.width )
        newBall.physicsBody?.isDynamic = true
        newBall.physicsBody?.affectedByGravity = false
        newBall.physicsBody?.restitution = 1.0
        newBall.physicsBody?.friction = 0.0
        newBall.physicsBody?.linearDamping = 0.0
        newBall.physicsBody?.categoryBitMask = PhysicsCategory.ball
        newBall.physicsBody?.collisionBitMask = PhysicsCategory.paddle | PhysicsCategory.brick | PhysicsCategory.wall | PhysicsCategory.bottom | PhysicsCategory.goldenBrick
        newBall.physicsBody?.contactTestBitMask = PhysicsCategory.paddle | PhysicsCategory.brick | PhysicsCategory.bottom | PhysicsCategory.goldenBrick
        addChild(newBall)
        activeBalls.append(newBall)
        return newBall
    }
    
    func setupPaddle() {
        paddle = SKSpriteNode(color: SKColor.white, size: CGSize(width: 90, height: 15))
        paddle.position = CGPoint(x: frame.midX, y: frame.minY + 80)
        paddle.physicsBody = SKPhysicsBody(rectangleOf: paddle.size)
        paddle.physicsBody?.isDynamic = false
        paddle.physicsBody?.categoryBitMask = PhysicsCategory.paddle
        paddle.physicsBody?.contactTestBitMask = PhysicsCategory.ball
        addChild(paddle)
    }
    
    func setupScoreLabel() {
        scoreLabel = SKLabelNode(fontNamed: "Chalkduster")
        scoreLabel.text = "Punkte: 0"
        scoreLabel.fontSize = 20
        scoreLabel.fontColor = SKColor.white
        scoreLabel.position = CGPoint(x: frame.minX + 80, y: frame.maxY - 60)
        addChild(scoreLabel)
    }
    
    func setupGameOverAndRestartElements() {
        gameOverLabel = SKLabelNode(fontNamed: "Chalkduster")
        gameOverLabel.text = "GAME OVER!"
        gameOverLabel.fontSize = 40
        gameOverLabel.fontColor = SKColor.red
        gameOverLabel.position = CGPoint(x: frame.midX, y: frame.midY + 50)
        gameOverLabel.isHidden = true
        gameOverLabel.zPosition = 10
        //gameOverLabel.isUserInteractionEnabled = false
        gameOverLabel.name = "gameOverLabel"
        addChild(gameOverLabel)
        
        restartButton = SKLabelNode(fontNamed: "Chalkduster")
        restartButton.text = "Neues Spiel starten"
        restartButton.fontSize = 25
        restartButton.fontColor = SKColor.white
        restartButton.verticalAlignmentMode = .center
        restartButton.horizontalAlignmentMode = .center
        restartButton.position = CGPoint(x: frame.midX, y: frame.midY - 50)
        restartButton.name = "restartButton"
        restartButton.isHidden = true
        restartButton.isUserInteractionEnabled = false
        restartButton.zPosition = 10
        addChild(restartButton)
        
        let exitButton = SKLabelNode(fontNamed: "Chalkduster")
        exitButton.text = "Spiel Beenden"
        exitButton.fontSize = 25
        exitButton.fontColor = SKColor.white
        exitButton.verticalAlignmentMode = .center
        exitButton.horizontalAlignmentMode = .center
        exitButton.position = CGPoint(x: frame.midX, y: restartButton.position.y - 60)
        exitButton.name = "exitButton"
        exitButton.isHidden = true
        exitButton.isUserInteractionEnabled = false
        exitButton.zPosition = 10
        addChild(exitButton)
    }
    
    // MARK: - Spielzustands-Management
    
    func startGame() {
        isGameOver = false
        gameOverLabel.isHidden = true
        restartButton.isHidden = true
        
        for ballNode in activeBalls {
            ballNode.removeFromParent()
        }
        activeBalls.removeAll()
        setupSyntaxInstitutText()
        ball = createBall(at: CGPoint.zero)
        ball.physicsBody?.isDynamic = true
        ball.physicsBody?.velocity = .zero
        
        let randomX = CGFloat.random(in: frame.minX + ball.size.width/2 ... frame.maxX - ball.size.width/2)
        ball.position = CGPoint(x: randomX, y: paddle.position.y + paddle.size.height / 2 + ball.size.height / 2 + 10)
        
        let minImpulse: CGFloat = 7
        let maxImpulse: CGFloat = 10
        let randomDx = CGFloat.random(in: minImpulse...maxImpulse) * (Bool.random() ? 1 : -1)
        let randomDy = CGFloat.random(in: minImpulse...maxImpulse)
        ball.physicsBody?.applyImpulse(CGVector(dx: randomDx, dy: randomDy))
        
    }
    
    func gameOver() {
        isGameOver = true
        gameOverLabel.isHidden = false
        restartButton.isHidden = false
        
        if let exitButton = childNode(withName: "exitButton") as? SKLabelNode {
            exitButton.isHidden = false
        }
        
        for ballNode in activeBalls {
            ballNode.physicsBody = nil
            ballNode.removeFromParent()
        }
        activeBalls.removeAll()
        
        for node in children {
            if node.physicsBody?.categoryBitMask == PhysicsCategory.brick || node.physicsBody?.categoryBitMask == PhysicsCategory.goldenBrick {
                node.removeFromParent()
            }
        }
        
        paddle.isUserInteractionEnabled = false
        self.isUserInteractionEnabled = true
    }
    
    func resetGame() {
        gameOverLabel.isHidden = true
        restartButton.isHidden = true
        
        if let exitButton = childNode(withName: "exitButton") as? SKLabelNode {
            exitButton.isHidden = true
            exitButton.isUserInteractionEnabled = false
        }
        
        score = 0
        bricksVerticalOffset = 0.0
        
        paddle.position = CGPoint(x: frame.midX, y: frame.minY + 50)
        paddle.isUserInteractionEnabled = true
        
        startGame()
    }
    
    
    // MARK: - Touches Handling
    
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let location = touch.location(in: self)
        
        if !restartButton.isHidden && restartButton.contains(location) {
            resetGame()
            return
        }
        
        if !gameOverLabel.isHidden, let exitButton = childNode(withName: "exitButton") as? SKLabelNode, exitButton.contains(location) {
            resetGame()
            dismissAction?()
            return
        }
        
        if isGameOver {
            return
        }
    }
    
    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        if !isGameOver {
            for touch in touches {
                let location = touch.location(in: self)
                paddle.position.x = location.x.clamped(to: frame.minX + paddle.size.width / 2 ... frame.maxX - paddle.size.width / 2)
            }
        }
    }
    
    // MARK: - SKPhysicsContactDelegate
    
    func didBegin(_ contact: SKPhysicsContact) {
        var firstBody: SKPhysicsBody
        var secondBody: SKPhysicsBody
        
        if contact.bodyA.categoryBitMask < contact.bodyB.categoryBitMask {
            firstBody = contact.bodyA
            secondBody = contact.bodyB
        } else {
            firstBody = contact.bodyB
            secondBody = contact.bodyA
        }
        
        if ((firstBody.categoryBitMask & PhysicsCategory.ball != 0) &&
            (secondBody.categoryBitMask & PhysicsCategory.brick != 0)) {
            if let brick = secondBody.node as? SKSpriteNode {
                brick.removeFromParent()
                score += 1
                checkAllBricksRemoved()
            }
        }
        
        if ((firstBody.categoryBitMask & PhysicsCategory.ball != 0) &&
            (secondBody.categoryBitMask & PhysicsCategory.goldenBrick != 0)) {
            if let goldenBrick = secondBody.node as? SKSpriteNode {
                let spawnPosition = goldenBrick.position
                goldenBrick.removeFromParent()
                score += 10
                
                if activeBalls.count < maxBalls {
                    let newBall = createBall(at: spawnPosition)
                    
                    let minImpulse: CGFloat = 3
                    let maxImpulse: CGFloat = 5
                    let randomDx = CGFloat.random(in: minImpulse...maxImpulse) * (Bool.random() ? 1 : -1)
                    let randomDy = CGFloat.random(in: minImpulse...maxImpulse) * (Bool.random() ? 1 : -1)
                    newBall.physicsBody?.applyImpulse(CGVector(dx: randomDx, dy: randomDy))
                } else {
                    print("Maximale Anzahl an Bällen erreicht, kein neuer Ball gespawnt.")
                }
                
                checkAllBricksRemoved()
            }
        }
        
        // Kollision: Ball und Boden
        if ((firstBody.categoryBitMask & PhysicsCategory.ball != 0) &&
            (secondBody.categoryBitMask & PhysicsCategory.bottom != 0)) {
            
            if let ballNode = firstBody.node as? SKSpriteNode {
                if let index = activeBalls.firstIndex(of: ballNode) {
                    ballNode.removeFromParent()
                    activeBalls.remove(at: index)
                    
                    if activeBalls.isEmpty {
                        gameOver()
                    }
                }
            }
        }
    }
    
    func checkAllBricksRemoved() {
        var bricksRemaining = false
        for node in children {
            if node.physicsBody?.categoryBitMask == PhysicsCategory.brick || node.physicsBody?.categoryBitMask == PhysicsCategory.goldenBrick {
                bricksRemaining = true
                break
            }
        }
        
        if !bricksRemaining {
            loadNextLevel()
        }
    }
    
    func loadNextLevel() {
        bricksVerticalOffset += 20.0
        
        let lowestBrickYThreshold: CGFloat = paddle.position.y + paddle.size.height + 70
        
        if (frame.maxY - 100 - bricksVerticalOffset) < lowestBrickYThreshold {
            gameOver()
            return
        }
        setupSyntaxInstitutText()
        
        if let currentBall = ball {
            currentBall.physicsBody?.velocity = .zero
            let randomX = CGFloat.random(in: frame.minX + currentBall.size.width/2 ... frame.maxX - currentBall.size.width/2)
            currentBall.position = CGPoint(x: randomX, y: paddle.position.y + paddle.size.height / 2 + currentBall.size.height / 2 + 10)
            let minImpulse: CGFloat = 7
            let maxImpulse: CGFloat = 10
            let randomDx = CGFloat.random(in: minImpulse...maxImpulse) * (Bool.random() ? 1 : -1)
            let randomDy = CGFloat.random(in: minImpulse...maxImpulse)
            currentBall.physicsBody?.applyImpulse(CGVector(dx: randomDx, dy: randomDy))
        }
    }
}

// MARK: - Extension zum Klemmen von Werten

extension Comparable {
    func clamped(to range: ClosedRange<Self>) -> Self {
        if self < range.lowerBound {
            return range.lowerBound
        } else if self > range.upperBound {
            return range.upperBound
        } else {
            return self
        }
    }
}
