//
//  Icon.swift
//  DockShredder
//

import Cocoa

final class Icon: NSObject {
    private var current = 0
    private let frameset = (0...9).map { "frame\($0)" }
    private var timer: Timer?

    func startAnimation() {
        stopAnimation()
        timer = Timer.scheduledTimer(
            timeInterval: 0.1,
            target: self,
            selector: #selector(animate),
            userInfo: nil,
            repeats: true
        )
    }

    func stopAnimation() {
        current = 0
        timer?.invalidate()
        timer = nil
        setIcon(image: nil)
    }

    @objc private func animate() {
        setIcon(image: frameset[current])
        current = (current + 1) % frameset.count
    }

    private func setIcon(image: String?) {
        guard let image else {
            NSApp.applicationIconImage = nil
            return
        }
        NSApp.applicationIconImage = NSImage(named: image)
    }

    func bounce() {
        NSApp.requestUserAttention(.informationalRequest)
    }
}
