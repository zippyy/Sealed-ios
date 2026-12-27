import SwiftUI
import UIKit

@main
struct SealedApp: App {
    @StateObject private var store = StudyStore()
    var body: some Scene {
        WindowGroup {
            MainView()
                .environmentObject(store)
                .tint(Theme.accent)
        }
    }
}

enum Theme {
    static let accent = Color(uiColor: UIColor { traits in
        traits.userInterfaceStyle == .dark ? UIColor(red: 0.94, green: 0.62, blue: 0.53, alpha: 1) : UIColor(red: 0.55, green: 0.19, blue: 0.15, alpha: 1)
    })
    static let gold = Color(red: 0.83, green: 0.65, blue: 0.34)
    static let dark = Color(red: 0.20, green: 0.08, blue: 0.09)
    static let slate = Color(red: 0.37, green: 0.20, blue: 0.21)
    static let softGold = Color(red: 0.99, green: 0.92, blue: 0.80)
    static let paper = Color(uiColor: .systemGroupedBackground)
    static let panel = Color(uiColor: .secondarySystemGroupedBackground)
}
struct MainView: View {
    @EnvironmentObject private var store: StudyStore
    @State private var tab: MainTab = .journey
    enum MainTab: String {
        case journey, learn, prayer, saints, prepare
    }
    var body: some View {
        Group {
            if let error = store.loadError {
                ContentUnavailableView("Study library unavailable", systemImage: "book.closed", description: Text(error))
            } else {
                TabView(selection: $tab) {
                    NavigationStack { JourneyView(tab: $tab) }
                        .tabItem { Label("Journey", systemImage: "house.fill") }.tag(MainTab.journey)
                    NavigationStack { LearnView() }
                        .tabItem { Label("Learn", systemImage: "book.fill") }.tag(MainTab.learn)
                    NavigationStack { PrayerLibraryView() }
                        .tabItem { Label("Prayer", systemImage: "hands.sparkles.fill") }.tag(MainTab.prayer)
                    NavigationStack { SaintsView() }
                        .tabItem { Label("Saints", systemImage: "person.crop.circle") }.tag(MainTab.saints)
                    NavigationStack { PrepareView() }
                        .tabItem { Label("Prepare", systemImage: "checklist") }.tag(MainTab.prepare)
                }
            }
        }
        .alert("Local storage", isPresented: Binding(get: { store.storageMessage != nil }, set: { if !$0 { store.storageMessage = nil } })) {
            Button("OK", role: .cancel) { store.storageMessage = nil }
        } message: { Text(store.storageMessage ?? "") }
    }
}

struct Screen<Content: View>: View {
    @ViewBuilder var content: Content
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                content
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 16)
            .frame(maxWidth: 1050)
            .frame(maxWidth: .infinity)
        }
        .background(Theme.paper.ignoresSafeArea())
    }
}
struct Card<Content: View>: View {
    @ViewBuilder var content: Content
    var body: some View {
        VStack(alignment: .leading, spacing: 14) { content }
            .padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Theme.panel, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
    }
}
struct SectionTitle: View {
    let title: String
    var subtitle: String? = nil
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title).font(.title2.weight(.semibold))
            if let subtitle { Text(subtitle).font(.subheadline).foregroundStyle(.secondary) }
        }
        .accessibilityAddTraits(.isHeader)
    }
}
struct ActionRow: View {
    let icon: String
    let title: String
    let subtitle: String
    var completed: Bool = false
    var body: some View {
        HStack(alignment: .center, spacing: 13) {
            Image(systemName: completed ? "checkmark.circle.fill" : icon)
                .font(.title3.weight(.semibold))
                .foregroundStyle(completed ? .green : Theme.accent)
                .frame(width: 44, height: 44)
                .background(Theme.accent.opacity(0.075), in: RoundedRectangle(cornerRadius: 13))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 5) {
                Text(title).font(.body.weight(.semibold)).foregroundStyle(.primary)
                if !subtitle.isEmpty { Text(subtitle).font(.subheadline).foregroundStyle(.secondary) }
            }
            Spacer(minLength: 0)
            Image(systemName: "chevron.right").font(.caption.weight(.semibold)).foregroundStyle(.tertiary)
                .accessibilityHidden(true)
        }
        .contentShape(Rectangle())
    }
}
struct PrimaryButton: View {
    let title: String
    var systemImage: String? = nil
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            HStack {
                if let systemImage { Image(systemName: systemImage).accessibilityHidden(true) }
                Text(title).fontWeight(.semibold)
            }
            .padding(.vertical, 5)
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(.borderedProminent)
        .tint(Theme.accent)
        .controlSize(.large)
    }
}
struct CrossMark: View {
    var body: some View {
        GeometryReader { proxy in
            let w = proxy.size.width, h = proxy.size.height
            Path { p in
                p.move(to: CGPoint(x: w * 0.5, y: h * 0.06))
                p.addLine(to: CGPoint(x: w * 0.5, y: h * 0.93))
                p.move(to: CGPoint(x: w * 0.15, y: h * 0.34))
                p.addLine(to: CGPoint(x: w * 0.85, y: h * 0.34))
            }
            .stroke(Theme.gold, style: StrokeStyle(lineWidth: max(3, w * 0.055), lineCap: .round))
        }
        .accessibilityHidden(true)
    }
}

