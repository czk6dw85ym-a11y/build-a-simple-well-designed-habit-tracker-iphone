import Foundation
import Observation

struct Habit: Identifiable, Codable, Equatable {
    var id = UUID()
    var name: String
    var symbol: String
    var colorIndex: Int
    var completedDays: Set<String> = []
}

@Observable
final class HabitStore {
    private(set) var habits: [Habit] = []
    private(set) var today = Date()

    private static let storageKey = "habits"

    init() {
        if let data = UserDefaults.standard.data(forKey: Self.storageKey),
           let saved = try? JSONDecoder().decode([Habit].self, from: data) {
            habits = saved
        }
    }

    var completedToday: Int {
        habits.filter { isDone($0, on: today) }.count
    }

    /// The last seven days, oldest first, ending today.
    var recentDays: [Date] {
        (0..<7).reversed().map { day(before: today, by: $0) }
    }

    func refreshToday() {
        today = Date()
    }

    func add(name: String, symbol: String, colorIndex: Int) {
        habits.append(Habit(name: name, symbol: symbol, colorIndex: colorIndex))
        save()
    }

    func delete(_ habit: Habit) {
        habits.removeAll { $0.id == habit.id }
        save()
    }

    func toggleToday(_ habit: Habit) {
        guard let index = habits.firstIndex(where: { $0.id == habit.id }) else { return }
        let key = dayKey(today)
        if habits[index].completedDays.contains(key) {
            habits[index].completedDays.remove(key)
        } else {
            habits[index].completedDays.insert(key)
        }
        save()
    }

    func isDone(_ habit: Habit, on date: Date) -> Bool {
        habit.completedDays.contains(dayKey(date))
    }

    /// Consecutive completed days. An unchecked today does not break the streak until the day ends.
    func streak(for habit: Habit) -> Int {
        var date = isDone(habit, on: today) ? today : day(before: today, by: 1)
        var count = 0
        while isDone(habit, on: date) {
            count += 1
            date = day(before: date, by: 1)
        }
        return count
    }

    private func day(before date: Date, by days: Int) -> Date {
        let calendar = Calendar(identifier: .gregorian)
        return calendar.date(byAdding: .day, value: -days, to: date) ?? date
    }

    private func dayKey(_ date: Date) -> String {
        let calendar = Calendar(identifier: .gregorian)
        let parts = calendar.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", parts.year ?? 0, parts.month ?? 0, parts.day ?? 0)
    }

    private func save() {
        if let data = try? JSONEncoder().encode(habits) {
            UserDefaults.standard.set(data, forKey: Self.storageKey)
        }
    }
}
