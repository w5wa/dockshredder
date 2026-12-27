//
//  PreferencesViewController.swift
//  DockShredder
//

import Cocoa

final class PreferencesViewController: NSViewController {
    @IBAction func showFeedbackDialog(_ sender: Any?) {
        openProjectPage(path: "issues")
    }

    @IBAction func checkForUpdates(_ sender: Any?) {
        openProjectPage(path: "releases")
    }

    @IBAction func toggleLaunchAtLogin(_ sender: NSButton) {
        let shouldLaunch = sender.state == .on
        do {
            try Startup.setLaunchAtStartup(shouldLaunch)
        } catch {
            let isRegistered = Startup.applicationIsInStartupItems
            sender.state = isRegistered ? .on : .off
            UserDefaults.standard.set(isRegistered, forKey: Constant.optionLaunchAtLogin)
            System.alert(message: error.localizedDescription)
        }
    }

    override func viewDidAppear() {
        super.viewDidAppear()
        UserDefaults.standard.set(
            Startup.applicationIsInStartupItems,
            forKey: Constant.optionLaunchAtLogin
        )
    }

    private func openProjectPage(path: String) {
        guard let url = URL(string: "https://github.com/janalis/dockshredder/\(path)") else {
            System.alert(message: "Unable to open the project page.")
            return
        }
        if !NSWorkspace.shared.open(url) {
            System.alert(message: "Unable to open the project page.")
        }
    }
}