struct JourneyView: View {
    @EnvironmentObject private var store: StudyStore
    @Binding var tab: MainView.MainTab
    private var dailyPrayer: Prayer? {
        let library = store.curriculum.prayers.filter { $0.category == "Daily life" || $0.category == "Confirmation" || $0.category == "Essentials" }
        guard !library.isEmpty else { return nil }
        let day = Calendar.current.ordinality(of: .day, in: .year, for: Date()) ?? 1
        return library[(day - 1) % library.count]
    }
    var body: some View {
        Screen {
            ZStack(alignment: .trailing) {
                RoundedRectangle(cornerRadius: 27).fill(
                    LinearGradient(colors: [Theme.dark, Theme.slate], startPoint: .topLeading, endPoint: .bottomTrailing)
                )
                CrossMark().frame(width: 78, height: 112).padding(.trailing, 28).opacity(0.20)
                VStack(alignment: .leading, spacing: 12) {
                    Label("ADULT CONFIRMATION", systemImage: "flame.fill")
                        .font(.caption.weight(.semibold)).tracking(1.2).foregroundStyle(Theme.gold)
                    Text("Sealed").font(.system(size: 48, weight: .regular, design: .serif))
                        .foregroundStyle(.white).accessibilityAddTraits(.isHeader)
                    Text("Grow in faith. Receive the Spirit. Live as Christ’s witness.")
                        .font(.body).foregroundStyle(.white.opacity(0.84))
                        .fixedSize(horizontal: false, vertical: true)
                    ProgressView(value: store.progress).tint(Theme.gold)
                        .accessibilityLabel("Course progress")
                    Text("\(store.completedCount) of \(store.curriculum.lessons.count) lessons complete")
                        .font(.caption.weight(.medium)).foregroundStyle(.white.opacity(0.85))
                }
                .padding(24).frame(maxWidth: .infinity, alignment: .leading)
            }
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 285), spacing: 16)], spacing: 16) {
                Card {
                    SectionTitle(title: "Continue your journey")
                    if let lesson = store.nextLesson {
                        Text(lesson.section).font(.caption.weight(.semibold)).foregroundStyle(Theme.accent)
                        Text(lesson.title).font(.title3.weight(.semibold))
                        Text(lesson.subtitle).foregroundStyle(.secondary)
                        NavigationLink { LessonView(lesson: lesson) } label: {
                            Label("Continue lesson", systemImage: "arrow.right").frame(maxWidth: .infinity)
                        }.buttonStyle(.borderedProminent).tint(Theme.accent).controlSize(.large)
                    } else {
                        Text("You’ve read every lesson. Keep growing through prayer and review.")
                        Button("Review the course") { tab = .learn }.buttonStyle(.borderedProminent)
                    }
                }
                Card {
                    SectionTitle(title: "Your preparation")
                    Text("\(store.checkedCount) of \(store.curriculum.checklist.count) planning steps")
                        .font(.title3.weight(.semibold))
                    ProgressView(value: Double(store.checkedCount), total: Double(max(1, store.curriculum.checklist.count))).tint(Theme.accent)
                    if let date = store.state.confirmationDate {
                        Label(date.formatted(date: .abbreviated, time: .omitted), systemImage: "calendar").foregroundStyle(.secondary)
                    } else { Text("Set your Confirmation date and parish details when you know them.").font(.subheadline).foregroundStyle(.secondary) }
                    Button("Open preparation") { tab = .prepare }.buttonStyle(.bordered)
                }
            }
            if let prayer = dailyPrayer {
                SectionTitle(title: "A moment for prayer")
                NavigationLink { PrayerDetail(prayer: prayer) } label: {
                    Card { ActionRow(icon: "hands.sparkles", title: prayer.title, subtitle: "Pause and pray today") }
                }.buttonStyle(.plain)
            }
            SectionTitle(title: "Explore")
            Card {
                NavigationLink { FlashcardsView(questions: store.curriculum.questions) } label: {
                    ActionRow(icon: "rectangle.on.rectangle.angled", title: "Flashcards", subtitle: "Recall key Catholic teachings")
                }.buttonStyle(.plain)
                Divider()
                NavigationLink { QuizView(title: "Confirmation review", key: "final", questions: store.curriculum.questions) } label: {
                    ActionRow(icon: "checkmark.seal", title: "Practice review", subtitle: "48 questions with explanations")
                }.buttonStyle(.plain)
                Divider()
                NavigationLink { HandbookView() } label: {
                    ActionRow(icon: "book.closed", title: "Faith handbook", subtitle: "Gifts, fruits, commandments and virtues")
                }.buttonStyle(.plain)
            }
            Text("A companion to your parish’s formation, not a certification of readiness for the sacrament.")
                .font(.footnote).foregroundStyle(.secondary)
        }
        .navigationTitle("Your journey")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                NavigationLink { SettingsView() } label: { Image(systemName: "gearshape").accessibilityLabel("Settings") }
            }
        }
    }
}
