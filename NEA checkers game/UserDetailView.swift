//
//  UserDetailView.swift
//  NEA checkers game
//
//  Created by Riccardo Sasso on 19/02/2025.
//

import SwiftUI

struct UserDetailView: View {
    @Binding var isLoggedIn: Bool //binding to update login state
    @EnvironmentObject private var viewModel : ViewModel
    
    var user: CbUser
    
    var body: some View {
        VStack(alignment: .leading) {
            Text("Welcome, \(user.name)!")
                .font(.largeTitle)
                .bold()
                .padding(.top, 20)
                .padding(.leading, 16)
            
            NavigationStack{
                List{
                    ForEach(DatabaseManger.shared.fetchGamesFromUser(userId: user.id!), id: \.self) { game in
                        HStack{
                            Image(systemName: "square.grid.3x3.fill")
                            Text("Game \(game.id!)")
                            Text("\(game.isWon ? "Won" : "Lost")")
                                .foregroundColor(game.isWon ? .green : .red)
                            VStack{
                                Text("\(formattedDateDay(game.startDate))")
                                    .font(.headline)
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.5)
                                HStack{
                                    Text("\(formattedDateHour(game.startDate)) \(formattedDateHour(game.endDate))")
                                        .foregroundColor(.gray)
                                        .lineLimit(1)
                                        .minimumScaleFactor(0.5)
                                }
                            }
                            NavigationLink(destination: GameView(game: game)){
                            }
                        }
                    }
                    
                }
            }
            
            Spacer() // Push content to the top
            
            HStack{
                Button(action: {
                    // logout
                    isLoggedIn = false
                }) {
                    Text("Logout from User")
                        .padding()
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                }
                .padding()
                
                Spacer()
                
                Button(action: {
                    // delete
                    DatabaseManger.shared.deleteUser(userToDelete: user)
                    isLoggedIn = false
                }) {
                    Text("Delete this User")
                        .padding()
                        .background(Color.red)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                }
                .padding()
            }
            
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }
    
    func formattedDateDay(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy/MM/dd"
        return formatter.string(from: date)
    }
    func formattedDateHour(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm:ss"
        return formatter.string(from: date)
    }
}

#Preview {
    @Previewable @State var isLoggedIn: Bool = true // tracks loging state
    
    UserDetailView(isLoggedIn: $isLoggedIn, user: CbUser(id: 1 ,name: "a", password: "a"))
}
