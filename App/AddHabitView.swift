import SwiftUI

struct AddHabitView: View {
    let store: HabitStore

    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var symbol = Theme.habitSymbols[0]
    @State private var colorIndex = 0
    @FocusState private var nameFocused: Bool

    private let columns: [GridItem] = Array(repeating: GridItem(.flexible(), spacing: 10), count: 6)

    private var trimmedName: String {
        name.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    nameField
                    section("Icon") { symbolGrid }
                    section("Color") { colorRow }
                }
                .padding(20)
            }
            .scrollDismissesKeyboard(.interactively)
            .background(Theme.background.ignoresSafeArea())
            .safeAreaInset(edge: .bottom) { saveButton }
            .navigationTitle("New Habit")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
        .tint(Theme.ember)
        .sensoryFeedback(.selection, trigger: symbol)
        .sensoryFeedback(.selection, trigger: colorIndex)
        .onAppear { nameFocused = true }
    }

    private var nameField: some View {
        TextField("Read for 20 minutes", text: $name)
            .font(.system(.title3, design: .rounded).weight(.semibold))
            .foregroundStyle(Theme.ink)
            .focused($nameFocused)
            .submitLabel(.done)
            .accessibilityLabel("Habit name")
            .cardStyle()
    }

    private func section<Content: View>(
        _ title: String,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.system(.headline, design: .rounded))
                .foregroundStyle(Theme.ink)
            content()
                .cardStyle()
        }
    }

    private var symbolGrid: some View {
        LazyVGrid(columns: columns, spacing: 10) {
            ForEach(Theme.habitSymbols, id: \.self) { (item: String) in
                symbolButton(item)
            }
        }
    }

    private func symbolButton(_ item: String) -> some View {
        let selected: Bool = item == symbol
        let color: Color = Theme.habitColor(colorIndex)
        return Button {
            withAnimation(.spring(duration: 0.3)) { symbol = item }
        } label: {
            Image(systemName: item)
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(selected ? Color.white : Theme.inkSoft)
                .frame(maxWidth: .infinity, minHeight: 46)
                .background(
                    selected ? color : Theme.track,
                    in: RoundedRectangle(cornerRadius: 14, style: .continuous)
                )
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }

    private var colorRow: some View {
        HStack(spacing: 0) {
            ForEach(Theme.habitColors.indices, id: \.self) { (index: Int) in
                colorButton(index)
            }
        }
    }

    private func colorButton(_ index: Int) -> some View {
        let selected: Bool = index == colorIndex
        return Button {
            withAnimation(.spring(duration: 0.3)) { colorIndex = index }
        } label: {
            ZStack {
                Circle()
                    .fill(Theme.habitColor(index))
                    .frame(width: 32, height: 32)
                Circle()
                    .strokeBorder(Theme.habitColor(index), lineWidth: 2.5)
                    .frame(width: 44, height: 44)
                    .opacity(selected ? 1 : 0)
            }
            .frame(maxWidth: .infinity, minHeight: 46)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Theme.habitColorNames[index])
        .accessibilityAddTraits(selected ? .isSelected : [])
    }

    private var saveButton: some View {
        Button {
            withAnimation(.spring(duration: 0.4)) {
                store.add(name: trimmedName, symbol: symbol, colorIndex: colorIndex)
            }
            dismiss()
        } label: {
            Text("Add Habit")
                .frame(maxWidth: .infinity)
        }
        .buttonStyle(PrimaryButtonStyle())
        .disabled(trimmedName.isEmpty)
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
    }
}
