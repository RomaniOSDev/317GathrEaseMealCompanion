import SwiftUI
import Charts

struct StatsView: View {
    @EnvironmentObject private var store: AppDataStore
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    summaryGrid
                    activityChartCard
                    categoryChartCard
                    favoritesChartCard
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .padding(.bottom, 28)
            }
            .kitchenScreenBackground()
            .navigationTitle("Kitchen Statistics")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                        .foregroundStyle(Color("AppAccent"))
                }
            }
            .toolbarBackground(Color("AppSurface"), for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
        .preferredColorScheme(.dark)
    }

    private var summaryGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
            summaryTile(title: "Recipes viewed", value: "\(store.recipesViewed)", symbol: "book.fill")
            summaryTile(title: "Favorites", value: "\(store.favoriteRecipes.count)", symbol: "heart.fill")
            summaryTile(title: "Lists done", value: "\(store.listsCompleted)", symbol: "checklist")
            summaryTile(title: "Day streak", value: "\(store.streakDays)", symbol: "flame.fill")
        }
    }

    private func summaryTile(title: String, value: String, symbol: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Image(systemName: symbol)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(Color("AppPrimary"))
            Text(value)
                .font(.system(size: 26, weight: .bold, design: .rounded))
                .foregroundStyle(Color("AppTextPrimary"))
            Text(title)
                .font(.system(size: 13, design: .rounded))
                .foregroundStyle(Color("AppTextSecondary"))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color("AppSurface"))
        )
    }

    private var activityChartCard: some View {
        chartCard(title: "Last 7 days activity") {
            let data = store.recentDayActivities
            if data.allSatisfy({ $0.totalActions == 0 }) {
                emptyChartHint("Cook, check items, or finish timers to fill this chart.")
            } else {
                Chart {
                    ForEach(data) { day in
                        BarMark(
                            x: .value("Day", shortDay(day.day)),
                            y: .value("Actions", day.totalActions)
                        )
                        .foregroundStyle(Color("AppPrimary").gradient)
                        .cornerRadius(6)
                    }
                }
                .chartYAxis {
                    AxisMarks(position: .leading) { _ in
                        AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5))
                            .foregroundStyle(Color("AppTextSecondary").opacity(0.35))
                        AxisValueLabel()
                            .foregroundStyle(Color("AppTextSecondary"))
                    }
                }
                .chartXAxis {
                    AxisMarks { _ in
                        AxisValueLabel()
                            .foregroundStyle(Color("AppTextSecondary"))
                    }
                }
                .frame(height: 200)
            }
        }
    }

    private var categoryChartCard: some View {
        chartCard(title: "Checklist by category") {
            let data = store.groceryCategoryCounts
            if data.isEmpty {
                emptyChartHint("Add grocery items to see category breakdown.")
            } else {
                Chart {
                    ForEach(data, id: \.category) { item in
                        BarMark(
                            x: .value("Count", item.count),
                            y: .value("Category", item.category)
                        )
                        .foregroundStyle(Color("AppPrimary").gradient)
                        .cornerRadius(6)
                    }
                }
                .chartXAxis {
                    AxisMarks { _ in
                        AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5))
                            .foregroundStyle(Color("AppTextSecondary").opacity(0.35))
                        AxisValueLabel()
                            .foregroundStyle(Color("AppTextSecondary"))
                    }
                }
                .chartYAxis {
                    AxisMarks { _ in
                        AxisValueLabel()
                            .foregroundStyle(Color("AppTextPrimary"))
                    }
                }
                .frame(height: max(140, CGFloat(data.count) * 36))
            }
        }
    }

    private var favoritesChartCard: some View {
        chartCard(title: "Favorite recipes by tag") {
            let data = store.recipeTagFavoriteCounts
            if data.isEmpty {
                emptyChartHint("Heart a few recipes to see your taste profile.")
            } else {
                Chart {
                    ForEach(data, id: \.tag) { item in
                        BarMark(
                            x: .value("Count", item.count),
                            y: .value("Tag", item.tag)
                        )
                        .foregroundStyle(Color("AppAccent").gradient)
                        .cornerRadius(6)
                    }
                }
                .chartXAxis {
                    AxisMarks { _ in
                        AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5))
                            .foregroundStyle(Color("AppTextSecondary").opacity(0.35))
                        AxisValueLabel()
                            .foregroundStyle(Color("AppTextSecondary"))
                    }
                }
                .chartYAxis {
                    AxisMarks { _ in
                        AxisValueLabel()
                            .foregroundStyle(Color("AppTextPrimary"))
                    }
                }
                .frame(height: max(140, CGFloat(data.count) * 36))
            }
        }
    }

    private func chartCard<Content: View>(title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(title)
                .font(.custom("Georgia", size: 20))
                .foregroundStyle(Color("AppTextPrimary"))
            content()
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(Color("AppSurface"))
        )
    }

    private func emptyChartHint(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 14, design: .rounded))
            .foregroundStyle(Color("AppTextSecondary"))
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.vertical, 28)
    }

    private func shortDay(_ key: String) -> String {
        let parser = DateFormatter()
        parser.calendar = Calendar.current
        parser.dateFormat = "yyyy-MM-dd"
        guard let date = parser.date(from: key) else { return key }
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE"
        return formatter.string(from: date)
    }
}
