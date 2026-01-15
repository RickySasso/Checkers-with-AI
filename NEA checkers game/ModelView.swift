//
//  ModelView.swift
//  NEA checkers game
//
//  Created by Riccardo Sasso on 27/12/2024.
//

import SwiftUI

class ViewModel: ObservableObject{
    @Published var board : [[CheckersModel.Piece?]]
    @Published var currentPlayer: CheckersModel.Player
    @Published var selectedPiece: CheckersModel.Piece?
    @Published var possibleMoves: [CheckersModel.Move] = []
    @Published var playerScore = 0
    @Published var computerScore = 0
    @Published var lastUserPlayingId = 0
    
    var previousState: [[CheckersModel.Piece?]] = []
    var previousMove: CheckersModel.Move? = nil
    var currentState: [[CheckersModel.Piece?]] = []
    var currentMove: CheckersModel.Move? = nil
    var nextState: [[CheckersModel.Piece?]] = []
    
    var model : CheckersModel
    
    init(){
        model = CheckersModel()
        board = model.board
        currentPlayer = model.currentPlayer
        self.playerScore = model.playerScore
        self.computerScore = model.computerScore
    }
    
    func selectPiece(at row: Int, column: Int) {
        guard let piece = model.board[row][column], piece.player == currentPlayer else {
            selectedPiece = nil
            possibleMoves = []
            return
        }
        
        let allMoves = model.calculateAllMoves(currentPlayer)
        
        selectedPiece = piece
        possibleMoves = model.calculateMoves(for: piece)
        possibleMoves = possibleMoves.filter { allMoves.contains($0) }
    }
    
    func movePiece(to row: Int, col: Int) {
        let newMove = CheckersModel.Move(from: selectedPiece!.position, to: (row, col))
        model.movePiece(newMove)
        board = model.board
        
        // Update local variables to change the current player
        currentPlayer = model.currentPlayer
        selectedPiece = nil
        possibleMoves = []
    }
    
    func isGameEnded() -> Bool{
        return model.isGameEnded()
    }
    
    func isGameDraw() -> Bool{
        print("game draw")
        return model.isDraw
    }
    
    func resetGame() {
        model.resetBoard()
        board = model.board
        currentPlayer = model.currentPlayer
    }
    
    func trainAI(_ redAgent: Agent, _ blackAgent: Agent) {
        model.isInTraining = true
        while !isGameEnded() {
            trainStep(redAgent, blackAgent)
        }
    }
    
    func trainStep(_ redAgent: Agent, _ blackAgent: Agent) {
        let player = currentPlayer == .red ? redAgent : blackAgent
        let playerColor = currentPlayer
        let otherPlayer = currentPlayer != .red ? redAgent : blackAgent
        let otherPlayerColor = currentPlayer != .red ? CheckersModel.Player.red : .black
        
        var allMoves = model.calculateAllMoves(currentPlayer)
        let chosenMove = player.playMove(currentState: board, moves: allMoves)
        
        // Save current state of the board because we will need it to update the q table later
        currentState = board
        currentMove = chosenMove
        
        selectPiece(at: chosenMove.from.row, column: chosenMove.from.column)
        movePiece(to: chosenMove.to.row, col: chosenMove.to.column)
        
        nextState = board
        
        if !isGameEnded() {
            // Calculate the reward for the current position
            let playerReward = model.calculateReward(player: playerColor)
            let otherPlayerReward = model.calculateReward(player: otherPlayerColor)
            
            allMoves = model.calculateAllMoves(currentPlayer)
            
            // Update the q values if possible
            player.updateQTable(previousState: currentState, move: currentMove, currentState: nextState, moves: allMoves, reward: playerReward)
            if !previousState.isEmpty {
                otherPlayer.updateQTable(previousState: previousState, move: previousMove, currentState: currentState, moves: allMoves, reward: otherPlayerReward)
            }
            
            previousState = currentState
            previousMove = chosenMove
        } //else { print("\(playerColor) wins") }
    }
    
    func aiPlayMove(_ agent: Agent) {
        let allMoves = model.calculateAllMoves(currentPlayer)
        let chosenMove = agent.playMove(currentState: board, moves: allMoves)
        
        currentMove = chosenMove
        
        selectPiece(at: chosenMove.from.row, column: chosenMove.from.column)
        movePiece(to: chosenMove.to.row, col: chosenMove.to.column)
    }
    
    func getScore(_ player: String) -> Int{
        if player == "red"{
            return model.playerScore
        }
        else{
            return model.computerScore
        }
    }
    
    func resetScore(){
        model.resetScore()
        playerScore = model.playerScore
        computerScore = model.computerScore
    }
}
