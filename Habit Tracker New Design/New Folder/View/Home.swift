import SwiftUI
import _SwiftData_SwiftUI
import SwiftData
struct Home: View {
    @AppStorage("username") private var username: String = ""
    @Query(sort: [.init(\Habit.createdAt, order: .reverse)], animation: .snappy)
    private var habits: [Habit]
    @Namespace var animationID
    @State private var selectedHabit: Habit?
    
    var body: some View {
        ScrollView(.vertical) {
            
            LazyVStack(spacing: 15) {
                HeaderView()
                    .padding(.bottom, 16)
                
                ForEach(habits) { habit in
                    HabitCardView(animationID: animationID, habit: habit)
                        .scaleEffect(selectedHabit == habit ? 1.05 : 1.0)
                        .opacity(selectedHabit == habit ? 0.9 : 1.0)
                        .animation(.spring(response: 0.5, dampingFraction: 0.8), value: selectedHabit)
                        .onTapGesture {
                            withAnimation {
                                selectedHabit = habit
                            }
                        }
                }

            }
            .padding(15)
            .overlay {
                if habits.isEmpty {
                    ContentUnavailableView("Start tracking your habits", systemImage: "checkmark.seal.fill")
                        .fixedSize(horizontal: false, vertical: true)
                        .visualEffect { content, proxy in
                            content.offset(y: (proxy.bounds(of: .scrollView)?.height ?? 0 - 50) / 2)
                        }
                }
            }
        }
        .toolbarVisibility(.hidden, for: .navigationBar)
        .safeAreaInset(edge: .bottom) {
            CreateButton()
        }

        .background {
            Rectangle()
                .fill(.primary.opacity(0.05))
                .ignoresSafeArea()
                .scaleEffect(1.5)
        }
        .navigationDestination(item: $selectedHabit) { habit in
            HabitCreationView(habit: habit)
                .navigationTransition(.zoom(sourceID: habit.uniqueID, in: animationID) )
        }
    }
    
    // Header View
    @ViewBuilder
    func HeaderView() -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Welcome Back!")
                .font(.largeTitle.bold())
            
            HStack(spacing: 0) {
                Text(username)
                    .fontWeight(.semibold)
                    .lineLimit(1)
                
                Text(", " + Date.startDateOfThisMonth.format("MMMM YY"))
                    .textScale(.secondary)
                    .foregroundStyle(.gray)
            }
            .font(.title3)
        }
        .hSpacing(.leading)
    }    // Create Button
    @ViewBuilder
    func CreateButton() -> some View {
        NavigationLink {
            HabitCreationView()
        } label: {
            HStack(spacing: 10) {
                Text("Create Habit")
                
                Image(systemName: "plus.circle.fill")
            }
            .foregroundStyle(.white)
            .fontWeight(.semibold)
            .padding(.horizontal, 20)
            .padding(.vertical, 10)
            .background(.green.gradient, in: .capsule)
            .matchedTransitionSource(id: "CREATEBUTTON", in: animationID)
        }
        .hSpacing(.center)
        .padding(.vertical, 10)
        // Progressive Background Masking
        .background {
            Rectangle()
                .fill(.background)
                .mask {
                    Rectangle()
                        .fill(
                            .linearGradient(colors: [
                                .white.opacity(0),
                                .white.opacity(0.5),
                                .white,
                                .white
                            ], startPoint: .top, endPoint: .bottom)
                        )
                }
                .ignoresSafeArea()
        }
    }
}

#Preview {
    ContentView()
}
