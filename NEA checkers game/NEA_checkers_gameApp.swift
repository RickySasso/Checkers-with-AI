//
//  NEA_checkers_gameApp.swift
//  NEA checkers game
//
//  Created by Riccardo Sasso on 24/11/2024.
//

import SwiftUI

@main
struct NEA_checkers_gameApp: App {
    @StateObject var agent = Agent(
        learningRate: 0.1,
        discountFactor: 0.9,
        exploratoryActionProbability: 0.2,
        playerColor: .black
    )
    
    @Environment(\.scenePhase) private var scenePhase
    
    @StateObject private var viewModel = ViewModel()

    init() {
        _ = DatabaseManger.shared
    }
    var body: some Scene {
        WindowGroup {
            StarterView()
                .environmentObject(agent)
                .environmentObject(viewModel)
                .onAppear {
                    agent.loadQTableFromFile() //Load QTable when the app starts
                }
        }
    }
}
