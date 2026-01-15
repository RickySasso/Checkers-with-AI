//
//  GameView.swift
//  NEA checkers game
//
//  Created by Riccardo Sasso on 27/02/2025.
//

import SwiftUI

struct GameView: View {
    var game: CbGame
    
    var body: some View {
        VStack(alignment: .leading) {
            Text("Game \(game.id!)!")
                .font(.largeTitle)
                .bold()
                .padding(.top, 20)
                .padding(.leading, 16)
            
            NavigationStack{
                List{
                    ForEach(DatabaseManger.shared.fetcMovesFromGame(gameId: game.id!), id: \.self){ move in
                        Text("\(move.move)")
                    }
                }
            }
            
            Spacer()
            
            Text("N stands for normal piece, K for King. j for normal move, J for a jump move. Then coordinates from and to.")
                .padding()
                .foregroundColor(.red)
                .multilineTextAlignment(.center)
        }
    }
}

//#Preview {
//    GameView()
//}
