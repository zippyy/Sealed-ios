import SwiftUI

/// These destinations are independent of the current display pose.
enum LearnDestination: Hashable {
    case lesson(String), flashcards, review, handbook
}

struct LearnView: View {
    @EnvironmentObject private var store: StudyStore
    @Binding var selection: LearnDestination?
    @Binding var preferredColumn: NavigationSplitViewColumn
    @State private var search = ""
    @State private var section = "All"
    private let sections = ["All", "Foundations", "Sacramental Life", "Confirmation", "Discipleship"]
    private var filtered: [Lesson] {
        store.curriculum.lessons.filter { lesson in
            (section == "All" || lesson.section == section) &&
            (search.isEmpty || [lesson.title, lesson.subtitle, lesson.section, lesson.ccc, lesson.paragraphs.joined(separator: " ")].joined(separator: " ").localizedCaseInsensitiveContains(search))
        }
    }
    var body: some View {
        // A single navigation tree collapses on the outer screen and expands
        // into two simultaneously usable columns on the inner display.
        NavigationSplitView(preferredCompactColumn: $preferredColumn) {
            List(selection: $selection) {
                Section {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Your course").font(.headline)
                        ProgressView(value: store.progress).tint(Theme.accent)
                        Text("\(store.completedCount) of \(store.curriculum.lessons.count) lessons complete")
                            .font(.caption).foregroundStyle(.secondary)
                    }.padding(.vertical, 6)
                    Picker("Section", selection: $section) {
                        ForEach(sections, id: \.self) { name in Text(name).tag(name) }
                    }.pickerStyle(.menu)
                }
                if filtered.isEmpty {
                    Section { ContentUnavailableView.search(text: search) }
                }
                ForEach(sections.filter { $0 != "All" }, id: \.self) { category in
                    let matches = filtered.filter { $0.section == category }
                    if !matches.isEmpty {
                        Section(category) {
                            ForEach(matches) { lesson in
                                NavigationLink(value: LearnDestination.lesson(lesson.id)) {
                                    LibraryRow(icon: store.state.completedLessons.contains(lesson.id) ? "checkmark.circle.fill" : icon(for: lesson.section),
                                               title: lesson.title, subtitle: "\(lesson.minutes) min · \(lesson.subtitle)",
                                               completed: store.state.completedLessons.contains(lesson.id))
                                }
                            }
                        }
                    }
                }
                if search.isEmpty {
                    Section("Study tools") {
                        NavigationLink(value: LearnDestination.flashcards) {
                            LibraryRow(icon: "rectangle.on.rectangle.angled", title: "Flashcards", subtitle: "Practice all concepts")
                        }
                        NavigationLink(value: LearnDestination.review) {
                            LibraryRow(icon: "checkmark.seal", title: "Full practice review", subtitle: bestDescription("final"))
                        }
                        NavigationLink(value: LearnDestination.handbook) {
                            LibraryRow(icon: "books.vertical", title: "Faith handbook", subtitle: "Quick reference")
                        }
                    }
                }
            }
            .navigationTitle("Learn")
            .navigationBarTitleDisplayMode(.inline)
            .searchable(text: $search, prompt: "Search lessons or teachings")
        } detail: {
            NavigationStack {
                detail
                    .id(selection)
            }
        }
        .navigationSplitViewStyle(.balanced)
    }

    @ViewBuilder private var detail: some View {
        switch selection {
        case .lesson(let id):
            if let lesson = store.curriculum.lessons.first(where: { $0.id == id }) {
                LessonView(lesson: lesson, onNext: { next in
                    selection = .lesson(next.id)
                    preferredColumn = .detail
                })
            } else { coursePlaceholder }
        case .flashcards:
            FlashcardsView(questions: store.curriculum.questions)
        case .review:
            QuizView(title: "Confirmation review", key: "final", questions: store.curriculum.questions)
        case .handbook:
            HandbookView()
        case nil:
            coursePlaceholder
        }
    }

    private var coursePlaceholder: some View {
        Screen {
            Card {
                Label("Study at your own pace", systemImage: "book.fill").font(.title2.weight(.semibold))
                    .foregroundStyle(Theme.accent)
                Text("Choose a lesson or a study tool from the course list. Your progress and personal reflections remain saved.")
                    .foregroundStyle(.secondary)
                if let next = store.nextLesson {
                    PrimaryButton(title: "Continue: \(next.title)", systemImage: "arrow.right") {
                        selection = .lesson(next.id)
                        preferredColumn = .detail
                    }
                }
            }
        }
        .navigationTitle("Your course")
        .navigationBarTitleDisplayMode(.inline)
    }
    private func bestDescription(_ key: String) -> String {
        if let best = store.state.quizResults[key] { return "Best: \(best.correct)/\(best.total) · Retake anytime" }
        return "48 questions · Learn from every answer"
    }
    private func icon(for category: String) -> String {
        switch category {
        case "Foundations": return "book"
        case "Sacramental Life": return "drop"
        case "Confirmation": return "flame"
        default: return "heart"
        }
    }
}

