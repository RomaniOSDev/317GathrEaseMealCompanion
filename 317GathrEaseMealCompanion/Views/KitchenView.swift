import SwiftUI

struct KitchenView: View {
    @EnvironmentObject private var store: AppDataStore
    @StateObject private var viewModel = KitchenViewModel()

    var body: some View {
        VStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 10) {
                Text("Kitchen Hub")
                    .font(.custom("Georgia", size: 30))
                    .foregroundStyle(Color("AppTextPrimary"))
                Text(subtitle)
                    .font(.system(size: 14, design: .rounded))
                    .foregroundStyle(Color("AppTextSecondary"))

                Picker("Kitchen", selection: $store.kitchenSegment) {
                    Text("Checklist").tag(0)
                    Text("Timer").tag(1)
                    Text("Plan").tag(2)
                }
                .pickerStyle(.segmented)
                .padding(.top, 4)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 16)
            .padding(.top, 12)
            .padding(.bottom, 8)

            Group {
                switch store.kitchenSegment {
                case 0:
                    ChecklistView(viewModel: viewModel)
                case 1:
                    TimerView(viewModel: viewModel)
                default:
                    MealPlannerView()
                }
            }
            .padding(.bottom, 72)
        }
        .kitchenScreenBackground()
        .dismissKeyboardOnTap()
    }

    private var subtitle: String {
        switch store.kitchenSegment {
        case 0: return "Smart grocery list with buy-today focus"
        case 1: return "Presets and culinary countdowns"
        default: return "Plan meals for every day of the week"
        }
    }
}
