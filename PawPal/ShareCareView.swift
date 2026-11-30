
import SwiftUI

struct ShareCareView: View {
    @ObservedObject var store: PawPalStore

    private var puppyName: String {
        store.profile.name.isEmpty
            ? "My Dog"
            : store.profile.name
    }

    private var puppyBreed: String {
        store.profile.breed.isEmpty
            ? "Not provided"
            : store.profile.breed
    }

    private var recentActivities: [CareActivity] {
        Array(
            store.activities
                .sorted { $0.date > $1.date }
                .prefix(10)
        )
    }

    private var careSummary: String {
        var lines: [String] = [
            "PawPal - Dog Care Summary",
            "",
            "Dog Profile",
            "Name: \(puppyName)",
            "Breed: \(puppyBreed)",
            "Age: \(store.profile.ageDescription)"
        ]

        if let weight = store.latestWeight {
            lines.append(
                String(format: "Latest Weight: %.1f lbs", weight)
            )
        }

        lines.append("")
        lines.append("Recent Activities")

        if recentActivities.isEmpty {
            lines.append("No activities recorded yet.")
        } else {
            for activity in recentActivities {
                let status = activity.isCompleted
                    ? "Completed"
                    : "Pending"

                let dateText = activity.date.formatted(
                    date: .abbreviated,
                    time: .shortened
                )

                lines.append(
                    "\(activity.title) - \(dateText) - \(status)"
                )

                if !activity.notes.isEmpty {
                    lines.append("Notes: \(activity.notes)")
                }
            }
        }

        lines.append("")
        lines.append("Shared from PawPal")

        return lines.joined(separator: "\n")
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                PawPalHeader(
                    title: "Share Care Info",
                    subtitle: "Keep your dog's caregivers informed"
                )
                profileSummary
                activitySummary
                shareButton
                Text("This summary includes profile details, the latest weight, and notes from recent activities.")
                    .font(.footnote)
                    .foregroundStyle(PawPalColors.mutedGreen)
            }
            .padding(24)
        }
        .background(PawPalColors.background)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .navigationBar)
    }

    private var profileSummary: some View {
        VStack(alignment: .leading, spacing: 16) {
            Label("Dog Summary", systemImage: "pawprint.fill")
                .font(.headline)
                .foregroundStyle(PawPalColors.darkGreen)
            Divider()
            summaryRow(title: "Name", value: puppyName)
            summaryRow(title: "Breed", value: puppyBreed)
            summaryRow(title: "Age", value: store.profile.ageDescription)
            if let weight = store.latestWeight {
                summaryRow(title: "Latest Weight", value: String(format: "%.1f lbs", weight))
            }
        }
        .padding(20)
        .background(Color(red: 251 / 255, green: 247 / 255, blue: 238 / 255))
        .clipShape(RoundedRectangle(cornerRadius: 22))
    }

    private var activitySummary: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Recent Activities")
                .font(.title2.bold())
                .foregroundStyle(PawPalColors.darkGreen)
            if recentActivities.isEmpty {
                PawPalEmptyState(
                    symbol: "list.clipboard",
                    title: "No activities yet",
                    message: "Your dog's recent activities will appear here."
                )
            } else {
                ForEach(recentActivities) { activity in
                    PawPalActivityCard(activity: activity)
                }
            }
        }
    }

    private var shareButton: some View {
        ShareLink(item: careSummary) {
            Label("Share Care Summary", systemImage: "square.and.arrow.up")
                .font(.headline)
                .frame(maxWidth: .infinity, minHeight: 52)
                .foregroundStyle(Color(red: 251 / 255, green: 247 / 255, blue: 238 / 255))
                .background(PawPalColors.darkGreen)
                .clipShape(RoundedRectangle(cornerRadius: 18))
        }
        .buttonStyle(.plain)
    }

    // MARK: - Summary Row

    private func summaryRow(
        title: String,
        value: String
    ) -> some View {
        HStack(alignment: .top) {
            Text(title)
                .foregroundStyle(PawPalColors.mutedGreen)

            Spacer()

            Text(value)
                .fontWeight(.medium)
                .foregroundStyle(PawPalColors.darkGreen)
                .multilineTextAlignment(.trailing)
        }
        .font(.system(size: 14))
    }
}

