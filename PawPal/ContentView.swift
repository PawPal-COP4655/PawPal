import SwiftUI

struct ContentView: View {
    @ObservedObject var store: PawPalStore

    var body: some View {
        TabView {
            NavigationStack { HomeScreen(store: store) }
                .tabItem { Label("Home", systemImage: "house") }
            NavigationStack { ActivitiesScreen(store: store) }
                .tabItem { Label("Activities", systemImage: "pawprint") }
            NavigationStack { LearnScreen(store: store) }
                .tabItem { Label("Learn", systemImage: "book") }
            NavigationStack { HistoryScreen(store: store) }
                .tabItem { Label("History", systemImage: "calendar") }
            NavigationStack { ProfileScreen(store: store) }
                .tabItem { Label("Profile", systemImage: "person.crop.circle") }
        }
        .tint(PawPalColors.darkGreen)
        .toolbarBackground(PawPalColors.background, for: .tabBar)
        .toolbarBackground(.visible, for: .tabBar)
        .overlay(alignment: .top) {
            if let warning = store.loadWarning {
                Text(warning)
                    .font(.footnote)
                    .padding()
                    .background(PawPalColors.gold)
            }
        }
    }
}

struct PawPalHeader: View {
    let title: String
    let subtitle: String
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.system(.largeTitle, design: .rounded, weight: .bold))
                .foregroundStyle(PawPalColors.darkGreen)
            Text(subtitle)
                .foregroundStyle(PawPalColors.mutedGreen)
                .font(.subheadline)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct PawPalEmptyState: View {
    let symbol: String
    let title: String
    let message: String
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: symbol)
                .font(.largeTitle)
                .foregroundStyle(PawPalColors.darkGreen)
                .padding(18)
                .background(PawPalColors.gold.opacity(0.2), in: Circle())
            Text(title).font(.headline)
            Text(message)
                .font(.subheadline)
                .foregroundStyle(PawPalColors.mutedGreen)
                .multilineTextAlignment(.center)
        }
        .foregroundStyle(PawPalColors.darkGreen)
        .frame(maxWidth: .infinity)
        .pawPalCard()
    }
}

struct PawPalActivityCard: View {
    let activity: CareActivity
    var showDate = false
    var body: some View {
        HStack(alignment: .center, spacing: 12) {
            Image(systemName: activity.category.symbol)
                .font(.title3)
                .frame(width: 44, height: 44)
                .foregroundStyle(PawPalColors.darkGreen)
                .background(PawPalColors.darkGreen.opacity(0.08), in: RoundedRectangle(cornerRadius: 14))
            VStack(alignment: .leading, spacing: 6) {
                Text(activity.title)
                    .font(.system(.headline, design: .rounded))
                    .foregroundStyle(PawPalColors.darkGreen)
                Text(activity.date.formatted(date: showDate ? .abbreviated : .omitted, time: .shortened))
                    .font(.caption)
                    .foregroundStyle(PawPalColors.mutedGreen)
            }
            Spacer(minLength: 4)
            Text(activity.isCompleted ? "Completed" : "Pending")
                .font(.caption.weight(.semibold))
                .foregroundStyle(activity.isCompleted ? PawPalColors.darkGreen : PawPalColors.pendingBrown)
                .padding(.horizontal, 9)
                .padding(.vertical, 7)
                .background(activity.isCompleted ? PawPalColors.darkGreen.opacity(0.08) : PawPalColors.gold.opacity(0.22), in: Capsule())
        }
        .pawPalCard()
    }
}

struct PawPalActivityLink: View {
    @ObservedObject var store: PawPalStore
    let activity: CareActivity
    var showDate = false
    var body: some View {
        NavigationLink {
            ActivityDetailView(store: store, activityID: activity.id)
        } label: {
            PawPalActivityCard(activity: activity, showDate: showDate)
        }
        .buttonStyle(.plain)
    }
}

struct PawPalAddActivityButton: View {
    @ObservedObject var store: PawPalStore
    var body: some View {
        NavigationLink { AddActivityView(store: store) } label: {
            Label("Add Activity", systemImage: "plus")
        }
        .buttonStyle(PawPalPrimaryButtonStyle())
    }
}

