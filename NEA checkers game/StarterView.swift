//
//  StarterView.swift
//  NEA checkers game
//
//  Created by Riccardo Sasso on 23/02/2025.
//

import SwiftUI

struct StarterView: View {
    @State var isLoggedIn: Bool = false // tracks loging state
    
    var body: some View {
        if isLoggedIn {
            //shows content view and navigation stack if logged in
            NavigationStack {
                CheckersView(isLoggedIn: $isLoggedIn)
            }
        } else {
            //shows login view if not logged in
            LoginView(isLoggedIn: $isLoggedIn)
        }
    }
}

#Preview {
    StarterView()
}
