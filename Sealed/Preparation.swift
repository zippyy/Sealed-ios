import SwiftUI

struct PrepareView: View {
    @EnvironmentObject private var store: StudyStore
    let onBrowseSaints: () -> Void
    private var dateBinding: Binding<Date> {
        Binding(get: { store.state.confirmationDate ?? Date() }, set: { store.state.confirmationDate = $0 })
    }
    var body: some View {
        AdaptivePanels {
            Card {
                SectionTitle(title: "My sacramental path")
                Picker("Sacramental background", selection: $store.state.path) {
                    ForEach(JourneyPath.allCases) { path in Text(path.rawValue).tag(path) }
                }.pickerStyle(.menu)
                Text(store.state.path.guidance).font(.subheadline).foregroundStyle(.secondary)
                Divider()
                TextField("Parish or church name", text: $store.state.parish)
                    .textContentType(.organizationName).textFieldStyle(.roundedBorder)
                    .accessibilityLabel("Parish or church name")
                Toggle("I have a Confirmation date", isOn: Binding(
                    get: { store.state.confirmationDate != nil },
                    set: { store.state.confirmationDate = $0 ? Date() : nil }
                ))
                if store.state.confirmationDate != nil {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Confirmation date").font(.subheadline.weight(.medium))
                        DatePicker("Confirmation date", selection: dateBinding, displayedComponents: .date).labelsHidden()
                    }
                    if let date = store.state.confirmationDate {
                        let days = Calendar.current.dateComponents([.day], from: Calendar.current.startOfDay(for: Date()), to: Calendar.current.startOfDay(for: date)).day ?? 0
                        if days >= 0 {
                            Label(days == 0 ? "Confirmation day" : "\(days) days to go", systemImage: "calendar.circle")
                                .font(.headline).foregroundStyle(Theme.accent)
                        } else {
                            Text("Your recorded date has passed. Continue your life of faith.").font(.subheadline).foregroundStyle(.secondary)
                        }
                    }
                }
            }
            Card {
                SectionTitle(title: "Sponsor & saint")
                TextField("Sponsor’s name", text: $store.state.sponsor)
                    .textContentType(.name).textFieldStyle(.roundedBorder)
                    .accessibilityLabel("Sponsor name")
                NavigationLink { SponsorGuideView() } label: {
                    ActionRow(icon: "person.2", title: "Sponsor guide", subtitle: "Eligibility and questions to discuss")
                }.buttonStyle(.plain)
                Divider()
                Button(action: onBrowseSaints) {
                    ActionRow(icon: "person.crop.circle", title: store.chosenSaint?.name ?? "Explore Confirmation saints", subtitle: store.chosenSaint == nil ? "Find an inspiring witness" : "Your selected saint")
                }.buttonStyle(.plain)
            }
        } secondary: {
            Card {
                SectionTitle(title: "Preparation checklist", subtitle: "Personal planning, not a parish approval or religious requirement tracker.")
                ProgressView(value: Double(store.checkedCount), total: Double(max(1, store.curriculum.checklist.count))).tint(Theme.accent)
                Text("\(store.checkedCount) of \(store.curriculum.checklist.count) marked complete").font(.caption).foregroundStyle(.secondary)
                ForEach(store.curriculum.checklist) { item in
                    Button { store.toggleChecklist(item.id) } label: {
                        HStack(alignment: .top, spacing: 13) {
                            Image(systemName: store.state.checklist.contains(item.id) ? "checkmark.circle.fill" : "circle")
                                .font(.title2).foregroundStyle(store.state.checklist.contains(item.id) ? .green : .secondary)
                                .accessibilityHidden(true)
                            VStack(alignment: .leading, spacing: 4) {
                                Text(item.title).font(.headline).foregroundStyle(.primary)
                                Text(item.detail).font(.subheadline).foregroundStyle(.secondary)
                            }
                            Spacer(minLength: 0)
                        }
                        .padding(.vertical, 4)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(item.title + ", " + item.detail)
                    .accessibilityValue(store.state.checklist.contains(item.id) ? "Complete" : "Not complete")
                    .accessibilityHint("Double tap to change completion")
                    if item.id != store.curriculum.checklist.last?.id { Divider() }
                }
            }
            SectionTitle(title: "Before the celebration")
            Card {
                NavigationLink { RiteGuideView() } label: {
                    ActionRow(icon: "flame.fill", title: "What to expect at Confirmation", subtitle: "Understand the signs and responses")
                }.buttonStyle(.plain)
                if let confession = store.curriculum.prayers.first(where: { $0.id == "steps" }) {
                    Divider()
                    NavigationLink { PrayerDetail(prayer: confession) } label: {
                        ActionRow(icon: "heart.text.square", title: "Prepare for confession", subtitle: "A gentle, step-by-step guide")
                    }.buttonStyle(.plain)
                }
                if let examination = store.curriculum.prayers.first(where: { $0.id == "examen" }) {
                    Divider()
                    NavigationLink { PrayerDetail(prayer: examination) } label: {
                        ActionRow(icon: "list.bullet.clipboard", title: "Examination of conscience", subtitle: "Reflect honestly in prayer")
                    }.buttonStyle(.plain)
                }
            }
            Card {
                NavigationLink { JournalView() } label: {
                    ActionRow(icon: "square.and.pencil", title: "Private journal", subtitle: "\(store.state.journal.count) entries · Saved locally")
                }.buttonStyle(.plain)
                Divider()
                NavigationLink { SettingsView() } label: {
                    ActionRow(icon: "gearshape", title: "Settings & references", subtitle: "Prayer reminder, sources and privacy")
                }.buttonStyle(.plain)
            }
        }.navigationTitle("Prepare")
            .scrollDismissesKeyboard(.interactively)
    }
}
struct SponsorGuideView: View {
    var body: some View {
        Screen {
            Card {
                SectionTitle(title: "Choose a sponsor")
                Text("A sponsor is someone who will walk with you in faith before and after the sacrament. If possible, consider an eligible baptismal godparent.")
                Text("Usual Latin Church eligibility").font(.headline)
                ForEach([
                    "A Catholic who has received Confirmation and the Eucharist.",
                    "At least 16 years old, unless a permitted age exception applies.",
                    "Able and willing to live the faith appropriately for the role.",
                    "Not bound by an applicable canonical penalty.",
                    "Not the candidate’s father or mother."
                ], id: \.self) { item in
                    Label(item, systemImage: "checkmark.circle").foregroundStyle(.primary)
                }
                Text("Your parish verifies eligibility and any local paperwork. See canons 874 and 892–893.").font(.footnote).foregroundStyle(.secondary)
            }
            Card {
                SectionTitle(title: "Conversation starters")
                ForEach([
                    "What has helped your faith grow throughout adult life?",
                    "How do you pray when life is stressful or busy?",
                    "What role do Mass and Reconciliation play in your life?",
                    "How can we pray for one another during this preparation?",
                    "What will help me continue in the faith after Confirmation?"
                ], id: \.self) { item in
                    Text(item)
                    if !item.hasPrefix("What will") { Divider() }
                }
            }
            Card {
                SectionTitle(title: "Discuss with the parish")
                Text("Ask about any sponsor forms, confirmation of sacramental standing, meetings, rehearsal, seating, and participation during the celebration. Your sponsor can help you work through the questions you still have.")
            }
        }.navigationTitle("Sponsor guide")
            .navigationBarTitleDisplayMode(.inline)
    }
}
struct RiteGuideView: View {
    var body: some View {
        Screen {
            Card {
                SectionTitle(title: "Before the rite")
                Text("The parish will confirm your readiness, sacramental history, and practical details. A baptized Catholic should prepare through prayer and, as appropriate, the sacrament of Reconciliation. Arrive in time for the instructions, and bring your sponsor if your parish requires their presence.")
            }
            Card {
                SectionTitle(title: "During Confirmation")
                Group {
                    Text("1. Renewal of baptismal promises").font(.headline)
                    Text("The celebration generally includes a profession of faith and renunciation of sin. Ask your parish for the approved wording and responses.")
                    Divider()
                    Text("2. Prayer and laying on of hands").font(.headline)
                    Text("The minister prays for the outpouring of the Holy Spirit and the Spirit’s gifts.")
                    Divider()
                    Text("3. Anointing with sacred chrism").font(.headline)
                    Text("The minister anoints the forehead with consecrated chrism and speaks the prescribed sacramental words. The sponsor may accompany you according to local instructions.")
                    Divider()
                    Text("4. Peace and thanksgiving").font(.headline)
                    Text("The rite includes an exchange of peace. Remain attentive to the celebration and follow your parish’s instructions.")
                }
                Text("This is an original overview of the Latin Church's usual celebration, not a ritual script or substitute for its approved liturgical book.").font(.footnote).foregroundStyle(.secondary)
            }
            Card {
                SectionTitle(title: "After Confirmation")
                Text("You are called to live as a witness to Christ. Stay connected to your parish, sponsor, prayer, sacraments and service. Continue asking questions and growing in the faith.")
            }
        }.navigationTitle("The celebration")
            .navigationBarTitleDisplayMode(.inline)
    }
}
struct JournalView: View {
    @EnvironmentObject private var store: StudyStore
    @State private var editingEntry: JournalEntry?
    @State private var newEntry = false
    private var reflectionEntries: [(Lesson, String)] {
        store.curriculum.lessons.compactMap { lesson in
            guard let text = store.state.reflections[lesson.id], !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return nil }
            return (lesson, text)
        }
    }
    private var export: String {
        let date = Date().formatted(date: .abbreviated, time: .omitted)
        let entries = store.state.journal.sorted { $0.date < $1.date }.map {
            "\($0.title) — \($0.date.formatted(date: .abbreviated, time: .omitted))\n\($0.text)"
        }
        let reflections = reflectionEntries.map { "Lesson reflection: \($0.0.title)\n\($0.1)" }
        return (["Sealed — personal reflections\nExported \(date)"] + entries + reflections).joined(separator: "\n\n---\n\n")
    }
    var body: some View {
        Screen {
            Text("Use this space for prayers, questions for your sponsor, and reflections on the journey. Your entries are stored in the app on your device.").font(.subheadline).foregroundStyle(.secondary)
            PrimaryButton(title: "New journal entry", systemImage: "plus") { newEntry = true }
            if store.state.journal.isEmpty {
                Card {
                    SectionTitle(title: "Begin a reflection")
                    Text("Why do I want to receive Confirmation? What do I hope will change in my relationship with God?")
                        .font(.system(.body, design: .serif)).foregroundStyle(.secondary)
                }
            } else {
                ForEach(store.state.journal.sorted(by: { $0.date > $1.date })) { entry in
                    Button { editingEntry = entry } label: {
                        Card {
                            Text(entry.title).font(.headline).foregroundStyle(.primary)
                            Text(entry.date.formatted(date: .abbreviated, time: .omitted)).font(.caption).foregroundStyle(.secondary)
                            Text(entry.text).lineLimit(3).foregroundStyle(.primary)
                        }
                    }.buttonStyle(.plain)
                }
            }
            if !reflectionEntries.isEmpty {
                SectionTitle(title: "Lesson reflections")
                ForEach(Array(reflectionEntries.enumerated()), id: \.offset) { _, pair in
                    NavigationLink { LessonView(lesson: pair.0) } label: {
                        Card {
                            Text(pair.0.title).font(.headline).foregroundStyle(.primary)
                            Text(pair.1).lineLimit(4).foregroundStyle(.secondary)
                        }
                    }.buttonStyle(.plain)
                }
            }
        }
        .navigationTitle("Journal")
        .toolbar {
            if !store.state.journal.isEmpty || !reflectionEntries.isEmpty {
                ToolbarItem(placement: .topBarTrailing) {
                    ShareLink(item: export) { Label("Export journal", systemImage: "square.and.arrow.up") }
                }
            }
        }
        .sheet(isPresented: $newEntry) { NavigationStack { JournalEditor(entry: JournalEntry(title: "", text: ""), existing: false) } }
        .sheet(item: $editingEntry) { entry in NavigationStack { JournalEditor(entry: entry, existing: true) } }
    }
}
struct JournalEditor: View {
    @EnvironmentObject private var store: StudyStore
    @Environment(\.dismiss) private var dismiss
    @State var entry: JournalEntry
    let existing: Bool
    @State private var confirmDelete = false
    private var valid: Bool { !entry.title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && !entry.text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
    var body: some View {
        Form {
            Section("Title") { TextField("What is on your heart?", text: $entry.title) }
            Section("Reflection") { TextEditor(text: $entry.text).frame(minHeight: 240).accessibilityLabel("Journal entry text") }
            if existing {
                Section { Button("Delete entry", role: .destructive) { confirmDelete = true } }
            }
        }
        .navigationTitle(existing ? "Edit reflection" : "New reflection")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) { Button { dismiss() } label: { Label("Cancel", systemImage: "xmark") } }
            ToolbarItem(placement: .confirmationAction) {
                Button("Save") {
                    if let index = store.state.journal.firstIndex(where: { $0.id == entry.id }) {
                        store.state.journal[index] = entry
                    } else { store.state.journal.append(entry) }
                    dismiss()
                }.fontWeight(.semibold).disabled(!valid)
            }
        }
        .confirmationDialog("Delete this journal entry?", isPresented: $confirmDelete, titleVisibility: .visible) {
            Button("Delete", role: .destructive) { store.state.journal.removeAll { $0.id == entry.id }; dismiss() }
            Button("Cancel", role: .cancel) {}
        }
    }
}
struct SettingsView: View {
    @EnvironmentObject private var store: StudyStore
    @State private var reminderTime = Date()
    @State private var permissionMessage = false
    @State private var scheduling = false
    var body: some View {
        Screen {
            Card {
                SectionTitle(title: "Daily prayer reminder")
                Text("Optional local notification. You choose the time.").foregroundStyle(.secondary).font(.subheadline)
                DatePicker("Reminder time", selection: $reminderTime, displayedComponents: .hourAndMinute)
                PrimaryButton(title: store.state.reminderEnabled ? "Save reminder time" : "Enable daily reminder", systemImage: "bell") {
                    let components = Calendar.current.dateComponents([.hour, .minute], from: reminderTime)
                    scheduling = true
                    Task {
                        let accepted = await store.requestReminder(hour: components.hour ?? 19, minute: components.minute ?? 0)
                        scheduling = false
                        permissionMessage = !accepted
                    }
                }.disabled(scheduling)
                if store.state.reminderEnabled {
                    Button("Turn off reminder", role: .destructive) { store.disableReminder() }.font(.subheadline)
                }
            }
            Card {
                SectionTitle(title: "About Sealed")
                Text("An independent Catholic adult Confirmation study companion. All reading lessons, quizzes, prayers, progress and reflection tools work offline. The lessons are original summaries, with traditional prayers and study references.")
                Text("This app is not an official parish or diocesan program. The priest or formation director determines the appropriate preparation and readiness for receiving the sacraments.").font(.subheadline).foregroundStyle(.secondary)
            }
            Card {
                SectionTitle(title: "Privacy")
                Text("No account, advertising, analytics, or app server. Your progress and personal reflections are stored locally in the app container. iOS device backups may include this data. Reference links open external websites only when tapped. You can manually share your journal from its toolbar.")
                    .font(.subheadline)
            }
            Card {
                SectionTitle(title: "Church references")
                ForEach(store.curriculum.sources) { source in
                    if let url = URL(string: source.url) {
                        Link(destination: url) {
                            ActionRow(icon: "link", title: source.title, subtitle: source.detail)
                        }.buttonStyle(.plain)
                    }
                    if source.id != store.curriculum.sources.last?.id { Divider() }
                }
            }
            Text("Sealed · Version 1.1").font(.caption).foregroundStyle(.secondary)
        }
        .navigationTitle("Settings")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            reminderTime = Calendar.current.date(bySettingHour: store.state.reminderHour, minute: store.state.reminderMinute, second: 0, of: Date()) ?? Date()
        }
        .alert("Reminder not enabled", isPresented: $permissionMessage) {
            Button("OK", role: .cancel) {}
        } message: { Text("Check whether notifications are allowed for Sealed in iOS Settings, then try again.") }
    }
}
