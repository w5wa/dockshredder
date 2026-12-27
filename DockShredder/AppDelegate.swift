//
//  AppDelegate.swift
//  DockShredder
//

import Cocoa

@main
final class AppDelegate: NSObject, NSApplicationDelegate {
    private let icon = Icon()

    func applicationDidFinishLaunching(_ notification: Notification) {
        let defaults = UserDefaults.standard
        if defaults.object(forKey: Constant.optionAskForConfirmationBeforeDeletion) == nil {
            defaults.set(true, forKey: Constant.optionAskForConfirmationBeforeDeletion)
        }
        if defaults.object(forKey: Constant.optionSendNotificationAfterDeletion) == nil {
            defaults.set(true, forKey: Constant.optionSendNotificationAfterDeletion)
        }
        if defaults.object(forKey: Constant.optionLaunchAtLogin) == nil {
            defaults.set(false, forKey: Constant.optionLaunchAtLogin)
        }
    }

    @IBAction func openDocument(_ sender: Any?) {
        let defaults = UserDefaults.standard
        let shouldConfirm = defaults.bool(forKey: Constant.optionAskForConfirmationBeforeDeletion)
        let shouldNotify = defaults.bool(forKey: Constant.optionSendNotificationAfterDeletion)
        let openPanel = NSOpenPanel()
        openPanel.canChooseFiles = true
        openPanel.canCreateDirectories = true
        openPanel.canChooseDirectories = true

        guard openPanel.runModal() == .OK else { return }
        let files = openPanel.urls
        if shouldConfirm && !System.confirm(
            message: files.count > 1 ? "confirm.delete.files".localized : "confirm.delete.file".localized
        ) {
            return
        }

        icon.startAnimation()
        defer { icon.stopAnimation() }
        for file in files {
            shredPath(path: file.path)
        }
        if shouldNotify {
            System.pushNotification(
                message: files.count > 1 ? "alert.files.deleted".localized : "alert.file.deleted".localized
            )
        }
    }

    func application(_ application: NSApplication, openFile filename: String) -> Bool {
        let defaults = UserDefaults.standard
        let shouldConfirm = defaults.bool(forKey: Constant.optionAskForConfirmationBeforeDeletion)
        let shouldNotify = defaults.bool(forKey: Constant.optionSendNotificationAfterDeletion)
        if shouldConfirm && !System.confirm(message: "confirm.delete.file".localized) {
            return false
        }

        icon.startAnimation()
        defer { icon.stopAnimation() }
        shredPath(path: filename)
        if shouldNotify {
            System.pushNotification(message: "alert.file.deleted".localized)
        }
        return true
    }

    func application(_ application: NSApplication, openFiles filenames: [String]) {
        let defaults = UserDefaults.standard
        let shouldConfirm = defaults.bool(forKey: Constant.optionAskForConfirmationBeforeDeletion)
        let shouldNotify = defaults.bool(forKey: Constant.optionSendNotificationAfterDeletion)
        if shouldConfirm && !System.confirm(
            message: filenames.count > 1 ? "confirm.delete.files".localized : "confirm.delete.file".localized
        ) {
            return
        }

        icon.startAnimation()
        defer { icon.stopAnimation() }
        for filename in filenames {
            shredPath(path: filename)
        }
        if shouldNotify {
            System.pushNotification(
                message: filenames.count > 1 ? "alert.files.deleted".localized : "alert.file.deleted".localized
            )
        }
    }

    private func shredPath(path: String) {
        var isDirectory: ObjCBool = false
        guard FileManager.default.fileExists(atPath: path, isDirectory: &isDirectory) else { return }

        if isDirectory.boolValue {
            guard let enumerator = FileManager.default.enumerator(atPath: path) else { return }
            while let element = enumerator.nextObject() as? String {
                shredPath(path: (path as NSString).appendingPathComponent(element))
            }
            deleteFolder(path: path)
        } else {
            _ = shredFile(url: URL(fileURLWithPath: path))
        }
    }

    private func shredFile(url: URL) -> Bool {
        do {
            let attributes = try FileManager.default.attributesOfItem(atPath: url.path)
            guard let fileSize = (attributes[.size] as? NSNumber)?.doubleValue else {
                throw CocoaError(.fileReadUnknown)
            }
            let bytes = String(Int(ceil(sqrt(fileSize))))
            try fillWithZeros(path: url.path, bytes: bytes)
            try fillWithOnes(path: url.path, bytes: bytes)
            try fillWithRandom(path: url.path, bytes: bytes)
            try deleteFile(path: url.path)
            return true
        } catch {
            NSLog("Unable to shred %@: %@", url.path, error.localizedDescription)
            return false
        }
    }

    private func fillWithZeros(path: String, bytes: String) throws {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/bin/dd")
        process.arguments = ["if=/dev/zero", "bs=\(bytes)", "count=\(bytes)", "of=\(path)"]
        try run(process)
    }

    private func fillWithOnes(path: String, bytes: String) throws {
        guard let file = FileHandle(forWritingAtPath: path) else {
            throw CocoaError(.fileWriteNoPermission)
        }
        defer { file.closeFile() }

        let pipe = Pipe()
        let dd = Process()
        dd.executableURL = URL(fileURLWithPath: "/bin/dd")
        dd.arguments = ["if=/dev/zero", "bs=\(bytes)", "count=\(bytes)"]
        dd.standardOutput = pipe

        let tr = Process()
        tr.executableURL = URL(fileURLWithPath: "/usr/bin/tr")
        tr.arguments = ["\\000", "\\377"]
        tr.standardInput = pipe
        tr.standardOutput = file

        try dd.run()
        do {
            try tr.run()
        } catch {
            pipe.fileHandleForWriting.closeFile()
            dd.terminate()
            dd.waitUntilExit()
            throw error
        }
        pipe.fileHandleForWriting.closeFile()
        dd.waitUntilExit()
        tr.waitUntilExit()
        try checkSuccessfulExit(of: dd)
        try checkSuccessfulExit(of: tr)
    }

    private func fillWithRandom(path: String, bytes: String) throws {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/bin/dd")
        process.arguments = ["if=/dev/urandom", "bs=\(bytes)", "count=\(bytes)", "of=\(path)"]
        try run(process)
    }

    private func deleteFolder(path: String) {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/bin/rm")
        process.arguments = ["-r", path]
        do {
            try run(process)
        } catch {
            NSLog("Unable to delete folder %@: %@", path, error.localizedDescription)
        }
    }

    private func deleteFile(path: String) throws {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/bin/rm")
        process.arguments = [path]
        try run(process)
    }

    private func run(_ process: Process) throws {
        try process.run()
        process.waitUntilExit()
        try checkSuccessfulExit(of: process)
    }

    private func checkSuccessfulExit(of process: Process) throws {
        guard process.terminationStatus == 0 else {
            throw NSError(
                domain: "DockShredder.Process",
                code: Int(process.terminationStatus),
                userInfo: [NSLocalizedDescriptionKey: "Command failed: \(process.executableURL?.path ?? "unknown")"]
            )
        }
    }
}
