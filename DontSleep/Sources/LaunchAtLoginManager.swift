import Foundation
import ServiceManagement

/// Manages launch-at-login registration using SMAppService (macOS 13+).
final class LaunchAtLoginManager {
    private let service = SMAppService.mainApp

    var isEnabled: Bool {
        service.status == .enabled
    }

    @discardableResult
    func toggle() -> Bool {
        if isEnabled {
            try? service.unregister()
        } else {
            try? service.register()
        }
        return isEnabled
    }
}
