import Foundation

public enum DGLogger {
    public static var isEnabled = true

    public static func log(_ message: String) {
        guard isEnabled else { return }
        print("[DesignGuard] \(message)")
    }
}
