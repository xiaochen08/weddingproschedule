//
//  ContentView.swift
//  WeddingProSchedule
//
//  Created by Mac on 2026/3/11.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        AppRootView()
    }
}

#Preview {
    ContentView()
        .environmentObject(AppViewModel())
}

