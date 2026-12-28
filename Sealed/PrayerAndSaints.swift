import SwiftUI

enum PrayerDestination: Hashable {
    case prayer(String), rosary
}

struct PrayerLibraryView: View {
    @EnvironmentObject private var store: StudyStore
    @Binding var selection: PrayerDestination?
    @Binding var preferredColumn: NavigationSplitViewColumn
    @State private var search = ""
    @State private var favoritesOnly = false
    private let categories = ["Essentials", "Confirmation", "Reconciliation", "Daily life", "Marian"]
    private var filtered: [Prayer] {
        store.curriculum.prayers.filter { prayer in
            (!favoritesOnly || store.state.prayerFavorites.contains(prayer.id)) &&
                (search.isEmpty || "\(prayer.title) \(prayer.category) \(prayer.text)".localizedCaseInsensitiveContains(search))
        }
    }

    var body: some View {
        NavigationSplitView(preferredCompactColumn: $preferredColumn) {
            List(selection: $selection) {
                Section {
                    if search.isEmpty && !favoritesOnly {
                        NavigationLink(value: PrayerDestination.rosary) {
                            LibraryRow(icon: "circle.dotted.circle", title: "Pray the Rosary", subtitle: "Guided mysteries and bead-by-bead prayer")
                        }
                    }
                    Toggle("Favorites only", isOn: $favoritesOnly)
                }
                if filtered.isEmpty {
                    Section {
                        ContentUnavailableView("No matching prayers", systemImage: "hands.sparkles",
                                               description: Text("Try another search or turn off Favorites only."))
                    }
                }
                ForEach(categories, id: \.self) { category in
                    let matches = filtered.filter { $0.category == category }
                    if !matches.isEmpty {
                        Section(category) {
                            ForEach(matches) { prayer in
                                NavigationLink(value: PrayerDestination.prayer(prayer.id)) {
                                    LibraryRow(icon: store.state.prayerFavorites.contains(prayer.id) ? "heart.fill" : "book",
                                               title: prayer.title)
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Prayer")
            .navigationBarTitleDisplayMode(.inline)
            .searchable(text: $search, prompt: "Find a prayer or devotion")
        } detail: {
            NavigationStack {
                detail.id(selection)
            }
        }
        .navigationSplitViewStyle(.balanced)
    }

    @ViewBuilder private var detail: some View {
        switch selection {
        case .prayer(let id):
            if let prayer = store.curriculum.prayers.first(where: { $0.id == id }) {
                PrayerDetail(prayer: prayer)
            } else { placeholder }
        case .rosary:
            RosaryView()
        case nil:
            placeholder
        }
    }

    private var placeholder: some View {
        Screen {
            Card {
                Label("A moment for prayer", systemImage: "hands.sparkles").font(.title2.weight(.semibold))
                    .foregroundStyle(Theme.accent)
                Text("Choose a prayer, prepare for confession, or spend time meditating on the mysteries of the Rosary.")
                    .foregroundStyle(.secondary)
                PrimaryButton(title: "Pray the Rosary", systemImage: "circle.dotted.circle") {
                    selection = .rosary
                    preferredColumn = .detail
                }
            }
        }
        .navigationTitle("Prayer library")
        .navigationBarTitleDisplayMode(.inline)
    }
}
struct PrayerDetail: View {
    @EnvironmentObject private var store: StudyStore
    let prayer: Prayer
    @ScaledMetric(relativeTo: .body) private var fontSize = 21.0
    var body: some View {
        Screen {
            Text(prayer.category.uppercased()).font(.caption.weight(.semibold)).foregroundStyle(Theme.accent).tracking(1)
            Text(prayer.title).font(.system(.largeTitle, design: .serif, weight: .semibold))
                .accessibilityAddTraits(.isHeader)
            Card {
                Text(prayer.text).font(.system(size: fontSize, design: .serif))
                    .lineSpacing(7).textSelection(.enabled).fixedSize(horizontal: false, vertical: true)
                if !prayer.note.isEmpty {
                    Divider()
                    Text(prayer.note).font(.footnote).foregroundStyle(.secondary)
                }
            }
            if prayer.id == "rosary" {
                NavigationLink { RosaryView() } label: {
                    Label("Start guided Rosary", systemImage: "circle.dotted.circle")
                        .frame(maxWidth: .infinity)
                }.buttonStyle(.borderedProminent).controlSize(.large)
            }
        }
        .navigationTitle(prayer.title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button { store.togglePrayer(prayer.id) } label: {
                    Label(store.state.prayerFavorites.contains(prayer.id) ? "Remove favorite" : "Add favorite",
                          systemImage: store.state.prayerFavorites.contains(prayer.id) ? "heart.fill" : "heart")
                }
            }
            ToolbarItem(placement: .topBarTrailing) {
                ShareLink(item: "\(prayer.title)\n\n\(prayer.text)") {
                    Label("Share prayer", systemImage: "square.and.arrow.up")
                }
            }
        }
    }
}

enum MysterySet: String, CaseIterable, Identifiable {
    case joyful = "Joyful", luminous = "Luminous", sorrowful = "Sorrowful", glorious = "Glorious"
    var id: String { rawValue }
    static var today: Self {
        switch Calendar.current.component(.weekday, from: Date()) {
        case 2, 7: return .joyful
        case 3, 6: return .sorrowful
        case 5: return .luminous
        default: return .glorious
        }
    }
    var mysteries: [(String, String)] {
        switch self {
        case .joyful: return [("The Annunciation", "Luke 1:26–38"),("The Visitation","Luke 1:39–56"),("The Nativity","Luke 2:1–20"),("The Presentation","Luke 2:22–35"),("Finding Jesus in the Temple","Luke 2:41–52")]
        case .luminous: return [("The Baptism of Jesus","Matthew 3:13–17"),("The Wedding at Cana","John 2:1–12"),("Proclamation of the Kingdom","Mark 1:14–15"),("The Transfiguration","Luke 9:28–36"),("Institution of the Eucharist","Matthew 26:26–29")]
        case .sorrowful: return [("The Agony in the Garden","Luke 22:39–46"),("The Scourging at the Pillar","John 19:1"),("The Crowning with Thorns","John 19:2–3"),("Carrying the Cross","John 19:16–17"),("The Crucifixion","Luke 23:33–46")]
        case .glorious: return [("The Resurrection","Matthew 28:1–10"),("The Ascension","Acts 1:6–11"),("The Descent of the Holy Spirit","Acts 2:1–13"),("The Assumption of Mary","CCC 966"),("The Coronation of Mary","Revelation 12:1 (traditional Marian image)")]
        }
    }
}
struct RosaryStep {
    let title: String
    let context: String
    let prayerID: String
    let bead: Int?
}
struct RosaryView: View {
    @EnvironmentObject private var store: StudyStore
    @State private var mysteries = MysterySet.today
    @State private var active = false
    @State private var index = 0
    @State private var complete = false
    @State private var confirmRestart = false
    private var steps: [RosaryStep] {
        var result = [RosaryStep(title: "Sign of the Cross", context: "Begin", prayerID: "cross", bead: nil),
                      RosaryStep(title: "Apostles’ Creed", context: "Opening", prayerID: "apostles", bead: nil),
                      RosaryStep(title: "Our Father", context: "Opening", prayerID: "father", bead: nil)]
        for i in 1...3 { result.append(RosaryStep(title: "Hail Mary", context: "Faith, hope and charity · \(i) of 3", prayerID: "hail", bead: nil)) }
        result.append(RosaryStep(title: "Glory Be", context: "Opening", prayerID: "glory", bead: nil))
        for (number, mystery) in mysteries.mysteries.enumerated() {
            let context = "Mystery \(number + 1): \(mystery.0) · \(mystery.1)"
            result.append(RosaryStep(title: "Our Father", context: context, prayerID: "father", bead: nil))
            for bead in 1...10 {
                result.append(RosaryStep(title: "Hail Mary", context: context, prayerID: "hail", bead: bead))
            }
            result.append(RosaryStep(title: "Glory Be", context: context, prayerID: "glory", bead: nil))
        }
        result.append(RosaryStep(title: "Hail, Holy Queen", context: "Closing", prayerID: "queen", bead: nil))
        result.append(RosaryStep(title: "Sign of the Cross", context: "Give thanks to God", prayerID: "cross", bead: nil))
        return result
    }
    var body: some View {
        Screen {
            if complete {
                Card {
                    Label("Rosary complete", systemImage: "checkmark.seal.fill").font(.title2).foregroundStyle(Theme.accent)
                    Text("Take a quiet moment to offer your intentions and give thanks to God.")
                    PrimaryButton(title: "Pray again") { active = false; complete = false; index = 0 }
                }
            } else if !active {
                Card {
                    SectionTitle(title: "Choose the mysteries", subtitle: "Today’s customary set is \(MysterySet.today.rawValue).")
                    Picker("Mysteries", selection: $mysteries) {
                        ForEach(MysterySet.allCases) { set in Text(set.rawValue).tag(set) }
                    }.pickerStyle(.menu)
                    ForEach(Array(mysteries.mysteries.enumerated()), id: \.offset) { i, mystery in
                        VStack(alignment: .leading, spacing: 3) {
                            Text("\(i + 1). \(mystery.0)").font(.headline)
                            Text(mystery.1).font(.subheadline).foregroundStyle(.secondary)
                        }
                    }
                    PrimaryButton(title: "Begin the Rosary", systemImage: "hands.sparkles") { index = 0; active = true }
                }
                Text("The guided sequence uses the traditional opening, five decades and closing prayers. Add your customary optional prayers when desired.").font(.footnote).foregroundStyle(.secondary)
            } else if index < steps.count {
                let step = steps[index]
                ProgressView(value: Double(index + 1), total: Double(steps.count)).tint(Theme.accent)
                Text(step.context).font(.subheadline.weight(.semibold)).foregroundStyle(Theme.accent)
                Card {
                    Text(step.title).font(.system(.largeTitle, design: .serif, weight: .semibold))
                    if let bead = step.bead {
                        HStack(spacing: 5) {
                            ForEach(1...10, id: \.self) { n in
                                Circle().fill(n <= bead ? Theme.accent : Color.secondary.opacity(0.2))
                                    .frame(maxWidth: 21, maxHeight: 21).aspectRatio(1, contentMode: .fit)
                            }
                            Spacer(minLength: 0)
                        }.accessibilityHidden(true)
                        Text("Bead \(bead) of 10").font(.subheadline)
                    }
                    Text(store.curriculum.prayers.first(where: { $0.id == step.prayerID })?.text ?? "")
                        .font(.system(.title3, design: .serif)).lineSpacing(7)
                        .fixedSize(horizontal: false, vertical: true)
                }
                HStack {
                    Button { index -= 1 } label: { Label("Back", systemImage: "chevron.left").frame(maxWidth: .infinity) }
                        .buttonStyle(.bordered).disabled(index == 0)
                    Button {
                        if index == steps.count - 1 { complete = true } else { index += 1 }
                    } label: {
                        Label(index == steps.count - 1 ? "Finish" : "Next prayer", systemImage: "chevron.right").frame(maxWidth: .infinity)
                    }.buttonStyle(.borderedProminent).tint(Theme.accent)
                }.controlSize(.large)
                Text("\(index + 1) of \(steps.count) prayers").font(.caption).foregroundStyle(.secondary)
            }
        }
        .navigationTitle("Guided Rosary")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if active && !complete {
                ToolbarItem(placement: .topBarTrailing) {
                    Button { confirmRestart = true } label: { Label("Restart", systemImage: "arrow.counterclockwise") }
                }
            }
        }
        .confirmationDialog("Start the Rosary again?", isPresented: $confirmRestart, titleVisibility: .visible) {
            Button("Restart", role: .destructive) { active = false; index = 0 }
            Button("Cancel", role: .cancel) {}
        }
    }
}

struct SaintsView: View {
    @EnvironmentObject private var store: StudyStore
    @State private var selection: String?
    @State private var preferredColumn: NavigationSplitViewColumn = .sidebar
    @State private var search = ""
    @State private var favoritesOnly = false
    private var filtered: [Saint] {
        store.curriculum.saints.filter {
            (!favoritesOnly || store.state.saintFavorites.contains($0.id)) &&
            (search.isEmpty || "\($0.name) \($0.focus) \($0.summary)".localizedCaseInsensitiveContains(search))
        }
    }

    var body: some View {
        NavigationSplitView(preferredCompactColumn: $preferredColumn) {
            List(selection: $selection) {
                Section {
                    if let saint = store.chosenSaint {
                        Button {
                            selection = saint.id
                            preferredColumn = .detail
                        } label: {
                            LibraryRow(icon: "star.fill", title: saint.name, subtitle: "Your selected saint")
                        }
                    }
                    Toggle("Favorites only", isOn: $favoritesOnly)
                }
                if filtered.isEmpty {
                    Section { ContentUnavailableView("No matching saints", systemImage: "person.crop.circle") }
                }
                Section("Saints") {
                    ForEach(filtered) { saint in
                        NavigationLink(value: saint.id) {
                            LibraryRow(icon: store.state.selectedSaint == saint.id ? "checkmark.seal.fill" :
                                       (store.state.saintFavorites.contains(saint.id) ? "heart.fill" : "person.crop.circle"),
                                       title: saint.name,
                                       subtitle: "\(saint.focus) · \(saint.feast)",
                                       completed: store.state.selectedSaint == saint.id)
                        }
                    }
                }
            }
            .navigationTitle("Saints")
            .navigationBarTitleDisplayMode(.inline)
            .searchable(text: $search, prompt: "Search saints or interests")
        } detail: {
            NavigationStack {
                if let id = selection, let saint = store.curriculum.saints.first(where: { $0.id == id }) {
                    SaintDetail(saint: saint).id(id)
                } else {
                    Screen {
                        Card {
                            SectionTitle(title: "Find a companion in faith")
                            Text("Explore witnesses to holiness whose lives speak to your own. Choose a profile from the list to learn about their witness, feast day and reflection.")
                                .foregroundStyle(.secondary)
                            Text("Ask your parish whether choosing a Confirmation name is part of its practice.")
                                .font(.footnote).foregroundStyle(.secondary)
                        }
                    }
                    .navigationTitle("Confirmation saints")
                    .navigationBarTitleDisplayMode(.inline)
                }
            }
        }
        .navigationSplitViewStyle(.balanced)
    }
}
struct SaintDetail: View {
    @EnvironmentObject private var store: StudyStore
    let saint: Saint
    var body: some View {
        Screen {
            VStack(alignment: .leading, spacing: 11) {
                Image(systemName: "person.crop.circle.badge.checkmark").font(.system(size: 55, weight: .light)).foregroundStyle(Theme.accent).accessibilityHidden(true)
                Text(saint.name).font(.system(.largeTitle, design: .serif, weight: .semibold))
                Text(saint.focus).font(.headline).foregroundStyle(.secondary)
                Label("Commemoration: \(saint.feast)", systemImage: "calendar").font(.subheadline).foregroundStyle(Theme.accent)
            }
            Card {
                SectionTitle(title: "Their witness")
                Text(saint.summary).font(.body)
            }
            Card {
                SectionTitle(title: "Consider and pray")
                Text(saint.reflection)
                Text("God, thank you for the example of \(saint.name). Help me learn from this witness and draw closer to Christ. Amen.").font(.system(.body, design: .serif)).foregroundStyle(.secondary)
            }
            PrimaryButton(title: store.state.selectedSaint == saint.id ? "Selected — clear choice" : "Choose as my saint", systemImage: store.state.selectedSaint == saint.id ? "checkmark.seal.fill" : "star") {
                store.state.selectedSaint = store.state.selectedSaint == saint.id ? nil : saint.id
            }
            Text("Saint names and feast observances vary by local calendar and parish custom. This is your personal choice, not parish approval.")
                .font(.footnote).foregroundStyle(.secondary)
        }
        .navigationTitle(saint.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button { store.toggleSaint(saint.id) } label: {
                    Label(store.state.saintFavorites.contains(saint.id) ? "Remove favorite" : "Add favorite",
                          systemImage: store.state.saintFavorites.contains(saint.id) ? "heart.fill" : "heart")
                }
            }
        }
    }
}
