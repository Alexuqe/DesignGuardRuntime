import Foundation

#if canImport(UIKit)
import UIKit

extension UIColor {
    var dgAlpha: CGFloat {
        var red: CGFloat = 0
        var green: CGFloat = 0
        var blue: CGFloat = 0
        var alpha: CGFloat = 0
        if getRed(&red, green: &green, blue: &blue, alpha: &alpha) { return alpha }

        var white: CGFloat = 0
        if getWhite(&white, alpha: &alpha) { return alpha }

        return cgColor.alpha
    }

    var dgHexString: String? {
        var red: CGFloat = 0
        var green: CGFloat = 0
        var blue: CGFloat = 0
        var alpha: CGFloat = 0

        guard getRed(&red, green: &green, blue: &blue, alpha: &alpha) else {
            return nil
        }

        let r = Int(round(red * 255))
        let g = Int(round(green * 255))
        let b = Int(round(blue * 255))

        if alpha < 1 {
            let a = Int(round(alpha * 255))
            return String(format: "#%02X%02X%02X%02X", r, g, b, a)
        }

        return String(format: "#%02X%02X%02X", r, g, b)
    }
}
#endif
