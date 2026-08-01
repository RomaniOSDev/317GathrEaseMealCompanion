import SwiftUI
import StoreKit

struct SettingsView: View {
    @EnvironmentObject private var store: AppDataStore
    @State private var confirmReset = false
    @State private var showStats = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("Settings")
                .font(.custom("Georgia", size: 30))
                .foregroundStyle(Color("AppTextPrimary"))
                .padding(.horizontal, 16)
                .padding(.top, 12)
                .padding(.bottom, 12)

            ScrollView {
                VStack(spacing: 14) {
                    statsCard

                    feedbackCard

                    settingsButton(title: "Kitchen Statistics", symbol: "chart.bar.fill") {
                        showStats = true
                    }

                    settingsButton(title: "Rate Us", symbol: "star.fill") {
                        requestReview()
                    }

                    settingsButton(title: "Privacy Policy", symbol: "hand.raised.fill") {
                        open(AppLink.privacyPolicy)
                    }

                    settingsButton(title: "Terms of Use", symbol: "doc.text.fill") {
                        open(AppLink.termsOfUse)
                    }

                    settingsButton(title: "Reset All Data", symbol: "trash.fill", destructive: true) {
                        confirmReset = true
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 96)
            }
            .scrollDismissesKeyboard(.interactively)
        }
        .kitchenScreenBackground()
        .dismissKeyboardOnTap()
        .sheet(isPresented: $showStats) {
            StatsView()
                .environmentObject(store)
        }
        .confirmationDialog("Reset all data?", isPresented: $confirmReset, titleVisibility: .visible) {
            Button("Reset All Data", role: .destructive) {
                store.resetAllData()
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This clears recipes favorites, checklist, timers, and achievements.")
        }
    }

    private var statsCard: some View {
        Button {
            showStats = true
        } label: {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text("Kitchen Stats")
                        .font(.custom("Georgia", size: 20))
                        .foregroundStyle(Color("AppTextPrimary"))
                    Spacer()
                    Text("Open charts")
                        .font(.system(size: 12, weight: .semibold, design: .rounded))
                        .foregroundStyle(Color("AppAccent"))
                }
                statRow("Recipes viewed", "\(store.recipesViewed)")
                statRow("Favorites collected", "\(store.favoriteRecipes.count)")
                statRow("Lists completed", "\(store.listsCompleted)")
                statRow("Day streak", "\(store.streakDays)")
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(Color("AppSurface"))
                    .shadow(color: Color.black.opacity(0.18), radius: 8, x: 0, y: 4)
            )
            .overlay(alignment: .bottom) {
                Rectangle()
                    .fill(Color("AppPrimary"))
                    .frame(height: 3)
                    .padding(.horizontal, 14)
            }
        }
        .buttonStyle(.plain)
    }

    private var feedbackCard: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Feedback")
                .font(.custom("Georgia", size: 18))
                .foregroundStyle(Color("AppTextPrimary"))
                .padding(.bottom, 6)

            Toggle(isOn: $store.soundEnabled) {
                Label("Sound effects", systemImage: "speaker.wave.2.fill")
                    .font(.system(size: 16, weight: .medium, design: .rounded))
                    .foregroundStyle(Color("AppTextPrimary"))
            }
            .tint(Color("AppPrimary"))
            .padding(.vertical, 8)

            Toggle(isOn: $store.hapticsEnabled) {
                Label("Haptic feedback", systemImage: "iphone.radiowaves.left.and.right")
                    .font(.system(size: 16, weight: .medium, design: .rounded))
                    .foregroundStyle(Color("AppTextPrimary"))
            }
            .tint(Color("AppPrimary"))
            .padding(.vertical, 8)

            Text("When off, all app sounds or haptics stay muted.")
                .font(.system(size: 12, design: .rounded))
                .foregroundStyle(Color("AppTextSecondary"))
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(Color("AppSurface"))
        )
    }

    private func statRow(_ title: String, _ value: String) -> some View {
        HStack {
            Text(title)
                .font(.system(size: 14, design: .rounded))
                .foregroundStyle(Color("AppTextSecondary"))
            Spacer()
            Text(value)
                .font(.system(size: 15, weight: .semibold, design: .rounded))
                .foregroundStyle(Color("AppTextPrimary"))
        }
    }

    private func settingsButton(title: String, symbol: String, destructive: Bool = false, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Image(systemName: symbol)
                    .foregroundStyle(destructive ? Color("AppAccent") : Color("AppPrimary"))
                    .frame(width: 24)
                Text(title)
                    .font(.system(size: 16, weight: .medium, design: .rounded))
                    .foregroundStyle(destructive ? Color("AppAccent") : Color("AppTextPrimary"))
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(Color("AppTextSecondary"))
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(Color("AppSurface"))
            )
        }
        .buttonStyle(.plain)
    }

    private func requestReview() {
        guard let scene = UIApplication.shared.connectedScenes
            .compactMap({ $0 as? UIWindowScene })
            .first(where: { $0.activationState == .foregroundActive })
            ?? UIApplication.shared.connectedScenes.compactMap({ $0 as? UIWindowScene }).first
        else { return }
        SKStoreReviewController.requestReview(in: scene)
    }

    private func open(_ string: String) {
        guard let url = URL(string: string) else { return }
        UIApplication.shared.open(url)
    }
}
