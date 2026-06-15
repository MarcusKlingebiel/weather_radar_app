import Foundation
import UserNotifications

class NotificationService {
    static let shared = NotificationService()

    var isEnabled = false

    func requestPermission() async -> Bool {
        let center = UNUserNotificationCenter.current()
        do {
            let granted = try await center.requestAuthorization(options: [.alert, .sound, .badge])
            isEnabled = granted
            return granted
        } catch {
            return false
        }
    }

    func checkCurrentStatus() async -> Bool {
        let settings = await UNUserNotificationCenter.current().notificationSettings()
        isEnabled = settings.authorizationStatus == .authorized
        return isEnabled
    }

    func sendRainAlert() {
        guard isEnabled else { return }
        let content = UNMutableNotificationContent()
        content.title = "Regenradar"
        content.body = "In deiner überwachten Region wird Niederschlag erkannt."
        content.sound = .default
        let request = UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: nil)
        UNUserNotificationCenter.current().add(request)
    }
}
