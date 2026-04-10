//
//  WeddingProScheduleApp.swift
//  WeddingProSchedule
//
//  Created by Mac on 2026/3/11.
//

import SwiftUI

@main
struct WeddingProScheduleApp: App {
    @StateObject private var viewModel = AppViewModel()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(viewModel)
        }
    }
}
