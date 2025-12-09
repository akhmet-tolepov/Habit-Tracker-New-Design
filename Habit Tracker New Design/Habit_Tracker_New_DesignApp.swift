//
//  Habit_Tracker_New_DesignApp.swift
//  Habit Tracker New Design
//
//  Created by Akhmet Tolepov on 25.11.2025.
//

import SwiftUI
import SwiftData

@main
struct Habit_Tracker_New_DesignApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                .modelContainer(for: Habit.self)
        }
    }
}
