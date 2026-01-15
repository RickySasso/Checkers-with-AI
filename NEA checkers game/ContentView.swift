//
//  ContentView.swift
//  NEA checkers game
//
//  Created by Riccardo Sasso on 24/11/2024.
//

import SwiftUI

struct CheckersSquareView: View {
    let isDarkSquare: Bool
    let piece: CheckersModel.Piece?
    let isHighlighted: Bool
    let onSelect: () -> Void
    let onMove: () -> Void
    
    var body: some View {
        ZStack {
            // Board square
            Rectangle()
                .fill(isDarkSquare ? Color.gray : Color.white)
                .frame(width: 50, height: 50)
            
            // Piece
            if let piece = piece {
                Circle()
                    .fill(piece.player == .red ? Color.red : Color.black)
                    .frame(width: 40, height: 40)
                    .overlay(
                        piece.type == .king
                        ? Text("K").font(.caption).foregroundColor(.white)
                        : nil
                    )
                    .onTapGesture {
                        onSelect()
                    }
            }
            
            // Highlight possible moves
            if isHighlighted {
                Circle()
                    .fill(Color.gray.opacity(0.3))
                    .stroke(Color.blue, lineWidth: 3)
                    .frame(width: 45, height: 45)
                    .onTapGesture {
                        onMove()
                    }
            }
        }
    }
}



struct CheckersView: View {
    @Binding var isLoggedIn: Bool //binding to update login state
    
    @EnvironmentObject private var viewModel : ViewModel
    @EnvironmentObject private var blackAgent : Agent
    
    @State private var isUseViewPreseneted = false
    
    var redAgent = Agent(learningRate: 0.2,discountFactor: 0.9,exploratoryActionProbability: 0.05, playerColor: .red)
    
    
    var body: some View {
        VStack {
            if viewModel.isGameDraw()  {
                Text("Game is a draw!")
                    .font(.title)
                    .padding()
                    .bold()
            }
            else if viewModel.isGameEnded() {
                Text("Game over! The winner is: \(viewModel.currentPlayer == .red ? "Black" : "Red")")
                    .font(.title)
                    .padding()
                    .bold()
            }
            else if !viewModel.isGameEnded() && !viewModel.isGameDraw(){
                Text("Current Player: \(viewModel.currentPlayer == .red ? "Red" : "Black")")
                    .font(.title)
                    .padding()
            }
            
            chessBoardView()
            
            Spacer()
            VStack{
                Text("Score of player vs computer is:")
                    .bold()
                    .font(.title2)
                Text("\(viewModel.getScore("red")):\(viewModel.getScore("black"))")
                    .bold()
                    .font(.title2)
                Button("Reset Score"){
                    viewModel.resetScore()
                }
            }
            
            Spacer()
            
            HStack {
                Button("Reset Game") {
                    viewModel.resetGame()
                }
                Spacer()
                Menu{
                    Button(role: .destructive){
                    } label : {
                        Label("cancel", systemImage: "xmark")
                    }
                    Button{
                        trainTheAi()
                    }label : {
                        Label("Train the AI", systemImage: "brain")
                    }
                    Button{
                        blackAgent.saveQTableToFile()
                    }label : {
                        Label("Save the AI", systemImage: "lock")
                    }
                    Button{
                        blackAgent.resetQTable()
                    }label : {
                        Label("Reset the AI", systemImage: "arrow.counterclockwise")
                    }
                    
                } label: {
                    Label("AI Settings", systemImage: "gearshape.fill")
                }
                Spacer()
                Button{
                    isUseViewPreseneted = true
                }label: {
                    Label("Users", systemImage: "person.2")
                }
                .navigationDestination(isPresented: $isUseViewPreseneted){
                    ListOfUsersView(isLoggedIn: $isLoggedIn)
                }
            }
        }
        .padding()
        
    }
    
    func chessBoardView() -> some View {
        VStack(spacing: 0) {
            ForEach(0..<8, id: \.self) { row in
                HStack(spacing: 0) {
                    ForEach(0..<8, id: \.self) { column in
                        renderSquare(row, column)
                    }
                }
            }
        }
        .border(Color.gray, width: 2)
    }
    
    @ViewBuilder
    private func renderSquare(_ row: Int, _ column: Int) -> some View {
        let isDarkSquare = (row + column) % 2 == 0
        let piece = viewModel.board[row][column]
        let isHighlighted = viewModel.possibleMoves.contains {
            $0.to.row == row && $0.to.column == column
        }
        
        CheckersSquareView(
            isDarkSquare: isDarkSquare,
            piece: piece,
            isHighlighted: isHighlighted,
            onSelect: {
                viewModel.selectPiece(at: row, column: column)
            },
            onMove: {
                viewModel.movePiece(to: row, col: column)
                if !viewModel.isGameEnded() {
                    while viewModel.currentPlayer == .black {
                        viewModel.aiPlayMove(blackAgent)
                    }
                }
            }
        )
    }
    
    private func trainTheAi(){
        for count in 1...1000 {
            viewModel.resetGame()
            viewModel.trainAI(redAgent, blackAgent)
            if count % 10 == 0 {
                print("\(count) games played")
            }
        }
    }
}


#Preview {
    @Previewable @State var isLoggedIn: Bool = true // tracks loging state
    CheckersView(isLoggedIn: $isLoggedIn)
        .environmentObject(ViewModel())
        .environmentObject(Agent(learningRate: 0.01, discountFactor: 0.99, exploratoryActionProbability: 0.1, playerColor: .black))
}
