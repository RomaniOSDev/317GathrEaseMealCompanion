import SwiftUI

struct CookingModeView: View {
    @EnvironmentObject private var store: AppDataStore
    let recipe: Recipe
    @Environment(\.dismiss) private var dismiss

    @State private var stepIndex = 0
    @State private var stepRemaining = 0
    @State private var stepRunning = false
    @State private var lastTick: Date?

    private var stepSeconds: Int {
        max(60, (recipe.cookMinutes * 60) / max(recipe.steps.count, 1))
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                progressBar
                    .padding(.horizontal, 16)
                    .padding(.top, 8)

                Spacer(minLength: 12)

                VStack(spacing: 18) {
                    Text("Step \(stepIndex + 1) of \(recipe.steps.count)")
                        .font(.system(size: 14, weight: .semibold, design: .rounded))
                        .foregroundStyle(Color("AppAccent"))

                    Text(recipe.steps[stepIndex])
                        .font(.custom("Georgia", size: 28))
                        .foregroundStyle(Color("AppTextPrimary"))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 20)

                    stepTimerCard
                }

                Spacer()

                HStack(spacing: 12) {
                    Button {
                        goBack()
                    } label: {
                        Label("Back", systemImage: "chevron.left")
                            .font(.system(size: 15, weight: .semibold, design: .rounded))
                            .foregroundStyle(Color("AppTextPrimary"))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(Color("AppSurface")))
                    }
                    .disabled(stepIndex == 0)
                    .opacity(stepIndex == 0 ? 0.45 : 1)

                    Button {
                        goNext()
                    } label: {
                        Label(stepIndex == recipe.steps.count - 1 ? "Finish" : "Next", systemImage: "chevron.right")
                            .font(.system(size: 15, weight: .semibold, design: .rounded))
                            .foregroundStyle(Color("AppTextPrimary"))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(Color("AppPrimary")))
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 24)
            }
            .kitchenScreenBackground()
            .navigationTitle(recipe.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Close") { dismiss() }
                        .foregroundStyle(Color("AppAccent"))
                }
            }
            .toolbarBackground(Color("AppSurface"), for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .onAppear { resetStepTimer() }
            .onChange(of: stepIndex) { _ in resetStepTimer() }
        }
        .preferredColorScheme(.dark)
    }

    private var progressBar: some View {
        GeometryReader { geo in
            let progress = CGFloat(stepIndex + 1) / CGFloat(max(recipe.steps.count, 1))
            ZStack(alignment: .leading) {
                Capsule().fill(Color("AppSurface"))
                Capsule()
                    .fill(Color("AppPrimary"))
                    .frame(width: geo.size.width * progress)
            }
        }
        .frame(height: 8)
    }

    private var stepTimerCard: some View {
        TimelineView(.periodic(from: .now, by: 1)) { context in
            VStack(spacing: 12) {
                Text(format(stepRemaining))
                    .font(.system(size: 44, weight: .medium, design: .rounded))
                    .foregroundStyle(stepRemaining == 0 ? Color("AppAccent") : Color("AppPrimary"))
                    .monospacedDigit()
                    .onChange(of: context.date) { date in
                        tick(now: date)
                    }

                Text("Suggested step timer")
                    .font(.system(size: 12, design: .rounded))
                    .foregroundStyle(Color("AppTextSecondary"))

                HStack(spacing: 10) {
                    Button {
                        stepRunning.toggle()
                        lastTick = stepRunning ? Date() : nil
                        Feedback.lightHaptic()
                    } label: {
                        Label(stepRunning ? "Pause" : "Start", systemImage: stepRunning ? "pause.fill" : "play.fill")
                            .font(.system(size: 14, weight: .semibold, design: .rounded))
                            .foregroundStyle(Color("AppTextPrimary"))
                            .padding(.horizontal, 16)
                            .padding(.vertical, 10)
                            .background(Capsule().fill(Color("AppPrimary")))
                    }

                    Button {
                        resetStepTimer()
                    } label: {
                        Label("Reset", systemImage: "arrow.counterclockwise")
                            .font(.system(size: 14, weight: .semibold, design: .rounded))
                            .foregroundStyle(Color("AppTextPrimary"))
                            .padding(.horizontal, 16)
                            .padding(.vertical, 10)
                            .background(Capsule().fill(Color("AppSurface")))
                    }
                }
            }
            .padding(18)
            .frame(maxWidth: .infinity)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(Color("AppSurface"))
            )
            .padding(.horizontal, 16)
        }
    }

    private func goBack() {
        guard stepIndex > 0 else { return }
        stepIndex -= 1
        Feedback.lightHaptic()
    }

    private func goNext() {
        if stepIndex >= recipe.steps.count - 1 {
            store.logCooking(recipeID: recipe.id)
            Feedback.mediumHaptic()
            dismiss()
            return
        }
        stepIndex += 1
        Feedback.lightHaptic()
    }

    private func resetStepTimer() {
        stepRemaining = stepSeconds
        stepRunning = false
        lastTick = nil
    }

    private func tick(now: Date) {
        guard stepRunning, let last = lastTick else { return }
        let elapsed = Int(now.timeIntervalSince(last))
        guard elapsed > 0 else { return }
        stepRemaining = max(0, stepRemaining - elapsed)
        lastTick = now
        if stepRemaining == 0 {
            stepRunning = false
            lastTick = nil
            Feedback.mediumHaptic()
            Feedback.playTimerFinishSound()
        }
    }

    private func format(_ seconds: Int) -> String {
        String(format: "%02d:%02d", seconds / 60, seconds % 60)
    }
}
