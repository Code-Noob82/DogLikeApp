import Foundation
import UserNotifications
import SwiftUI

@MainActor
class DogViewModel: ObservableObject {
    @Published var dogImageURL: URL?
    @Published var likeCount = 0
    @Published var dislikeCount = 0
    @Published var breedName = ""
    
    @Published var errorMessage: String?
    @Published var areNotificationsAllowed = false
    @Published var reminderText: String? = ""
    
    private let repository: DogRepositoryProtocol
    private let notificationCenter = UNUserNotificationCenter.current()
    
    let didRequestPermissionKey = "didRequestNotificationPermissionOnFirstLaunch"
    let dailyReminderNotificationIdentifier = "dailyDogLikeReminder"
    
    init(repository: DogRepositoryProtocol = DogRepository()) {
        self.repository = repository
        let defaults = UserDefaults.standard
        
        if !defaults.bool(forKey: didRequestPermissionKey) {
            print("UserDefaults: Flag '\(didRequestPermissionKey)' nicht gesetzt. Führe initiale Berechtigungsanfrage aus.")
            
            Task {
                await checkAndRequestNotificationAuthorization()
                //                defaults.set(true, forKey: didRequestPermissionKey)
                //                print("userDefaults: Flag '\(didRequestPermissionKey)' auf true gesetzt.")
            }
        } else {
            print("UserDefaults: Flag '\(didRequestPermissionKey)' bereits gesetzt. Skippe initiale Berechtigungsanfrage.")
            Task {
                let settings = await notificationCenter.notificationSettings()
                let isAuthorized = (settings.authorizationStatus == .authorized)
                self.areNotificationsAllowed = isAuthorized
                if isAuthorized {
                    await scheduleDailyReminderNotificationIfNeeded()
                }
            }
        }
        fetchRandomDogImage()
    }
    
    func checkAndRequestNotificationAuthorization() async {
        do {
            let settingsBeforeRequest = await notificationCenter.notificationSettings()
            let statusBeforeRequest = settingsBeforeRequest.authorizationStatus
            var currentStatusAllowed = (statusBeforeRequest == .authorized)
            
            
            if statusBeforeRequest == .notDetermined {
                print("Berechtigungsstatus: Nicht festgelegt. Fordere an...")
                let granted = try await notificationCenter.requestAuthorization(options: [.alert, .badge, .sound])
                print("Berechtigung erteilt: \(granted)")
                currentStatusAllowed = granted
            } else {
                print("Berechtigungsstatus: \(statusBeforeRequest)")
            }
            
            let settingsAfterRequest = await notificationCenter.notificationSettings()
            let finalStatus = settingsAfterRequest.authorizationStatus
            
            if statusBeforeRequest == .notDetermined && finalStatus != .notDetermined {
                UserDefaults.standard.set(true, forKey: didRequestPermissionKey)
                print("UserDefault: Flag '\(didRequestPermissionKey)' wurde erfolgreich gesetzt.")
            } else if finalStatus != .notDetermined && !UserDefaults.standard.bool(forKey: didRequestPermissionKey) {
                UserDefaults.standard.set(true, forKey: didRequestPermissionKey)
                print("UserDefault: Flag '\(didRequestPermissionKey)' wurde erfolgreich gesetzt.")
            }
            self.areNotificationsAllowed = (finalStatus == .authorized)
            self.errorMessage = nil
            
            if currentStatusAllowed {
                await scheduleDailyReminderNotificationIfNeeded()
            }
            
        } catch {
            print("Fehler bei Benachrichtigungs-Berechtigung: \(error.localizedDescription)")
            self.errorMessage = "Fehler bei der Berechtigung der Benachrichtigungen: \(error.localizedDescription)"
            self.areNotificationsAllowed = false
        }
    }
    
    func scheduleDailyReminderNotificationIfNeeded() async {
        guard self.areNotificationsAllowed else {
            print("Tägliche Erinnerung nicht möglich: Benachrichtigungen nicht erlaubt.")
            return
        }
        
        do {
            let pendingRequests = try await notificationCenter.pendingNotificationRequests()
            if pendingRequests.contains(where: { $0.identifier == dailyReminderNotificationIdentifier }) {
                print("Tägliche Erinnerung bereits geplant.")
                return
            }
            print("Tägliche Erinnerung wird geplant...")
            
            let content = UNMutableNotificationContent()
            content.title = "🐶🐶🐶 Zeit für DogLike 🐶🐶🐶!"
            content.body = "Wer wartet heute darauf, von dir entdeckt zu werden? Öffne die App und finde es heraus!"
            content.sound = .default
            
            var dateComponents = DateComponents()
            dateComponents.hour = 10
            dateComponents.minute = 0
            let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
            
            let request = UNNotificationRequest(identifier: dailyReminderNotificationIdentifier, content: content, trigger: trigger)
            try await notificationCenter.add(request)
            print("Tägliche Erinnerung für 10:00 Uhr geplant.")
            
        } catch {
            print("Fehler beim Planen der täglichen Erinnerung: \(error.localizedDescription)")
            self.errorMessage = "Fehler beim Planen der täglichen Erinnerung: \(error.localizedDescription)"
        }
    }
    
