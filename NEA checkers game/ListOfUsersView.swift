//
//  UserView.swift
//  NEA checkers game
//
//  Created by Riccardo Sasso on 18/02/2025.
//

import SwiftUI



struct ListOfUsersView: View {
    @Binding var isLoggedIn: Bool //binding to update login state
    
    @EnvironmentObject private var viewModel : ViewModel
        
    var body: some View {
        NavigationStack {
            List {
                ForEach(DatabaseManger.shared.fetchUsers(), id: \.self) { user in
                    HStack {
                        Image(systemName: (viewModel.model.playingUser?.id == user.id) ? "circle.fill" : "circle")
                            .foregroundColor(.blue)
                        Text(user.name) // Name of the user as a label
                            .padding(.leading, 8)
                        
                        Spacer()
                        if user.id == viewModel.model.playingUser?.id {
                            // Separate NavigationLink
                            NavigationLink(destination: UserDetailView(isLoggedIn: $isLoggedIn, user: user)) {
                            }
                        }
                    }
                    .contentShape(Rectangle()) // Ensures only NavigationLink triggers navigation
                }
            }
            .navigationTitle("Users")
        }
    }
}


#Preview {
    @Previewable @State var isLoggedIn: Bool = true // tracks loging state
    ListOfUsersView(isLoggedIn: $isLoggedIn)
        .environmentObject(ViewModel())
}
