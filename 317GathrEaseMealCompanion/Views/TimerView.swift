import SwiftUI

struct TimerView: View {
    @EnvironmentObject private var store: AppDataStore
    @ObservedObject var viewModel: KitchenViewModel

    var body: some View {
        VStack(spacing: 0) {
            Image("bannerTimer")
                .resizable()
                .scaledToFill()
                .frame(height: 100)
                .clipped()
                .overlay {
                    LinearGradient(
                        colors: [Color.clear, Color("AppBackground").opacity(0.7)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                }
                .padding(.bottom, 6)

            presetsBar

            if store.timers.isEmpty {
                Spacer()
                EmptyStateView(
                    symbol: "timer",
                    message: "No timers yet. Use a preset or create your own culinary countdown."
                )
                Spacer()
            } else {
                TimelineView(.periodic(from: .now, by: 1)) { context in
                    List {
                        ForEach(store.timers) { timer in
                            timerRow(timer)
                                .listRowBackground(Color("AppSurface").opacity(0.92))
                                .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                    Button(role: .destructive) {
                                        store.deleteTimer(timer.id)
                                    } label: {
                                        Label("Delete", systemImage: "trash")
                                    }
                                    Button {
                                        viewModel.prepareEditTimer(timer)
                                    } label: {
                                        Label("Edit", systemImage: "pencil")
                                    }
                                    .tint(Color("AppAccent"))
                                }
                        }
                    }
                    .scrollContentBackground(.hidden)
                    .listStyle(.insetGrouped)
                    .scrollDismissesKeyboard(.interactively)
                    .onChange(of: context.date) { newDate in
                        store.tickTimers(now: newDate)
                    }
                }
            }

            Button {
                viewModel.prepareNewTimer()
            } label: {
                Label("New Timer", systemImage: "timer")
                    .font(.system(size: 15, weight: .semibold, design: .rounded))
                    .foregroundStyle(Color("AppTextPrimary"))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 13)
                    .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(Color("AppPrimary")))
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
        }
        .dismissKeyboardOnTap()
        .sheet(isPresented: $viewModel.showTimerSheet) {
            timerSheet
                .preferredColorScheme(.dark)
        }
    }

    private var presetsBar: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Presets")
                .font(.system(size: 13, weight: .semibold, design: .rounded))
                .foregroundStyle(Color("AppTextSecondary"))
                .padding(.horizontal, 16)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(TimerPreset.all) { preset in
                        Button {
                            store.addTimerPreset(preset)
                        } label: {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(preset.name)
                                    .font(.system(size: 13, weight: .semibold, design: .rounded))
                                    .foregroundStyle(Color("AppTextPrimary"))
                                Text(String(format: "%d:%02d", preset.minutes, preset.seconds))
                                    .font(.system(size: 11, design: .rounded))
                                    .foregroundStyle(Color("AppAccent"))
                            }
                            .padding(.horizontal, 12)
                            .padding(.vertical, 10)
                            .background(
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .fill(Color("AppSurface"))
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 16)
            }
        }
        .padding(.bottom, 6)
    }

    private func timerRow(_ timer: CulinaryTimer) -> some View {
        HStack(spacing: 14) {
            VStack(alignment: .leading, spacing: 4) {
                Text(timer.name)
                    .font(.custom("Georgia", size: 18))
                    .foregroundStyle(Color("AppTextPrimary"))
                Text(format(seconds: timer.remainingSeconds))
                    .font(.system(size: 28, weight: .medium, design: .rounded))
                    .foregroundStyle(timer.remainingSeconds == 0 ? Color("AppAccent") : Color("AppPrimary"))
                    .monospacedDigit()
            }
            Spacer()
            Button {
                store.toggleTimer(timer.id)
            } label: {
                Image(systemName: timer.isRunning ? "pause.fill" : "play.fill")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(Color("AppTextPrimary"))
                    .frame(width: 46, height: 46)
                    .background(Circle().fill(Color("AppPrimary")))
            }
            .buttonStyle(.plain)
        }
        .padding(.vertical, 6)
        .overlay(alignment: .bottom) {
            Rectangle()
                .fill(Color("AppPrimary").opacity(0.7))
                .frame(height: 2)
        }
    }

    private var timerSheet: some View {
        NavigationStack {
            Form {
                Section("Details") {
                    TextField("Timer name", text: $viewModel.timerName)
                        .foregroundStyle(Color("AppTextPrimary"))
                        .tint(Color("AppPrimary"))
                    Stepper("Minutes: \(viewModel.timerMinutes)", value: $viewModel.timerMinutes, in: 0...180)
                        .foregroundStyle(Color("AppTextPrimary"))
                    Stepper("Seconds: \(viewModel.timerSeconds)", value: $viewModel.timerSeconds, in: 0...59)
                        .foregroundStyle(Color("AppTextPrimary"))
                }
            }
            .scrollContentBackground(.hidden)
            .background(Color("AppBackground"))
            .scrollDismissesKeyboard(.interactively)
            .navigationTitle(viewModel.editingTimerID == nil ? "Add Timer" : "Edit Timer")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        KeyboardDismiss.hide()
                        viewModel.showTimerSheet = false
                    }
                    .foregroundStyle(Color("AppAccent"))
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        KeyboardDismiss.hide()
                        if let id = viewModel.editingTimerID {
                            store.updateTimer(
                                id: id,
                                name: viewModel.timerName,
                                minutes: viewModel.timerMinutes,
                                seconds: viewModel.timerSeconds
                            )
                        } else {
                            store.addTimer(
                                name: viewModel.timerName,
                                minutes: viewModel.timerMinutes,
                                seconds: viewModel.timerSeconds
                            )
                        }
                        viewModel.showTimerSheet = false
                    }
                    .foregroundStyle(Color("AppPrimary"))
                    .disabled(viewModel.timerMinutes == 0 && viewModel.timerSeconds == 0)
                }
            }
            .toolbarBackground(Color("AppSurface"), for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .presentationDetents([.medium])
        }
    }

    private func format(seconds: Int) -> String {
        let m = seconds / 60
        let s = seconds % 60
        return String(format: "%02d:%02d", m, s)
    }
}
