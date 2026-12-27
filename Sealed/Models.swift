import Foundation
import SwiftUI
import UserNotifications

struct Question: Codable, Identifiable, Hashable {
    let id: String
    let question: String
    let choices: [String]
    let correct: Int
    let explanation: String
}
struct Lesson: Codable, Identifiable, Hashable {
    let id: String
    let title: String
    let subtitle: String
    let section: String
    let minutes: Int
    let scripture: String
    let ccc: String
    let paragraphs: [String]
    let keyPoints: [String]
    let reflection: String
    let practice: String
    let questions: [Question]
}
struct Prayer: Codable, Identifiable, Hashable {
    let id: String
    let title: String
    let category: String
    let text: String
    let note: String
}
struct Saint: Codable, Identifiable, Hashable {
    let id: String
    let name: String
    let feast: String
    let focus: String
    let summary: String
    let reflection: String
}
struct ReferenceItem: Codable, Identifiable, Hashable {
    let id: String
    let title: String
    let detail: String
}
struct Source: Codable, Identifiable, Hashable {
    let id: String
    let title: String
    let detail: String
    let url: String
}
struct Curriculum: Codable {
    let lessons: [Lesson]
    let prayers: [Prayer]
    let saints: [Saint]
    let gifts: [ReferenceItem]
    let fruits: [ReferenceItem]
    let commandments: [ReferenceItem]
    let checklist: [ReferenceItem]
    let sources: [Source]
    var questions: [Question] { lessons.flatMap(\.questions) }
    static let empty = Curriculum(lessons: [], prayers: [], saints: [], gifts: [], fruits: [], commandments: [], checklist: [], sources: [])
    static func load() throws -> Curriculum {
        guard let url = Bundle.main.url(forResource: "curriculum", withExtension: "json") else {
            throw CocoaError(.fileNoSuchFile)
        }
        let content = try JSONDecoder().decode(Curriculum.self, from: Data(contentsOf: url))
        guard !content.lessons.isEmpty, !content.questions.isEmpty else { throw CocoaError(.fileReadCorruptFile) }
        return content
    }
}
enum JourneyPath: String, CaseIterable, Codable, Identifiable {
    case undecided = "I'm not sure yet"
    case catholic = "Baptized Catholic, not confirmed"
    case other = "Baptized in another Christian tradition"
    case unbaptized = "Not baptized"
    var id: String { rawValue }
    var guidance: String {
        switch self {
        case .undecided: return "Talk with a parish priest or initiation director about your sacramental history and the next step."
        case .catholic: return "Ask your parish about adult Confirmation preparation. If you have not received First Communion, mention that as well."
        case .other: return "Ask the parish about reception into full communion and the Order of Christian Initiation of Adults (OCIA). Bring information about your Baptism."
        case .unbaptized: return "Ask about OCIA, the process of becoming Christian and receiving the sacraments of initiation."
        }
    }
}
struct JournalEntry: Codable, Identifiable, Hashable {
    var id = UUID()
    var title: String
    var text: String
    var date = Date()
}
struct QuizRecord: Codable {
    var correct: Int
    var total: Int
    var percentage: Double { total > 0 ? Double(correct) / Double(total) : 0 }
}
struct StudyState: Codable {
    var completedLessons: Set<String> = []
    var quizResults: [String: QuizRecord] = [:]
    var prayerFavorites: Set<String> = []
    var saintFavorites: Set<String> = []
    var selectedSaint: String? = nil
    var checklist: Set<String> = []
    var reflections: [String: String] = [:]
    var journal: [JournalEntry] = []
    var path: JourneyPath = .undecided
    var parish: String = ""
    var sponsor: String = ""
    var confirmationDate: Date? = nil
    var reminderEnabled = false
    var reminderHour = 19
    var reminderMinute = 0
}
@MainActor final class StudyStore: ObservableObject {
    let curriculum: Curriculum
    let loadError: String?
    @Published var state: StudyState {
        didSet { save() }
    }
    @Published var storageMessage: String?
    private let fileURL: URL

