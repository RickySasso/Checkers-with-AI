//
//  LoginView.swift
//  NEA checkers game
//
//  Created by Riccardo Sasso on 23/02/2025.
//

import SwiftUI

struct LoginView: View {
    @Binding var isLoggedIn: Bool //binding to update login state
    
    @State private var username: String = ""
    @State private var password: String = ""
    @State private var newUser: String = ""
    @State private var newPw: String = ""
    @State private var showSignUpPage = false
    @State private var showMainView = false
    
    @EnvironmentObject var viewModel: ViewModel

    var body: some View {
        NavigationStack{
            VStack{
                TextField("Username", text: $username)
                    .padding()
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .autocapitalization(.none)
                
                SecureField("Password", text: $password)
                    .padding()
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                
                Button(action: {
                    let theUser = DatabaseManger.shared.findUserWithPw(user: username, pw: password)
                    if theUser != nil {
                        viewModel.resetGame()
                        viewModel.model.playingUser = theUser
                        isLoggedIn = true
                    }

                    print("Login with username: \(username) and password: \(password)")
                }) {
                    Text("Login")
                        .font(.title)
                        .padding()
                        .background(Color.blue)
                        .foregroundColor(.white)
                }
                
                Button(action: {
                    showSignUpPage = true
                    newUser = ""
                    newPw = ""
                }) {
                    Text("Don't have an account? Sign Up")
                        .font(.subheadline)
                        .foregroundColor(.blue)
                }
                .padding(.top, 20)
                .alert("Add a new user", isPresented: $showSignUpPage) {
                    VStack{
                        TextField("Enter name", text: $newUser)
                            .textInputAutocapitalization(.never)
                        SecureField("Enter Password", text: $newPw)
                    }
                    Button("OK", action: {
                        let theUser = DatabaseManger.shared.addUserWithPw(user: newUser, pw: newPw)
                        if theUser != nil {
                            viewModel.resetGame()
                            viewModel.model.playingUser = theUser
                            isLoggedIn = true
                        }
                    })
                }
                Spacer()
            }
            .navigationTitle("Login")
        }
    }
}

#Preview {
    @Previewable @State var isLoggedIn: Bool = false // tracks loging state
    LoginView(isLoggedIn: $isLoggedIn)
}
