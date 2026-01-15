//
//  CheckersModel.swift
//  NEA checkers game
//
//  Created by Riccardo Sasso on 27/12/2024.
//

import Foundation

struct CheckersModel {
    var isWon = false
    var isFinished = false
    var isDraw = false
    var playerScore = 0
    var computerScore = 0
    var listOfGameMoves = [String]()
    var playingUser : CbUser? = nil
    var isInTraining = false
    var startDate = Date()
    
    var board : [[Piece?]] = []
    var currentPlayer : Player = .red

    // Useful enums
    enum TypeOfPiece: Equatable, Codable { case normal, king }
    enum TypeOfMove: Equatable, Codable { case standard, jump }
    enum Player: Equatable, Codable { case red, black}
    
    // Struct representing a Piece
    struct Piece: Equatable,Hashable, Codable {
        var type: TypeOfPiece
        var player: Player
        var position: (row : Int, column : Int)
        
        static func ==(lhs: Piece, rhs: Piece) -> Bool {
            return (lhs.position == rhs.position) && (lhs.player == rhs.player)
        }
        
        func hash(into hasher: inout Hasher) {
            hasher.combine(type)
            hasher.combine(player)
            hasher.combine(position.row)
            hasher.combine(position.column)
        }
        
        enum CodingKeys: String, CodingKey {
                case type, player, row, column
            }

            init(type: TypeOfPiece, player: Player, position: (row: Int, column: Int)) {
                self.type = type
                self.player = player
                self.position = position
            }

            func encode(to encoder: Encoder) throws {
                var container = encoder.container(keyedBy: CodingKeys.self)
                try container.encode(type, forKey: .type)
                try container.encode(player, forKey: .player)
                try container.encode(position.row, forKey: .row)
                try container.encode(position.column, forKey: .column)
            }

            init(from decoder: Decoder) throws {
                let container = try decoder.container(keyedBy: CodingKeys.self)
                let type = try container.decode(TypeOfPiece.self, forKey: .type)
                let player = try container.decode(Player.self, forKey: .player)
                let row = try container.decode(Int.self, forKey: .row)
                let column = try container.decode(Int.self, forKey: .column)
                self.init(type: type, player: player, position: (row, column))
            }
        }
    
    
    // Struct representing a Move
    struct Move: Equatable, Codable{
        let from: (row : Int, column : Int)
        let to: (row : Int, column : Int)
        
        static func ==(lhs: Move, rhs: Move) -> Bool {
            return lhs.from == rhs.from && lhs.to == rhs.to
        }
        
        func isJump() -> Bool {
            return abs(from.row - to.row) == 2
        }
        
        func getMidPoint() -> (row: Int, column: Int) {
            return (row: (from.row + to.row) / 2, column: (from.column + to.column) / 2)
        }
        
        enum CodingKeys: String, CodingKey {
                case fromRow, fromColumn, toRow, toColumn
            }

            init(from: (row: Int, column: Int), to: (row: Int, column: Int)) {
                self.from = from
                self.to = to
            }

            func encode(to encoder: Encoder) throws {
                var container = encoder.container(keyedBy: CodingKeys.self)
                try container.encode(from.row, forKey: .fromRow)
                try container.encode(from.column, forKey: .fromColumn)
                try container.encode(to.row, forKey: .toRow)
                try container.encode(to.column, forKey: .toColumn)
            }

            init(from decoder: Decoder) throws {
                let container = try decoder.container(keyedBy: CodingKeys.self)
                let fromRow = try container.decode(Int.self, forKey: .fromRow)
                let fromColumn = try container.decode(Int.self, forKey: .fromColumn)
                let toRow = try container.decode(Int.self, forKey: .toRow)
                let toColumn = try container.decode(Int.self, forKey: .toColumn)
                self.init(from: (fromRow, fromColumn), to: (toRow, toColumn))
            }
    }
    
    init() {
        resetBoard()
    }
    
    // Reset board state to start of game
    mutating func resetBoard(){
        board = Array(repeating: Array(repeating: nil, count: 8), count: 8)
        
        for row in 0..<3 {
            for col in 0..<8 where (row + col) % 2 == 1 {
                board[row][col] = Piece(type: .normal, player: .red, position: (row, col))
            }
        }
        
        for row in 5..<8 {
            for col in 0..<8 where (row + col) % 2 == 1 {
                board[row][col] = Piece(type: .normal, player: .black, position: (row, col))
            }
        }
        
        listOfGameMoves = []
        currentPlayer = .red
        isDraw = false
        isFinished = false
        isInTraining = false
        startDate = Date()
    }
    
    //calculates all the moves for a given player
    func calculateAllMoves(_ player: Player) -> [Move] {
        var allMoves: [Move] = []
        if isDraw { return allMoves }
        
        for row in 0..<8 {
            for col in 0..<8 {
                if let piece = board[row][col], piece.player == player {
                    let moves = calculateMoves(for: piece)
                    allMoves += moves
                }
            }
        }
        
        // If any jump moves exist, filter out regular moves
        if allMoves.contains(where: { $0.isJump() } ) {
            return allMoves.filter { move in move.isJump() }
        }
        
        return allMoves
    }
    