    func scheduleNotification() async {
        guard areNotificationsAllowed else {
            print("Planen nicht möglich: Benachrichtigungen nicht erlaubt.")
            self.errorMessage = "Bitte erlaube Benachrichtigungen in den Systemeinstellungen."
            return
        }
        
        self.errorMessage = nil
        
        let content = UNMutableNotificationContent()
        content.title = "🐶🐶🐶 Hund des Tages 🐶🐶🐶"
        content.body = "Der Hund des Tages ist ein \(breedName)."
        content.badge = 1
        content.sound = .defaultRingtone
        
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 5, repeats: false)
        let notificationRequest = UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: trigger)
        
        do {
            try await self.notificationCenter.add(notificationRequest)
            print("Benachrichtigung erfolgreich geplant.")
        } catch {
            print("Fehler bei, Planen der Benaachrichtigung: \(error)")
            self.errorMessage = "Planen der Benachrichtigung fehlgeschlagen: \(error.localizedDescription)"
        }
    }
    
    func listScheduledNotifications() async {
        do {
            let notifications = await self.notificationCenter.pendingNotificationRequests()
            print("--- Geplante Benachrichtigungen (\(notifications.count)) ---")
            notifications.forEach {
                print("ID: \($0.identifier), Titel: \($0.content.title)")
            }
            print("------------------------------------------------------")
        } catch {
            print("Fehler beim Abrufen geplanter Benachrichtigungen: \(error)")
            self.errorMessage = "Fehler beim Abrufen geplanter Benachrichtigungen"
        }
    }
    func fetchRandomDogImage() {
        Task {
            do {
                let url = try await repository.fetchRandomDogImage()
                if let breedName = extractBreedName(from: url.absoluteString) {
                    self.breedName = breedName
                } else {
                    breedName = "No Breed found"
                }
                dogImageURL = url
            } catch {
                print("Error while loading: \(error)")
            }
        }
    }
    
    func likeAction() {
        likeCount += 1
        print("Like count: \(likeCount)") // Für Debugging
        
        if likeCount > 0 && likeCount % 10 == 0 {
            print("Like-Meilenstein erreicht: \(likeCount)")
            
            Task {
                await sendMilestoneNotification(type: .like, count: likeCount)
            }
        }
        fetchRandomDogImage()
    }
    
    func dislikeAction() {
        dislikeCount += 1
        print("Dislike count: \(dislikeCount)") // Für Debugging
        
        if dislikeCount > 0 && dislikeCount % 10 == 0 {
            print("Dislike-Meilenstein erreicht: \(dislikeCount)")
            
            Task {
                await sendMilestoneNotification(type: .dislike, count: dislikeCount)
            }
        }
        fetchRandomDogImage()
    }
    
    private enum MilestoneType {
        case like
        case dislike
    }
    
    private func sendMilestoneNotification(type: MilestoneType, count: Int) async {
        print("Versuche Meilenstein-Benachrichtigung zu senden. Berechtigung prüfen...\(areNotificationsAllowed)")
            guard areNotificationsAllowed else {
                print("SENDEN ABGEBROCHEN: Benachrichtigung nicht erteilt.")
                return
            }

            let content = UNMutableNotificationContent()
            switch type {
            case .like:
                content.title = "🎉 Super, \(count) Likes!"
                content.body = "Du likest dich durch die Hundewelt! Weiter so!"
            case .dislike:
                content.title = "👍 \(count) Entscheidungen getroffen!"
                content.body = "Du weißt genau, was dir gefällt (oder nicht)! 😉"
            }
            content.sound = .default
        
            let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)

            let request = UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: trigger)

            do {
                try await notificationCenter.add(request)
                print("Meilenstein-Benachrichtigung (\(type) - \(count)) erfolgreich geplant.")
            } catch {
                print("Fehler beim Planen der Meilenstein-Benachrichtigung: \(error)")
            }
        }
    
    func extractBreedName(from urlString: String) -> String? {
        let searchKeyword = "breeds/"
        
        guard let range = urlString.range(of: searchKeyword) else {
            return nil
        }
        
        let substringFromBreed = urlString[range.upperBound...]
        var breed = ""
        for char in substringFromBreed {
            if char == "/" {
                break
            }
            breed.append(char)
        }
        
        return breed.isEmpty ? nil : breed
    }
    
    func greeting(name: String) -> String {
        return "Welcome to DogLike, \(name)!"
    }
}
