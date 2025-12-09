//
//  HabitCreationView.swift
//  Habit Tracker New Design
//
//  Created by Akhmet Tolepov on 25.11.2025.
//

import SwiftUI
import SwiftData

struct HabitCreationView: View {
    var habit: Habit?
    // View Properties
    @State private var name: String = ""
    @State private var frequencies: [Frequency] = []
    @State private var notificationDate: Date = Date()
    @State private var enableNotifications: Bool = false
    @State private var isNotificationPermissionGranted: Bool = false
    
    // Environment Values
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 10) {
                TextField("Workout for 15 Min's", text: $name)
                    .font(.title)
                    .padding(.bottom, 10)
                
                Text("Habit Frequency")
                    .font(.caption)
                    .foregroundStyle(.gray)
                    .padding(.top, 5)
                
                HabitCalendarView(
                    isDemo: isNewHabit,
                    createdAt: habit?.createdAt ?? .now,
                    frequencies: frequencies,
                    completedDates: habit?.completedDates ?? []
                )
                .applyPaddedBackground(15)
                
                if isNewHabit {
                    FrequencyPicker()
                        .applyPaddedBackground(10)
                }
                /// 123123123
                Text("Notification's")
                    .font(.caption)
                    .foregroundStyle(.gray)
                    .padding(.top, 5)
                ///12312312
                
                NotificationProperties()
                
                HabitCreationButton()
            }
            .padding(15)
        }
        .animation(.snappy, value:  enableNotifications)
        .background(.primary.opacity(0.05))
        .toolbarVisibility(.hidden, for: .navigationBar)
        // Loading Habit Data
        .onAppear {
            guard let habit else { return }
            
            name = habit.name
            enableNotifications = habit.isNotificationEnabled
            notificationDate = habit.notificationTiming ?? .now
            frequencies = habit.frequencies
        }

        // We need to confirm that the user has granted the notification permission
        .task {
            isNotificationPermissionGranted = (try? await UNUserNotificationCenter.current()
                .requestAuthorization(options: [.alert, .sound])) ?? false
        }    }
    
    // Frequency Picker
    @ViewBuilder
    func FrequencyPicker() -> some View {
        HStack(spacing: 5) {
            ForEach(Frequency.allCases, id: \.rawValue) { frequency in
                Text(frequency.rawValue.prefix(3))
                    .font(.caption)
                    .hSpacing(.center)
                    .frame(height: 30)
                    .background {
                        if frequencies.contains(frequency) {
                            RoundedRectangle(cornerRadius: 8)
                                .fill(.fill)
                        }
                    }
                    .contentShape(.rect)
                    .onTapGesture {
                        withAnimation(.snappy) {
                            if frequencies.contains(frequency) {
                                frequencies.removeAll(where: { $0 == frequency })
                            } else {
                                frequencies.append(frequency)
                            }
                        }
                    }
            }
        }
    }
    // Notification Properties
    @ViewBuilder
    func NotificationProperties() -> some View {
        Toggle("Enable Reminder Notification", isOn: $enableNotifications)
            .font(.callout)
            .applyPaddedBackground(12)
            .disableWithOpacity(!isNotificationPermissionGranted)
        
        if enableNotifications && isNotificationPermissionGranted {
            DatePicker("Preferred Reminder Time", selection: $notificationDate, displayedComponents: .hourAndMinute)
                .applyPaddedBackground(12)
                .transition(.blurReplace)
        }
        
        if !isNotificationPermissionGranted {
            Text("Notification Permisson is denied, please enable it in settings")
                .font(.caption2)
                .foregroundStyle(.gray)
        }
    }

    // Habit Creation Button
    @ViewBuilder
    func HabitCreationButton() -> some View {
        HStack(spacing: 10) {
            Button {
                createHabit()
            } label: {
                HStack(spacing: 10) {
                    Text("\(isNewHabit ? "Create" : "Update") Habit")
                    Image(systemName: "checkmark.circle.fill")
                }
                .fontWeight(.semibold)
                .hSpacing(.center)
                .foregroundStyle(.white)
                .padding(.vertical, 12)
                .background(.green.gradient, in: .rect(cornerRadius: 10))
                .contentShape(.rect)
            }
            .disableWithOpacity(habitValidation)
            
            if !isNewHabit {
                // Delete Button for existing Habits
                Button {
                    guard let habit else { return }
                    dismiss()
                    
                    Task {
                        // Giving some time to finish zoom transition effect
                        try? await Task.sleep(for: .seconds(0.2))
                        context.delete(habit)
                        try? context.save()
                    }
                } label: {
                    Image(systemName: "trash")
                        .fontWeight(.semibold)
                        .foregroundStyle(.white)
                        .padding(14)
                        .background(.red.gradient, in: .circle)
                }
            }
        }
        
        var habitValidation: Bool {
            frequencies.isEmpty || name.isEmpty
        }
    }
    // Helpers
    private func createHabit() {
        Task { @MainActor in
            if let habit {
                habit.name = name
                cancelNotifications(habit.notificationIDs)
                if enableNotifications {
                    let ids = (try? await scheduleNotifications()) ?? []
                    habit.notificationTiming = notificationDate
                    habit.notificationIDs = ids
                } else {
                    habit.notificationIDs = []
                    habit.notificationTiming = nil
                }
            } else {
                if enableNotifications {
                    let notificationsIDs = (try? await scheduleNotifications()) ?? []
                    
                    let habit = Habit(
                        name: name,
                        frequencies: frequencies,
                        notificationIDs: notificationsIDs,
                        notificationTiming: notificationDate
                    )
                    context.insert(habit)
                } else {
                    let habit = Habit(name: name, frequencies: frequencies)
                    context.insert(habit)
                }
            }
            
            // Optional
            try? context.save()
            dismiss()
        }
    }
    
    private func cancelNotifications(_ idc: [String]) {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: idc)
    }

    // Creating notifications and returning its ID's
    private func scheduleNotifications() async throws -> [String] {
        var notificationIDs: [String] = []
        let weekdaySymbols: [String] = Calendar.current.weekdaySymbols
        
        let content = UNMutableNotificationContent()
        content.title = "Habit Reminder"
        content.body = "Complete your \(name) habit!"
        
        for frequency in frequencies {
            let hour = Calendar.current.component(.hour, from: notificationDate)
            let minute = Calendar.current.component(.minute, from: notificationDate)
            let id: String = UUID().uuidString
            
            if let dayIndex = weekdaySymbols.firstIndex(of: frequency.rawValue) {
                var scheduleDateComponent = DateComponents()
                scheduleDateComponent.weekday = dayIndex + 1
                scheduleDateComponent.hour = hour
                scheduleDateComponent.minute = minute
                
                let trigger = UNCalendarNotificationTrigger(
                    dateMatching: scheduleDateComponent,
                    repeats: true
                )
                
                let request = UNNotificationRequest(
                    identifier: id,
                    content: content,
                    trigger: trigger
                )
                
                try await UNUserNotificationCenter.current().add(request)
                notificationIDs.append(id)
            }
        }
        
        return notificationIDs
    }
    var habitValidation : Bool {
        frequencies.isEmpty || name.isEmpty
    }
    
    var isNewHabit: Bool {
        habit == nil
    }
}

#Preview {
    HabitCreationView()
}