    init() {
        let directory = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first ?? FileManager.default.temporaryDirectory
        let url = directory.appendingPathComponent("Sealed", isDirectory: true).appendingPathComponent("study.json")
        fileURL = url
        do {
            curriculum = try Curriculum.load()
            loadError = nil
        } catch {
            curriculum = .empty
            loadError = "The bundled study library could not be loaded. Please reinstall a complete build of Sealed."
        }
        var loadedState = StudyState()
        var warning: String?
        var disableSaving = false
        if FileManager.default.fileExists(atPath: url.path) {
            do {
                loadedState = try JSONDecoder().decode(StudyState.self, from: Data(contentsOf: url))
            } catch {
                // Preserve potentially valuable journal material rather than silently overwriting it.
                let backupURL = url.deletingPathExtension().appendingPathExtension("recovery-\(UUID().uuidString).json")
                do {
                    try FileManager.default.moveItem(at: url, to: backupURL)
                    warning = "The previous progress file could not be opened. A recovery copy was preserved locally."
                } catch {
                    warning = "The previous progress file could not be read or preserved. Saving is disabled until it can be recovered."
                    disableSaving = true
                }
            }
        }
        state = loadedState
        storageMessage = warning
        savingDisabled = disableSaving
    }
    private var savingDisabled = false
    private func save() {
        guard !savingDisabled else { return }
        do {
            try FileManager.default.createDirectory(at: fileURL.deletingLastPathComponent(), withIntermediateDirectories: true)
            let data = try JSONEncoder().encode(state)
            try data.write(to: fileURL, options: [.atomic, .completeFileProtectionUntilFirstUserAuthentication])
        } catch {
            storageMessage = "Your latest changes could not be saved. Check available device storage."
        }
    }
    var completedCount: Int { curriculum.lessons.filter { state.completedLessons.contains($0.id) }.count }
    var nextLesson: Lesson? { curriculum.lessons.first { !state.completedLessons.contains($0.id) } }
    var progress: Double { curriculum.lessons.isEmpty ? 0 : Double(completedCount) / Double(curriculum.lessons.count) }
    var checkedCount: Int { curriculum.checklist.filter { state.checklist.contains($0.id) }.count }
    var chosenSaint: Saint? { curriculum.saints.first { $0.id == state.selectedSaint } }
    func toggleLesson(_ id: String) {
        if state.completedLessons.contains(id) { state.completedLessons.remove(id) } else { state.completedLessons.insert(id) }
    }
    func toggleChecklist(_ id: String) {
        if state.checklist.contains(id) { state.checklist.remove(id) } else { state.checklist.insert(id) }
    }
    func togglePrayer(_ id: String) {
        if state.prayerFavorites.contains(id) { state.prayerFavorites.remove(id) } else { state.prayerFavorites.insert(id) }
    }
    func toggleSaint(_ id: String) {
        if state.saintFavorites.contains(id) { state.saintFavorites.remove(id) } else { state.saintFavorites.insert(id) }
    }
    func recordQuiz(_ key: String, correct: Int, total: Int) {
        let result = QuizRecord(correct: correct, total: total)
        if state.quizResults[key].map({ $0.percentage <= result.percentage }) ?? true {
            state.quizResults[key] = result
        }
    }
    func requestReminder(hour: Int, minute: Int) async -> Bool {
        let center = UNUserNotificationCenter.current()
        do {
            let accepted = try await center.requestAuthorization(options: [.alert, .sound, .badge])
            guard accepted else { return false }
            let content = UNMutableNotificationContent()
            content.title = "A moment for faith"
            content.body = "Take a few minutes to pray, reflect, or continue your Confirmation journey."
            content.sound = .default
            var components = DateComponents()
            components.hour = hour
            components.minute = minute
            let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
            let request = UNNotificationRequest(identifier: "sealed.dailyPrayer", content: content, trigger: trigger)
            try await center.add(request)
            state.reminderHour = hour
            state.reminderMinute = minute
            state.reminderEnabled = true
            return true
        } catch { return false }
    }
    func disableReminder() {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: ["sealed.dailyPrayer"])
        state.reminderEnabled = false
    }
}
