import Foundation
import UserNotifications

final class LocalNotificationService: NSObject, NotificationService, UNUserNotificationCenterDelegate {
    private let center = UNUserNotificationCenter.current()

    override init() {
        super.init()
        center.delegate = self
    }

    func requestPermission() async -> Bool {
        let settings = await center.notificationSettings()
        switch settings.authorizationStatus {
        case .authorized, .provisional, .ephemeral:
            return true
        case .denied:
            return false
        case .notDetermined:
            return (try? await center.requestAuthorization(options: [.alert, .sound, .badge])) ?? false
        @unknown default:
            return false
        }
    }

    func isAuthorized() async -> Bool {
        let settings = await center.notificationSettings()
        switch settings.authorizationStatus {
        case .authorized, .provisional, .ephemeral:
            return true
        default:
            return false
        }
    }

    func notifyFriendPaid(name: String, minutes: Int, remaining: Int) async {
        let content = UNMutableNotificationContent()
        content.title = "Porko"
        content.body = NotificationCopy.pushFriendPaid(name: name, remaining: remaining)
        content.sound = .default
        content.threadIdentifier = "porko.pagos"
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
        let request = UNNotificationRequest(
            identifier: "porko.paid.\(UUID().uuidString)",
            content: content,
            trigger: trigger
        )
        try? await center.add(request)
    }

    func scheduleReminders(porkoID: UUID, shareAmount: Int, eventDate: Date, demo: Bool) async -> Bool {
        guard await requestPermission() else { return false }
        let triggers = demo ? demoTriggers() : productionTriggers(eventDate: eventDate)
        for (offset, trigger) in triggers.enumerated() {
            let level = offset + 1
            let content = UNMutableNotificationContent()
            content.title = "Porko"
            content.body = ReminderCopy.message(level: level, amountARS: shareAmount)
            content.sound = .default
            content.threadIdentifier = "porko.recordatorios"
            let request = UNNotificationRequest(
                identifier: "porko.reminder.\(porkoID.uuidString).\(level)",
                content: content,
                trigger: trigger
            )
            try? await center.add(request)
        }
        return true
    }

    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        _ = notification
        completionHandler([.banner, .list, .sound])
    }

    private func demoTriggers() -> [UNNotificationTrigger] {
        [10, 25, 45].map { seconds in
            UNTimeIntervalNotificationTrigger(timeInterval: TimeInterval(seconds), repeats: false)
        }
    }

    /// 24 h, 3 días, y el día del cierre a las 10. El botón de prueba usa `demo`.
    private func productionTriggers(eventDate: Date) -> [UNNotificationTrigger] {
        let soon = UNTimeIntervalNotificationTrigger(timeInterval: 24 * 3600, repeats: false)
        let later = UNTimeIntervalNotificationTrigger(timeInterval: 3 * 24 * 3600, repeats: false)
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = PorkoDates.argentina
        var parts = calendar.dateComponents([.year, .month, .day], from: eventDate)
        parts.hour = 10
        parts.minute = 0
        parts.calendar = calendar
        parts.timeZone = PorkoDates.argentina
        let closing = UNCalendarNotificationTrigger(dateMatching: parts, repeats: false)
        return [soon, later, closing]
    }
}

final class UnconfiguredPushTokenStore: RemotePushTokenStore {
    func register(deviceTokenHex: String) async {
        guard !deviceTokenHex.isEmpty else { return }
        // INTEGRACIÓN APNs: POST /devices { token, userId }.
        // La key .p8 queda en el server. Este método no la conoce.
    }
}
