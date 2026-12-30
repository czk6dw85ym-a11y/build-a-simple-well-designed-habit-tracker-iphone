import SwiftUI

struct HabitCard: View {
    let habit: Habit
    let store: HabitStore

    private var color: Color { Theme.habitColor(habit.colorIndex) }
    private var isDone: Bool { store.isDone(habit, on: store.today) }
    private var streak: Int { store.streak(for: habit) }

    var body: some View {
        VStack(spacing: 16) {
            HStack(spacing: 14) {
                icon
                VStack(alignment: .leading, spacing: 4) {
                    Text(habit.name)
                        .font(.system(.headline, design: .rounded))
                        .foregroundStyle(Theme.ink)
                        .lineLimit(2)
                    streakLabel
                }
                Spacer(minLength: 8)
                checkButton
            }
            weekStrip
        }
        .cardStyle()
        .sensoryFeedback(trigger: isDone) { (_: Bool, done: Bool) -> SensoryFeedback? in
            done ? .success : .selection
        }
    }

    private var icon: some View {
        Image(systemName: habit.symbol)
            .font(.system(size: 20, weight: .semibold))
            .foregroundStyle(color)
            .frame(width: 48, height: 48)
            .background(color.opacity(0.16), in: RoundedRectangle(cornerRadius: 15, style: .continuous))
            .accessibilityHidden(true)
    }

    private var streakLabel: some View {
        HStack(spacing: 5) {
            Image(systemName: "flame.fill")
                .foregroundStyle(streak > 0 ? Theme.amber : Theme.inkSoft.opacity(0.5))
                .accessibilityHidden(true)
            Text(streak > 0 ? "\(streak) day streak" : "No streak yet")
                .foregroundStyle(Theme.inkSoft)
                .contentTransition(.numericText())
        }
        .font(.system(.subheadline, design: .rounded).weight(.medium))
    }

    private var checkButton: some View {
        Button {
            withAnimation(.spring(duration: 0.4, bounce: 0.4)) {
                store.toggleToday(habit)
            }
        } label: {
            ZStack {
                Circle()
                    .fill(isDone ? color : Color.clear)
                Circle()
                    .strokeBorder(isDone ? color : Theme.inkSoft.opacity(0.45), lineWidth: 2.5)
                Image(systemName: "checkmark")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(Color.white)
                    .scaleEffect(isDone ? 1 : 0.3)
                    .opacity(isDone ? 1 : 0)
            }
            .frame(width: 46, height: 46)
            .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(habit.name), today")
        .accessibilityValue(isDone ? "Done" : "Not done")
    }

    private var weekStrip: some View {
        HStack(spacing: 6) {
            ForEach(store.recentDays, id: \.self) { (date: Date) in
                dayMark(date)
            }
        }
        .accessibilityHidden(true)
    }

    private func dayMark(_ date: Date) -> some View {
        let done: Bool = store.isDone(habit, on: date)
        let isToday: Bool = date == store.today
        return VStack(spacing: 6) {
            Capsule()
                .fill(done ? color : Theme.track)
                .frame(height: 8)
            Text(date, format: .dateTime.weekday(.narrow))
                .font(.system(.caption2, design: .rounded).weight(isToday ? .bold : .medium))
                .foregroundStyle(isToday ? Theme.ink : Theme.inkSoft)
        }
        .frame(maxWidth: .infinity)
    }
}
