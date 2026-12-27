//
//  System.swift
//  DockShredder
//

import Cocoa
import UserNotifications

enum System {
    static func confirm(message: String) -> Bool {
        let alert = NSAlert()
        alert.messageText = "DockShredder"
        alert.addButton(withTitle: "button.ok".localized)
        alert.addButton(withTitle: "button.cancel".localized)
        alert.informativeText = message
        return alert.runModal() == .alertFirstButtonReturn
    }

    static func alert(message: String) {
        let alert = NSAlert()
        alert.messageText = "DockShredder"
        alert.addButton(withTitle: "button.ok".localized)
        alert.informativeText = message
        alert.runModal()
    }

    static func pushNotification(message: String) {
        let content = UNMutableNotificationContent()
        content.title = "DockShredder"
        content.body = message
        content.sound = .default

        let center = UNUserNotificationCenter.current()
        center.requestAuthorization(options: [.alert, .sound]) { granted, error in
            if let error {
                NSLog("Unable to request notification authorization: %@", error.localizedDescription)
                return
            }
            guard granted else { return }

            let request = UNNotificationRequest(
                identifier: UUID().uuidString,
                content: content,
                trigger: nil
            )
            center.add(request) { error in
                if let error {
                    NSLog("Unable to schedule notification: %@", error.localizedDescription)
                }
            }
        }
    }
}
