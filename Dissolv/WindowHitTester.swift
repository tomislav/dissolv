//
//  WindowHitTester.swift
//  Dissolv
//

import CoreGraphics
import Foundation

/// Finds which process owns the window under a point on screen.
///
/// Scrolling a window doesn't make its app frontmost, so Dissolv uses this to
/// tell which background app is being scrolled.
enum WindowHitTester {
    /// Returns the process that owns the frontmost normal window containing `point`.
    ///
    /// - Parameters:
    ///   - point: A point in global display coordinates (top-left origin), as given by `CGEvent.location`.
    ///   - windowList: Window info dictionaries ordered front to back, as returned by `CGWindowListCopyWindowInfo`.
    static func owningProcess(at point: CGPoint, in windowList: [[String: Any]]) -> pid_t? {
        for window in windowList {
            // Layer 0 holds normal app windows; skip the menu bar, Dock, overlays and so on.
            guard (window[kCGWindowLayer as String] as? Int) == 0,
                  let boundsDictionary = window[kCGWindowBounds as String] as? NSDictionary,
                  let bounds = CGRect(dictionaryRepresentation: boundsDictionary as CFDictionary),
                  bounds.contains(point),
                  let pid = window[kCGWindowOwnerPID as String] as? Int else {
                continue
            }

            return pid_t(pid)
        }

        return nil
    }

    /// Returns the process that owns the frontmost on-screen window containing `point`.
    static func owningProcess(at point: CGPoint) -> pid_t? {
        let options: CGWindowListOption = [.optionOnScreenOnly, .excludeDesktopElements]
        guard let windowList = CGWindowListCopyWindowInfo(options, kCGNullWindowID) as? [[String: Any]] else {
            return nil
        }

        return owningProcess(at: point, in: windowList)
    }
}
