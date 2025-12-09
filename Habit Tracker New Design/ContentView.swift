//
//  ContentView.swift
//  Habit Tracker New Design
//
//  Created by Akhmet Tolepov on 25.11.2025.
//

import SwiftUI

struct ContentView: View {
    // View Properties
    @AppStorage("isIntroCompleted") private var isIntroCompleted: Bool = false
    
    var body: some View {
        ZStack {
            if isIntroCompleted {
                NavigationStack {
                    Home()
                }
                .transition(.move(edge: .trailing))
            } else {
                IntroPageView()
                    .transition(.move(edge: .leading))
            }
        }
        .animation(.snappy(duration: 0.25, extraBounce: 0), value: isIntroCompleted)
    }
}

#Preview {
    ContentView()
}
