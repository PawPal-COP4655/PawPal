
import SwiftUI

struct EditProfileView: View {
    @ObservedObject var store: PawPalStore
    @Environment(\.dismiss) private var dismiss

    @State private var photoData: Data
    @State private var name: String
    @State private var breed: String
    @State private var ageYears: Int
    @State private var ageMonths: Int
    @State private var showingBreeds = false

    init(store: PawPalStore) {
        self.store = store
        _photoData = State(initialValue: store.photoData)

        _name = State(initialValue: store.profile.name)
        _breed = State(initialValue: store.profile.breed)
        _ageYears = State(initialValue: max(0, store.profile.ageInMonths) / 12)
        _ageMonths = State(initialValue: max(0, store.profile.ageInMonths) % 12)
    }

    private var trimmedName: String {
        name.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var trimmedBreed: String {
        breed.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var canSave: Bool {
        !trimmedName.isEmpty && !trimmedBreed.isEmpty
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {

                PawPalHeader(
                    title: store.profile.isCreated ? "Edit Profile" : "Create Profile",
                    subtitle: store.profile.isCreated
                        ? "Update your dog's information"
                        : "Let's meet your dog"
                )

                // MARK: - Puppy Photo

                VStack(spacing: 12) {
                    PuppyPhotoView(isEditable: true, savedPhotoData: $photoData)

                    Text("Add a photo of your dog")
                        .font(.system(size: 13))
                        .foregroundStyle(PawPalColors.mutedGreen)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)

                // MARK: - Name

                VStack(alignment: .leading, spacing: 12) {
                    Text("Name")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(PawPalColors.darkGreen)

                    TextField("Enter dog's name", text: $name)
                        .textInputAutocapitalization(.words)
                        .autocorrectionDisabled()
                        .padding(16)
                        .background(PawPalColors.surface)
                        .clipShape(
                            RoundedRectangle(cornerRadius: 12)
                        )
                }

                // MARK: - Breed

                VStack(alignment: .leading, spacing: 12) {
                    Text("Breed")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(PawPalColors.darkGreen)

                    Button {
                        showingBreeds = true
                    } label: {
                        HStack {
                            Text(breed.isEmpty ? "Choose a breed" : breed)
                                .multilineTextAlignment(.leading)
                            Spacer()
                            Image(systemName: "chevron.up.chevron.down")
                        }
                        .foregroundStyle(PawPalColors.darkGreen)
                        .padding(16)
                        .background(PawPalColors.surface)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Breed")
                    .accessibilityValue(breed.isEmpty ? "Not selected" : breed)
                }

                // MARK: - Age

                VStack(alignment: .leading, spacing: 12) {
                    Text("Age")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(PawPalColors.darkGreen)

                    HStack {
                        Picker("Years", selection: $ageYears) {
                            ForEach(0...max(30, store.profile.ageInMonths / 12), id: \.self) { year in
                                Text("\(year) \(year == 1 ? "year" : "years")").tag(year)
                            }
                        }
                        .accessibilityLabel("Age in years")
                        Spacer()
                        Picker("Months", selection: $ageMonths) {
                            ForEach(0..<12, id: \.self) { month in
                                Text("\(month) \(month == 1 ? "month" : "months")").tag(month)
                            }
                        }
                        .accessibilityLabel("Additional months")
                    }
                    .pickerStyle(.menu)
                    .tint(PawPalColors.darkGreen)
                    .padding(12)
                    .background(PawPalColors.surface)
                    .clipShape(RoundedRectangle(cornerRadius: 12))

                    Text("For a dog younger than one month, choose 0 years and 0 months.")
                        .font(.footnote)
                        .foregroundStyle(PawPalColors.mutedGreen)
                }

                // MARK: - Save Button

                Button(action: saveProfile) {
                    Text(store.profile.isCreated ? "Save Changes" : "Create Profile")
                        .font(.system(size: 16, weight: .semibold))
                        .frame(maxWidth: .infinity)
                        .frame(height: 52)
                        .foregroundStyle(PawPalColors.onPrimary)
                        .background(
                            canSave
                                ? PawPalColors.darkGreen
                                : PawPalColors.mutedGreen
                        )
                        .clipShape(
                            RoundedRectangle(cornerRadius: 18)
                        )
                }
                .disabled(!canSave)
                .padding(.top, 8)

                if !canSave {
                    Text("Enter a name and choose a breed to save.")
                        .font(.system(size: 13))
                        .foregroundStyle(PawPalColors.mutedGreen)
                }
            }
            .padding(24)
        }
        .background(PawPalColors.background)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .navigationBar)
        .sheet(isPresented: $showingBreeds) {
            PawPalBreedPicker(selection: $breed)
        }
    }

    private func saveProfile() {
        guard canSave else {
            return
        }

        store.photoData = photoData
        store.updateProfile(
            name: trimmedName,
            breed: trimmedBreed,
            ageInMonths: ageYears * 12 + ageMonths
        )

        dismiss()
    }
}


private struct PawPalBreedPicker: View {
    @Binding var selection: String
    @Environment(\.dismiss) private var dismiss
    @State private var search = ""
    @State private var customBreed = ""

