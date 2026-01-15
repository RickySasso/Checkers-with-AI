//
//  AgentRed.swift
//  NEA checkers game
//
//  Created by Riccardo Sasso on 30/12/2024.
//

import Foundation

//Codable wrapper for saving and loading
struct QTableEntry: Codable {
    let stateActionPair: StateActionPair
    let reward: Float
}

class StateActionPair: Equatable, Hashable,Codable {
    var state: [[CheckersModel.Piece?]]
    var action: CheckersModel.Move
    
    init(state: [[CheckersModel.Piece?]], action: CheckersModel.Move) {
        self.state = state
        self.action = action
    }
    
    static func ==(lhs: StateActionPair, rhs: StateActionPair) -> Bool {
        return lhs.state == rhs.state && lhs.action == rhs.action
    }
    
    func hash(into hasher: inout Hasher) {
        hasher.combine(state)
        hasher.combine(action.from.row)
        hasher.combine(action.from.column)
        hasher.combine(action.to.row)
        hasher.combine(action.to.column)
    }
}

class Agent: ObservableObject, Observable {
    typealias Move = CheckersModel.Move
    typealias Piece = CheckersModel.Piece
    typealias Player = CheckersModel.Player
    
    private var qTable : [StateActionPair : Float] = [:]
    private var learningRate : Float
    private var discountFactor : Float
    private var exploratoryActionProbability : Double
    private var playerColor: CheckersModel.Player
    
    //Initialize and Load Q-Table
    init (learningRate : Float, discountFactor : Float, exploratoryActionProbability : Double, playerColor: Player) {
        self.learningRate = learningRate
        self.discountFactor = discountFactor
        self.exploratoryActionProbability = exploratoryActionProbability
        self.playerColor = playerColor
//        loadQTableFromFile() // Restore previous learning
    }
    
    func getBestMove(currentState: [[Piece?]], moves: [Move]) -> (Move, Float) {
        // Initialise variable, these values mean nothing
        // - Infinity is used so that any move that appears will always have a greater value
        var chosenMoves: [Move] = []
        var bestReward: Float = -Float.infinity
        
        for move in moves {
            // If state has never been seen by the agent, initialise its reward to 0 for every possible action
            let newStateActionPair = StateActionPair(state: currentState, action: move)
            if qTable[newStateActionPair] == nil {
                qTable[newStateActionPair] = 0
            }
            
            // Chose best move by looking at which already explored move has the best current reward
            let newReward = qTable[newStateActionPair]!
            if newReward > bestReward {
                bestReward = newReward
                chosenMoves = [move]
            } else if newReward == bestReward { chosenMoves.append(move) }
        }
        
        return (chosenMoves.randomElement()!, bestReward)
    }
    
    func playMove(currentState: [[Piece?]], moves: [Move]) -> Move {
        let chosenMove: Move = getBestMove(currentState: currentState, moves: moves).0
        
        // In exploratoryActionProbability% cases, the AI will try a random move
        if Double.random(in: 0.0 ..< 1.0) < exploratoryActionProbability { return moves.randomElement()! }
        
        return chosenMove
    }
    
    func updateQTable(previousState: [[Piece?]], move: Move?, currentState: [[Piece?]], moves: [Move], reward: Int) {
        let nextGreatestReward: Float = getBestMove(currentState: currentState, moves: moves).1
        let currentReward: Float = qTable[StateActionPair(state: previousState, action: move!)] ?? 0.0
        
        let newReward: Float = currentReward + (learningRate * (Float(reward) + discountFactor * nextGreatestReward - currentReward))
        qTable[StateActionPair(state: previousState, action: move!)] = newReward
    }
    
    // ----------------- Saving / Loading ---------------------------- //
    
    func getQTableFilePath() -> URL? {
        let fileManager = FileManager.default
        guard let documentsURL = fileManager.urls(for: .documentDirectory, in: .userDomainMask).first else {
            return nil
        }
        return documentsURL.appendingPathComponent("qTable.json")
    }
    
    func saveQTableToFile() {
        guard let fileURL = getQTableFilePath() else {
            print("Error: Could not get file path for QTable.")
            return
        }
        
        let entries = qTable.map { QTableEntry(stateActionPair: $0.key, reward: $0.value) }
        
        do {
            let encodedData = try JSONEncoder().encode(entries)
            try encodedData.write(to: fileURL)
            print("QTable saved to file successfully!")
        } catch {
            print("Failed to save QTable to file: \(error.localizedDescription)")
        }
    }
        
    func loadQTableFromFile() {
        guard let fileURL = getQTableFilePath() else {
            print("Error: Could not get file path for QTable.")
            return
        }
        
        guard FileManager.default.fileExists(atPath: fileURL.path) else {
            print("No QTable file found, starting fresh.")
            return
        }
        
        do {
            let savedData = try Data(contentsOf: fileURL)
            let entries = try JSONDecoder().decode([QTableEntry].self, from: savedData)
            qTable = Dictionary(uniqueKeysWithValues: entries.map { ($0.stateActionPair, $0.reward) })
            print("QTable loaded from file successfully!")
        } catch {
            print("Failed to load QTable from file: \(error.localizedDescription)")
        }
    }
    
    func resetQTable(){
        qTable = [:]
    }
}
