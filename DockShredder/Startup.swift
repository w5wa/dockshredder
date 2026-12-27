//
//  Startup.swift
//  DockShredder
//

import ServiceManagement

enum Startup {
    static var applicationIsInStartupItems: Bool {
        SMAppService.mainApp.status != .notRegistered
    }

    static func setLaunchAtStartup(_ shouldLaunch: Bool) throws {
        let service = SMAppService.mainApp
        if shouldLaunch {
            try service.register()
        } else if service.status != .notRegistered {
            try service.unregister()
        }
    }
}