    private let breeds = [
        "Mixed breed", "Not sure", "Australian Shepherd", "Beagle",
        "Bernese Mountain Dog", "Bichon Frise", "Border Collie", "Boston Terrier",
        "Boxer", "Bulldog", "Cane Corso", "Cavalier King Charles Spaniel",
        "Chihuahua", "Cocker Spaniel", "Dachshund", "Dalmatian", "Doberman Pinscher",
        "English Springer Spaniel", "French Bulldog", "German Shepherd",
        "Golden Retriever", "Great Dane", "Greyhound", "Havanese", "Labrador Retriever",
        "Maltese", "Miniature Schnauzer", "Pembroke Welsh Corgi", "Pomeranian",
        "Poodle", "Portuguese Water Dog", "Pug", "Rottweiler", "Samoyed",
        "Shetland Sheepdog", "Shiba Inu", "Shih Tzu", "Siberian Husky",
        "Staffordshire Bull Terrier", "Standard Schnauzer", "West Highland White Terrier",
        "Whippet", "Yorkshire Terrier"
    ]

    private var filteredBreeds: [String] {
        let query = search.trimmingCharacters(in: .whitespacesAndNewlines)
        return breeds.filter { query.isEmpty || $0.localizedCaseInsensitiveContains(query) }
    }

    var body: some View {
        NavigationStack {
            List {
                if !selection.isEmpty && !breeds.contains(selection) {
                    Section("Current breed") {
                        breedButton(selection)
                    }
                }

                Section("Choose a breed") {
                    ForEach(filteredBreeds, id: \.self) { breed in
                        breedButton(breed)
                    }
                    if filteredBreeds.isEmpty {
                        Text("No matching breeds. Enter yours below.")
                            .foregroundStyle(PawPalColors.mutedGreen)
                    }
                }

                Section("Other breed or mix") {
                    TextField("Enter a breed or mix", text: $customBreed)
                        .textInputAutocapitalization(.words)
                    Button("Use this breed") {
                        choose(customBreed.trimmingCharacters(in: .whitespacesAndNewlines))
                    }
                    .disabled(customBreed.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
            .scrollContentBackground(.hidden)
            .background(PawPalColors.background)
            .navigationTitle("Choose Breed")
            .navigationBarTitleDisplayMode(.inline)
            .searchable(text: $search, prompt: "Search common breeds")
            .tint(PawPalColors.darkGreen)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }

    private func breedButton(_ breed: String) -> some View {
        Button {
            choose(breed)
        } label: {
            HStack {
                Text(breed)
                    .foregroundStyle(PawPalColors.darkGreen)
                Spacer()
                if breed == selection {
                    Image(systemName: "checkmark")
                        .foregroundStyle(PawPalColors.darkGreen)
                }
            }
        }
        .accessibilityAddTraits(breed == selection ? .isSelected : [])
    }

    private func choose(_ breed: String) {
        selection = breed
        dismiss()
    }
}