    // Calculate all possible moves for selected piece
    func calculateMoves(for piece: Piece) -> [Move] {
        var regularMoves: [Move] = []
        var jumpMoves: [Move] = []
        
        let directions: [(Int, Int)] = piece.type == .normal
        ? (piece.player == .red ? [(1, -1), (1, 1)] : [(-1, -1), (-1, 1)])
        : [(-1, -1), (-1, 1), (1, -1), (1, 1)]
        
        // Iterate through all the directions the piece can move in
        for direction in directions {
            // Check for legal jump move
            let jumpRow = piece.position.row + 2 * direction.0
            let jumpCol = piece.position.column + 2 * direction.1
            var newMove = Move(from: piece.position, to: (jumpRow, jumpCol))
            
            if isValidMove(newMove, moveType: .jump) { jumpMoves.append(newMove) }
            
            // Check for legal standard move
            let newRow = piece.position.row + direction.0
            let newCol = piece.position.column + direction.1
            newMove = Move(from: piece.position, to: (newRow, newCol))
            
            if isValidMove(newMove, moveType: .standard) { regularMoves.append(newMove) }
        }
        
        // If any jump moves are available, return only jump moves
        return jumpMoves.isEmpty ? regularMoves : jumpMoves
    }
    
    // Check that the given move is valid for the given move type
    private func isValidMove(_ move: Move, moveType: TypeOfMove) -> Bool {
        // Ensure the target is within bounds
        guard (0..<8).contains(move.to.row), (0..<8).contains(move.to.column) else { return false }
        
        // Ensure the target square is empty
        guard board[move.to.row][move.to.column] == nil else { return false }
        
        // If jump move, check that jumped piece is not an ally
        if moveType == .jump {
            let middlePoint = move.getMidPoint()
            let midPiece = board[middlePoint.row][middlePoint.column]
            if midPiece == nil || midPiece!.player == currentPlayer { return false }
        }
        
        return true
    }
    
    mutating func movePiece(_ move: Move) {
        var piece = board[move.from.row][move.from.column]!
        
        // Determine if the piece was a king before moving
            let wasKing = piece.type == .king
        
        // Update piece while checking for promotion
        piece.position = move.to
        if (piece.player == .red && move.to.row == 7) || (piece.player == .black && move.to.row == 0) { piece.type = .king }
        
        // Update board
        board[move.from.row][move.from.column] = nil
        board[move.to.row][move.to.column] = piece
        
        // Determine notation type
            let isKingNow = piece.type == .king
            let pieceNotation = isKingNow || wasKing ? "K" : "N"
            let jumpNotation = move.isJump() ? "J" : "j"
            let moveNotation = "\(pieceNotation)\(jumpNotation)\(move.from.column)-\(move.from.row):\(move.to.column)-\(move.to.row)"
            
            // Append move to list
            listOfGameMoves.append(moveNotation)
        
        // Remove opponent piece if it got jumped
        if move.isJump() {
            let midPoint = move.getMidPoint()
            board[midPoint.row][midPoint.column] = nil
            
            // Don't change the player if that piece can jump more
            let hasJumps = calculateMoves(for: piece).filter( {$0.isJump()} )
            if !hasJumps.isEmpty { return }
        }
        
        currentPlayer = (currentPlayer == .red) ? .black : .red
        
        if isGameDraw() {
//            print("draw")
            isDraw = true
        }
    }
    
    mutating func isGameEnded() -> Bool {
        if calculateAllMoves(currentPlayer).isEmpty{
            gameIsEnded(fromADraw: false)
            return true
        }
        return false
    }
    
    private mutating func isGameDraw() -> Bool {
        let otherPlayer = currentPlayer == .red ? Player.black : .red
        
        // both players cant move.
        if calculateAllMoves(currentPlayer).isEmpty && calculateAllMoves(otherPlayer).isEmpty{
            gameIsEnded(fromADraw: true)
            return true
        }
        
        // both have only one king
        let redPieces = board.flatMap { $0 }.filter { $0?.player == .red }
        let blackPieces = board.flatMap { $0 }.filter { $0?.player == .black }
        
        if redPieces.count == 1 && redPieces.first??.type == .king &&
            blackPieces.count == 1 && blackPieces.first??.type == .king {
            gameIsEnded(fromADraw: true)
            return true
        }
        return false
    }
    
    private mutating func gameIsEnded(fromADraw: Bool) {
        if isFinished == false {
            if fromADraw {
                
            } else {
                if currentPlayer == .red { computerScore += 1 }
                else if currentPlayer == .black { playerScore += 1 }
            }
            isFinished = true
            if !isInTraining {
                DatabaseManger.shared.saveGame(user: playingUser, startDate: startDate, isWon: currentPlayer == .black, moves:listOfGameMoves)
            }
        }
    }
    
    mutating func calculateReward(player: Player) -> Int {
        var reward = 0
        //let opponent = player == .red ? Player.black : Player.red
        
        for row in 0..<8 {
            for col in 0..<8 {
                guard let piece = board[row][col] else { continue }
                
                // Base piece value
                let baseValue = piece.type == .normal ? 3 : 8
                
                // Positional value: Reward pieces that are further along the board for red, or closer to the end for black
                let positionalValue = piece.player == .red ? row : (7 - row)
                
                // Safety: Pieces in the corner or back rows are safer
                let safetyValue = (row == 0 || row == 7 || col == 0 || col == 7) ? 2 : 0
                
                // how much control the piece has over the board.
                let moves = calculateMoves(for: piece)
                let mobilityValue = moves.count
                
                // Adjust reward based on whether the piece belongs to the AI or opponent
                let pieceReward = baseValue + positionalValue + safetyValue + mobilityValue
                reward += (piece.player == player ? pieceReward : -pieceReward)
            }
        }
        // rewards for losing and winning / draw should be very high or very low. to allow computer to always do or never do
        if isDraw {
            reward += currentPlayer == player ? 20 : -20
        }
        else if isGameEnded() {
            reward += currentPlayer == player ? 100 : -100
        }
        
        return reward
    }
    
    mutating func resetScore() {
        playerScore = 0
        computerScore = 0
    }
}
