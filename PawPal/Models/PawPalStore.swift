import Foundation
import SwiftUI
import Combine

// MARK: - Dog Profile

struct PuppyProfile: Codable {
    var name: String = ""
    var breed: String = ""
    var ageInMonths: Int = 0

    var ageDescription: String {
        let years = max(0, ageInMonths) / 12
        let months = max(0, ageInMonths) % 12
        let yearText = "\(years) \(years == 1 ? "year" : "years")"
        let monthText = "\(months) \(months == 1 ? "month" : "months")"
        if years == 0 { return monthText }
        if months == 0 { return yearText }
        return "\(yearText), \(monthText)"
    }

    var isCreated: Bool {
        !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
}

// MARK: - Activity Categories

enum ActivityCategory: String, Codable, CaseIterable, Identifiable {
    case feeding = "Feeding"
    case potty = "Potty Break"
    case grooming = "Grooming"
    case playtime = "Playtime"
    case medication = "Medication"
    case other = "Other"

    var id: String { rawValue }

    var symbol: String {
        switch self {
        case .feeding:
            return "fork.knife"
        case .potty:
            return "pawprint"
        case .grooming:
            return "sparkles"
        case .playtime:
            return "tennisball"
        case .medication:
            return "cross.vial"
        case .other:
            return "checklist"
        }
    }
}

// MARK: - Puppy Care Activity

struct CareActivity: Identifiable, Codable {
    var id: UUID = UUID()
    var category: ActivityCategory
    var date: Date
    var notes: String
    var isCompleted: Bool = false
    var completedAt: Date? = nil
    var reminderEnabled: Bool? = nil

    var title: String {
        category.rawValue
    }
}

// MARK: - Weight Record

struct WeightRecord: Identifiable, Codable {
    var id: UUID = UUID()
    var date: Date
    var weightInPounds: Double
}

// MARK: - Data Store

@MainActor
final class PawPalStore: ObservableObject {

    @Published var profile: PuppyProfile {
        didSet {
            save()
        }
    }

    @Published var activities: [CareActivity] {
        didSet {
            save()
        }
    }

    @Published var weightRecords: [WeightRecord] {
        didSet {
            save()
        }
    }

    @Published var photoData: Data { didSet { save() } }
    @Published private(set) var loadWarning: String?
    private let storageKey: String
    private var storageReadFailed = false

    private struct SavedData: Codable {
        var profile: PuppyProfile
        var activities: [CareActivity]
        var weightRecords: [WeightRecord]
        var photoData: Data?
    }

    init() {
        storageKey = "PawPalSavedData"
        profile = PuppyProfile()
        activities = []
        weightRecords = []
        photoData = Data()
        if let data = UserDefaults.standard.data(forKey: storageKey) {
            do {
                let saved = try JSONDecoder().decode(SavedData.self, from: data)
                profile = saved.profile
                activities = saved.activities
                weightRecords = saved.weightRecords
                photoData = saved.photoData ?? UserDefaults.standard.data(forKey: "PawPalPuppyPhoto") ?? Data()
            } catch {
                storageReadFailed = true
                loadWarning = "Saved care data couldn't be opened. It has been preserved. Restore a backup before making changes."
            }
        } else {
            photoData = UserDefaults.standard.data(forKey: "PawPalPuppyPhoto") ?? Data()
        }
    }

    func restoreReminders() async {
        guard !Task.isCancelled else { return }
        for activity in activities where activity.reminderEnabled == true && !activity.isCompleted && activity.date > Date() {
            guard !Task.isCancelled else { return }
            try? await NotificationManager.scheduleReminder(for: activity, puppyName: profile.name)
            if Task.isCancelled { NotificationManager.cancelReminder(for: activity.id) }
        }
    }

    // MARK: - Save Data

    private func save() {
        guard !storageReadFailed else { return }
        let savedData = SavedData(
            profile: profile,
            activities: activities,
            weightRecords: weightRecords,
            photoData: photoData
        )

        guard let data = try? JSONEncoder().encode(savedData) else {
            return
        }

        UserDefaults.standard.set(data, forKey: storageKey)
        UserDefaults.standard.set(photoData, forKey: "PawPalPuppyPhoto")
    }

    // MARK: - Profile

    func updateProfile(name: String, breed: String, ageInMonths: Int) {
        profile = PuppyProfile(
            name: name,
            breed: breed,
            ageInMonths: max(0, ageInMonths)
        )
    }

    // MARK: - Activities

    func addActivity(
        category: ActivityCategory,
        date: Date,
        notes: String
    ) {
        let activity = CareActivity(
            category: category,
            date: date,
            notes: notes
        )

        activities.append(activity)
    }

    func toggleCompletion(for activity: CareActivity) {
        guard let index = activities.firstIndex(
            where: { $0.id == activity.id }
        ) else {
            return
        }

        activities[index].isCompleted.toggle()

        activities[index].completedAt =
            activities[index].isCompleted ? Date() : nil
    }

    func deleteActivity(id: UUID) {
        activities.removeAll { $0.id == id }
    }

    // MARK: - Activity Lists

    var todaysActivities: [CareActivity] {
        activities
            .filter {
                Calendar.current.isDateInToday($0.date)
            }
            .sorted { $0.date < $1.date }
    }

    var pendingActivities: [CareActivity] {
        activities
            .filter { !$0.isCompleted }
            .sorted { $0.date < $1.date }
    }

    var completedActivities: [CareActivity] {
        activities
            .filter { $0.isCompleted }
            .sorted {
                ($0.completedAt ?? $0.date) >
                ($1.completedAt ?? $1.date)
            }
    }

    // MARK: - Weight Tracking

    func addWeight(_ weight: Double, on date: Date = Date()) {
        guard weight > 0, weight.isFinite else {
            return
        }

        let record = WeightRecord(
            date: date,
            weightInPounds: weight
        )

        weightRecords.append(record)
    }

    func deleteWeightRecord(id: UUID) {
        weightRecords.removeAll { $0.id == id }
    }

    var sortedWeightRecords: [WeightRecord] {
        weightRecords.sorted { $0.date < $1.date }
    }

    var latestWeight: Double? {
        sortedWeightRecords.last?.weightInPounds
    }
}