struct LessonView: View {
    @EnvironmentObject private var store: StudyStore
    let lesson: Lesson
    var onNext: ((Lesson) -> Void)? = nil
    @ScaledMetric(relativeTo: .body) private var paragraphSize = 18.0
    private var reflection: Binding<String> {
        Binding(get: { store.state.reflections[lesson.id, default: ""] }, set: { store.state.reflections[lesson.id] = $0 })
    }
    var body: some View {
        Screen {
            VStack(alignment: .leading, spacing: 10) {
                Text(lesson.section.uppercased()).font(.caption.weight(.semibold)).tracking(1).foregroundStyle(Theme.accent)
                Text(lesson.title).font(.system(.largeTitle, design: .serif, weight: .semibold))
                    .accessibilityAddTraits(.isHeader)
                Text(lesson.subtitle).font(.title3).foregroundStyle(.secondary)
                Label("\(lesson.minutes) minute study", systemImage: "clock").font(.subheadline).foregroundStyle(.secondary)
            }.frame(maxWidth: 760, alignment: .leading)
            Card {
                Label("Read and reflect", systemImage: "book").font(.headline).foregroundStyle(Theme.accent)
                Text(lesson.scripture).font(.body.weight(.medium))
                Text(lesson.ccc).font(.subheadline).foregroundStyle(.secondary)
                if let bible = URL(string: "https://bible.usccb.org/bible") {
                    Link("Open the USCCB Bible", destination: bible).font(.subheadline)
                }
            }
            VStack(alignment: .leading, spacing: 19) {
                ForEach(Array(lesson.paragraphs.enumerated()), id: \.offset) { _, paragraph in
                    Text(paragraph).font(.system(size: paragraphSize, design: .serif)).lineSpacing(6)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .frame(maxWidth: 760, alignment: .leading)
            Card {
                SectionTitle(title: "Remember")
                ForEach(lesson.keyPoints, id: \.self) { point in
                    HStack(alignment: .top, spacing: 9) {
                        Image(systemName: "checkmark.circle").foregroundStyle(Theme.accent).accessibilityHidden(true)
                        Text(point).fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
            Card {
                SectionTitle(title: "Personal reflection")
                Text(lesson.reflection).font(.body)
                TextEditor(text: reflection)
                    .frame(minHeight: 125)
                    .scrollContentBackground(.hidden)
                    .padding(6).background(Theme.paper, in: RoundedRectangle(cornerRadius: 10))
                    .accessibilityLabel("Private reflection for \(lesson.title)")
                Text("Saved on this device as you type.").font(.caption).foregroundStyle(.secondary)
            }
            Card {
                SectionTitle(title: "Put it into practice")
                Text(lesson.practice)
            }
            Card {
                SectionTitle(title: "Check your understanding")
                if let best = store.state.quizResults[lesson.id] {
                    Text("Best score: \(best.correct) of \(best.total)").font(.subheadline).foregroundStyle(.secondary)
                } else { Text("Three questions with explanations. Retake anytime.").font(.subheadline).foregroundStyle(.secondary) }
                NavigationLink { QuizView(title: lesson.title, key: lesson.id, questions: lesson.questions) } label: {
                    Text("Start review").fontWeight(.semibold).frame(maxWidth: .infinity)
                }.buttonStyle(.borderedProminent).tint(Theme.accent).controlSize(.large)
            }
            let done = store.state.completedLessons.contains(lesson.id)
            PrimaryButton(title: done ? "Completed — mark unread" : "Mark lesson complete", systemImage: done ? "checkmark.circle.fill" : "checkmark.circle") {
                store.toggleLesson(lesson.id)
            }
            if let index = store.curriculum.lessons.firstIndex(where: { $0.id == lesson.id }),
               index + 1 < store.curriculum.lessons.count {
                let next = store.curriculum.lessons[index + 1]
                if let onNext {
                    Button { onNext(next) } label: {
                        ActionRow(icon: "arrow.right", title: "Next: \(next.title)", subtitle: next.subtitle)
                            .padding(16).background(Theme.panel, in: RoundedRectangle(cornerRadius: 18))
                    }.buttonStyle(.plain)
                } else {
                    NavigationLink { LessonView(lesson: next) } label: {
                        ActionRow(icon: "arrow.right", title: "Next: \(next.title)", subtitle: next.subtitle)
                            .padding(16).background(Theme.panel, in: RoundedRectangle(cornerRadius: 18))
                    }.buttonStyle(.plain)
                }
            }
        }
        .navigationTitle(lesson.title)
        .navigationBarTitleDisplayMode(.inline)
        .scrollDismissesKeyboard(.interactively)
    }
}

struct QuizView: View {
    @EnvironmentObject private var store: StudyStore
    let title: String
    let key: String
    let questions: [Question]
    @State private var deck: [Question] = []
    @State private var index = 0
    @State private var answer: Int? = nil
    @State private var correct = 0
    @State private var missed: [Question] = []
    @State private var finished = false
    var body: some View {
        Screen {
            if deck.isEmpty {
                ContentUnavailableView("No questions", systemImage: "questionmark.circle")
            } else if finished {
                Card {
                    Image(systemName: correct == deck.count ? "checkmark.seal.fill" : "book.circle")
                        .font(.system(size: 54)).foregroundStyle(Theme.accent)
                        .accessibilityHidden(true)
                    Text("Review complete").font(.title.weight(.semibold))
                    Text("\(correct) / \(deck.count)").font(.system(.largeTitle, design: .rounded, weight: .bold))
                        .accessibilityLabel("\(correct) correct out of \(deck.count)")
                    ProgressView(value: Double(correct), total: Double(deck.count)).tint(Theme.accent)
                    Text(missed.isEmpty ? "Well done! Continue practicing in daily life." : "Keep learning. Review the explanations below and try again whenever you're ready.")
                        .foregroundStyle(.secondary)
                    PrimaryButton(title: "Retake review", systemImage: "arrow.clockwise") { reset() }
                }
                if !missed.isEmpty {
                    SectionTitle(title: "Revisit these questions")
                    ForEach(missed) { question in
                        Card {
                            Text(question.question).font(.headline)
                            Label(question.choices[question.correct], systemImage: "checkmark.circle.fill").foregroundStyle(.green)
                            Text(question.explanation).font(.subheadline)
                        }
                    }
                }
                Text("Practice scores help you study; they do not determine sacramental readiness.").font(.footnote).foregroundStyle(.secondary)
            } else if index < deck.count {
                let question = deck[index]
                HStack {
                    Text("Question \(index + 1) of \(deck.count)").font(.subheadline.weight(.medium))
                    Spacer()
                    Text("\(correct) correct").font(.subheadline).foregroundStyle(.secondary)
                }
                ProgressView(value: Double(index + (answer == nil ? 0 : 1)), total: Double(deck.count)).tint(Theme.accent)
                Card {
                    Text(question.question).font(.system(.title2, design: .serif, weight: .semibold))
                        .accessibilityAddTraits(.isHeader)
                    ForEach(Array(question.choices.enumerated()), id: \.offset) { choiceIndex, choice in
                        Button {
                            guard answer == nil else { return }
                            answer = choiceIndex
                            if choiceIndex == question.correct { correct += 1 } else { missed.append(question) }
                        } label: {
                            HStack(alignment: .top, spacing: 12) {
                                Image(systemName: choiceIcon(choiceIndex, question: question))
                                    .foregroundStyle(choiceColor(choiceIndex, question: question))
                                    .accessibilityHidden(true)
                                Text(choice).foregroundStyle(.primary).fixedSize(horizontal: false, vertical: true)
                                Spacer(minLength: 0)
                            }
                            .padding(14).frame(maxWidth: .infinity, alignment: .leading)
                            .background(Theme.paper, in: RoundedRectangle(cornerRadius: 14))
                            .overlay(RoundedRectangle(cornerRadius: 14).strokeBorder(choiceColor(choiceIndex, question: question).opacity(answer == nil ? 0.15 : 0.75), lineWidth: 1))
                        }
                        .buttonStyle(.plain)
                        .disabled(answer != nil)
                        .accessibilityAddTraits(answer == choiceIndex ? .isSelected : [])
                    }
                }
                if let answer {
                    Card {
                        Label(answer == question.correct ? "Correct" : "Let's review", systemImage: answer == question.correct ? "checkmark.circle.fill" : "lightbulb.fill")
                            .font(.headline).foregroundStyle(answer == question.correct ? .green : Theme.accent)
                        Text(question.explanation)
                        PrimaryButton(title: index == deck.count - 1 ? "See results" : "Next question", systemImage: "arrow.right") {
                            if index == deck.count - 1 {
                                finished = true
                                store.recordQuiz(key, correct: correct, total: deck.count)
                            } else { index += 1; self.answer = nil }
                        }
                    }
                }
            }
        }
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { if deck.isEmpty && !questions.isEmpty { reset() } }
    }
    private func reset() {
        deck = questions.shuffled()
        index = 0
        answer = nil
        correct = 0
        missed = []
        finished = false
    }
    private func choiceIcon(_ i: Int, question: Question) -> String {
        guard let answer else { return "circle" }
        if i == question.correct { return "checkmark.circle.fill" }
        if i == answer { return "xmark.circle.fill" }
        return "circle"
    }
    private func choiceColor(_ i: Int, question: Question) -> Color {
        guard let answer else { return .secondary }
        if i == question.correct { return .green }
        if i == answer { return .red }
        return .secondary
    }
}

struct FlashcardsView: View {
    let questions: [Question]
    @State private var deck: [Question] = []
    @State private var index = 0
    @State private var revealed = false
    var body: some View {
        Screen {
            if deck.isEmpty {
                ContentUnavailableView("No flashcards", systemImage: "rectangle.on.rectangle")
            } else {
                HStack {
                    Text("Card \(index + 1) of \(deck.count)").font(.headline)
                    Spacer()
                    Button { deck.shuffle(); index = 0; revealed = false } label: {
                        Label("Shuffle", systemImage: "shuffle").font(.subheadline)
                    }
                }
                ProgressView(value: Double(index + 1), total: Double(deck.count)).tint(Theme.accent)
                let question = deck[index]
                Button {
                    revealed.toggle()
                } label: {
                    VStack(alignment: .leading, spacing: 18) {
                        Label(revealed ? "ANSWER" : "RECALL", systemImage: revealed ? "checkmark.circle" : "brain.head.profile")
                            .font(.caption.weight(.semibold)).tracking(1)
                        Text(revealed ? question.choices[question.correct] : question.question)
                            .font(.system(.title, design: .serif, weight: .semibold))
                            .fixedSize(horizontal: false, vertical: true)
                        if revealed { Text(question.explanation).foregroundStyle(.white.opacity(0.86)).fixedSize(horizontal: false, vertical: true) }
                        Spacer(minLength: 10)
                        Text(revealed ? "Tap to see question" : "Tap to reveal answer").font(.subheadline).foregroundStyle(Theme.gold)
                    }
                    .padding(25)
                    .frame(minHeight: 250, alignment: .leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .foregroundStyle(.white)
                    .background(LinearGradient(colors: [Theme.dark, Theme.slate], startPoint: .topLeading, endPoint: .bottomTrailing), in: RoundedRectangle(cornerRadius: 26))
                }.buttonStyle(.plain)
                HStack {
                    Button { index -= 1; revealed = false } label: { Label("Previous", systemImage: "chevron.left").frame(maxWidth: .infinity) }
                        .buttonStyle(.bordered).disabled(index == 0)
                    Button { index = (index + 1) % deck.count; revealed = false } label: { Label(index == deck.count - 1 ? "Restart" : "Next", systemImage: "chevron.right").frame(maxWidth: .infinity) }
                        .buttonStyle(.borderedProminent).tint(Theme.accent)
                }.controlSize(.large)
            }
        }
        .navigationTitle("Flashcards")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { if deck.isEmpty { deck = questions.shuffled() } }
    }
}

struct HandbookView: View {
    @EnvironmentObject private var store: StudyStore
    var body: some View {
        Screen {
            Card {
                SectionTitle(title: "Seven gifts of the Holy Spirit", subtitle: "CCC 1831 · Isaiah 11:1–3")
                rows(store.curriculum.gifts)
            }
            Card {
                SectionTitle(title: "Twelve fruits of the Spirit", subtitle: "CCC 1832 · Galatians 5:22–23")
                rows(store.curriculum.fruits)
            }
            Card {
                SectionTitle(title: "Ten Commandments", subtitle: "Study paraphrases · CCC 2052–2557")
                ForEach(store.curriculum.commandments) { item in
                    HStack(alignment: .top, spacing: 12) {
                        Text(item.title).font(.headline).foregroundStyle(Theme.accent).frame(width: 24)
                        Text(item.detail)
                    }
                    if item.id != store.curriculum.commandments.last?.id { Divider() }
                }
            }
            Card {
                SectionTitle(title: "The virtues")
                Text("Theological: Faith, Hope, Charity.").font(.headline)
                Text("Cardinal: Prudence, Justice, Fortitude, Temperance.")
                Text("Virtues are stable dispositions to do good, shaped and strengthened by God's grace.").foregroundStyle(.secondary)
            }
            Card {
                SectionTitle(title: "The corporal works of mercy")
                Text("Feed the hungry; give drink to the thirsty; clothe the naked; shelter those without a home; visit the sick; visit prisoners; bury the dead.")
                SectionTitle(title: "The spiritual works of mercy")
                Text("Teach the uninformed; counsel the doubtful; admonish sinners; patiently bear wrongs; forgive offenses; comfort the afflicted; pray for the living and the dead.")
            }
        }
        .navigationTitle("Faith handbook")
        .navigationBarTitleDisplayMode(.inline)
    }
    @ViewBuilder private func rows(_ items: [ReferenceItem]) -> some View {
        ForEach(items) { item in
            VStack(alignment: .leading, spacing: 4) {
                Text(item.title).font(.headline)
                Text(item.detail).font(.subheadline).foregroundStyle(.secondary)
            }
            if item.id != items.last?.id { Divider() }
        }
    }
}