struct HomeScreen: View {
    @ObservedObject var store: PawPalStore
    // Refresh date-based lists when the app crosses midnight while remaining open.
    var body: some View {
        TimelineView(.periodic(from: .now, by: 60)) { _ in
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    PawPalBrand(stacked: true)
                        .frame(maxWidth: .infinity, alignment: .center)
                    PawPalHeader(
                        title: "A little care, every day.",
                        subtitle: "\(store.profile.isCreated ? store.profile.name + "'s" : "Your dog's") day, all in one place."
                    )
                    if !store.profile.isCreated {
                        NavigationLink { EditProfileView(store: store) } label: {
                            VStack(alignment: .leading, spacing: 10) {
                                Label("Let's meet your dog", systemImage: "pawprint.fill")
                                    .font(.headline)
                                Text("Add a name, breed, age, and a favorite photo.")
                                    .font(.subheadline)
                                Text("Create Dog Profile →").fontWeight(.semibold)
                            }
                            .foregroundStyle(PawPalColors.darkGreen)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .pawPalCard()
                        }
                        .buttonStyle(.plain)
                    }
                    HStack(spacing: 12) {
                        progressCard(title: "Pending", count: store.todaysActivities.filter { !$0.isCompleted }.count, completed: false)
                        progressCard(title: "Completed", count: store.todaysActivities.filter { $0.isCompleted }.count, completed: true)
                    }
                    Text("Today's Activities")
                        .font(.system(.title2, design: .rounded, weight: .bold))
                    if store.todaysActivities.isEmpty {
                        PawPalEmptyState(symbol: "calendar", title: "A fresh start", message: "Add an activity to start your dog's routine.")
                    } else {
                        ForEach(store.todaysActivities) { activity in
                            PawPalActivityLink(store: store, activity: activity)
                        }
                    }
                    PawPalAddActivityButton(store: store)
                }
                .padding(24)
            }
        }
        .foregroundStyle(PawPalColors.darkGreen)
        .background(PawPalColors.background)
        .toolbar(.hidden, for: .navigationBar)
    }

    private func progressCard(title: String, count: Int, completed: Bool) -> some View {
        HStack(spacing: 12) {
            Image(systemName: completed ? "checkmark.circle" : "clock")
                .font(.title2)
            VStack(alignment: .leading, spacing: 4) {
                Text(title).font(.caption.weight(.semibold))
                Text("\(count)").font(.system(.title, design: .rounded, weight: .bold))
            }
            Spacer(minLength: 0)
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(completed ? PawPalColors.gold.opacity(0.22) : PawPalColors.darkGreen.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 22))
    }
}

struct ActivitiesScreen: View {
    @ObservedObject var store: PawPalStore
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                PawPalHeader(title: "Activities", subtitle: "A routine that works for your dog.")
                PawPalAddActivityButton(store: store)
                if store.activities.isEmpty {
                    PawPalEmptyState(symbol: "list.clipboard", title: "No activities yet", message: "Plan a meal, potty break, or playtime.")
                } else {
                    ForEach(store.activities.sorted { $0.date < $1.date }) { activity in
                        PawPalActivityLink(store: store, activity: activity, showDate: true)
                    }
                }
            }
            .padding(24)
        }
        .background(PawPalColors.background)
        .toolbar(.hidden, for: .navigationBar)
    }
}

struct HistoryScreen: View {
    @ObservedObject var store: PawPalStore
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                PawPalHeader(title: "History", subtitle: "Every little act of care adds up.")
                if store.completedActivities.isEmpty {
                    PawPalEmptyState(symbol: "checkmark.circle", title: "No completed activities", message: "Completed care will appear here.")
                } else {
                    ForEach(store.completedActivities) { activity in
                        PawPalActivityLink(store: store, activity: activity, showDate: true)
                    }
                }
            }
            .padding(24)
        }
        .background(PawPalColors.background)
        .toolbar(.hidden, for: .navigationBar)
    }
}

struct ProfileScreen: View {
    @ObservedObject var store: PawPalStore

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                PawPalBrand()
                PawPalHeader(title: "Profile", subtitle: "Your dog, your everyday companion.")
                profileCard
                NavigationLink { WeightTrackingView(store: store) } label: {
                    navigationRow("Weight Tracking", symbol: "scalemass")
                }
                .buttonStyle(.plain)
                NavigationLink { ShareCareView(store: store) } label: {
                    navigationRow("Share Care Info", symbol: "square.and.arrow.up")
                }
                .buttonStyle(.plain)
            }
            .padding(24)
        }
        .foregroundStyle(PawPalColors.darkGreen)
        .background(PawPalColors.background)
        .toolbar(.hidden, for: .navigationBar)
    }

    private var profileCard: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack(alignment: .center, spacing: 18) {
                PuppyPhotoView(isEditable: false, savedPhotoData: $store.photoData)
                VStack(alignment: .leading, spacing: 6) {
                    Text(store.profile.isCreated ? store.profile.name : "Your Dog")
                        .font(.system(.title2, design: .rounded, weight: .bold))
                    Text(store.profile.breed.isEmpty ? "Let's get acquainted" : store.profile.breed)
                        .font(.subheadline)
                    if store.profile.isCreated {
                        Text(store.profile.ageDescription).font(.subheadline)
                    }
                }
            }
            NavigationLink { EditProfileView(store: store) } label: {
                Text(store.profile.isCreated ? "Edit Profile" : "Create Profile")
            }
            .buttonStyle(PawPalPrimaryButtonStyle())
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .pawPalCard()
    }

    private func navigationRow(_ title: String, symbol: String) -> some View {
        HStack(spacing: 16) {
            Image(systemName: symbol)
                .font(.title2)
                .frame(width: 44, height: 44)
                .background(PawPalColors.darkGreen.opacity(0.08), in: RoundedRectangle(cornerRadius: 14))
            Text(title).font(.headline)
            Spacer()
            Image(systemName: "chevron.right").font(.subheadline)
        }
        .foregroundStyle(PawPalColors.darkGreen)
        .pawPalCard()
    }
}
