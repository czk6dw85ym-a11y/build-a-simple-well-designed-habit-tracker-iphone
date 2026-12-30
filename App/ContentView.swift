import SwiftUI
import UIKit

struct ContentView: View {
    @Environment(\.scenePhase) private var scenePhase
    @State private var store = HabitStore()
    @State private var showingAdd = false
    @State private var habitToDelete: Habit?

    private var showingDelete: Binding<Bool> {
        Binding<Bool>(
            get: { habitToDelete != nil },
            set: { (shown: Bool) in
                if !shown { habitToDelete = nil }
            }
        )
    }

    var body: some View {
        VStack(spacing: 0) {
            header
            if store.habits.isEmpty {
                emptyState
            } else {
                habitList
            }
        }
        .background(Theme.background.ignoresSafeArea())
        .sheet(isPresented: $showingAdd) {
            AddHabitView(store: store)
        }
        .alert("Delete habit?", isPresented: showingDelete, presenting: habitToDelete) { (habit: Habit) in
            Button("Delete", role: .destructive) {
                withAnimation(.spring(duration: 0.4)) { store.delete(habit) }
            }
            Button("Cancel", role: .cancel) {}
        } message: { (habit: Habit) in
            Text("\"\(habit.name)\" and its streak will be removed.")
        }
        .onChange(of: scenePhase) { (_: ScenePhase, phase: ScenePhase) in
            if phase == .active { store.refreshToday() }
        }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.significantTimeChangeNotification)) { _ in
            store.refreshToday()
        }
    }

    private var header: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 2) {
                Text(store.today, format: .dateTime.weekday(.wide).month(.wide).day())
                    .font(.system(.subheadline, design: .rounded).weight(.medium))
                    .foregroundStyle(Theme.inkSoft)
                Text("Today")
                    .font(.system(.largeTitle, design: .rounded).weight(.bold))
                    .foregroundStyle(Theme.ink)
            }
            Spacer()
            if !store.habits.isEmpty {
                addButton
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 12)
        .padding(.bottom, 8)
    }

    private var addButton: some View {
        Button {
            showingAdd = true
        } label: {
            Image(systemName: "plus")
                .font(.system(size: 20, weight: .bold))
                .foregroundStyle(Color.white)
                .frame(width: 48, height: 48)
                .background(Theme.accentGradient, in: Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Add habit")
    }

    private var habitList: some View {
        ScrollView {
            LazyVStack(spacing: 14) {
                ProgressCard(done: store.completedToday, total: store.habits.count)
                ForEach(store.habits) { (habit: Habit) in
                    HabitCard(habit: habit, store: store)
                        .contentShape(
                            .contextMenuPreview,
                            RoundedRectangle(cornerRadius: 24, style: .continuous)
                        )
                        .contextMenu {
                            Button(role: .destructive) {
                                habitToDelete = habit
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }
                        }
                        .transition(.scale(scale: 0.9).combined(with: .opacity))
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 32)
        }
    }

    private var emptyState: some View {
        VStack(spacing: 16) {
            Spacer()
            Image(systemName: "flame.fill")
                .font(.system(size: 64))
                .foregroundStyle(Theme.accentGradient)
                .accessibilityHidden(true)
            Text("Start your first streak")
                .font(.system(.title2, design: .rounded).weight(.bold))
                .foregroundStyle(Theme.ink)
            Text("Add a habit, then check it off each day to keep the flame going.")
                .font(.system(.body, design: .rounded))
                .foregroundStyle(Theme.inkSoft)
                .multilineTextAlignment(.center)
            Button("Add a Habit") { showingAdd = true }
                .buttonStyle(PrimaryButtonStyle())
                .padding(.top, 8)
            Spacer()
            Spacer()
        }
        .padding(.horizontal, 40)
        .frame(maxWidth: .infinity)
    }
}

struct ProgressCard: View {
    let done: Int
    let total: Int

    private var fraction: Double {
        total == 0 ? 0 : Double(done) / Double(total)
    }

    private var message: String {
        if done == total { return "All done for today" }
        if done == 0 { return "Ready when you are" }
        return "\(total - done) left to go"
    }

    var body: some View {
        HStack(spacing: 18) {
            ring
            VStack(alignment: .leading, spacing: 4) {
                Text("\(done) of \(total) complete")
                    .font(.system(.title3, design: .rounded).weight(.bold))
                    .contentTransition(.numericText())
                Text(message)
                    .font(.system(.subheadline, design: .rounded).weight(.medium))
            }
            Spacer(minLength: 0)
        }
        .foregroundStyle(Color.white)
        .padding(20)
        .background(Theme.accentGradient, in: RoundedRectangle(cornerRadius: 28, style: .continuous))
        .accessibilityElement(children: .combine)
    }

    private var ring: some View {
        ZStack {
            Circle()
                .stroke(Color.white.opacity(0.3), lineWidth: 8)
            Circle()
                .trim(from: 0, to: fraction)
                .stroke(Color.white, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                .rotationEffect(.degrees(-90))
            Image(systemName: done == total ? "checkmark" : "flame.fill")
                .font(.system(size: 22, weight: .bold))
                .contentTransition(.symbolEffect(.replace))
        }
        .frame(width: 64, height: 64)
        .accessibilityHidden(true)
    }
}
