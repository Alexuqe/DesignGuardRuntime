import SwiftUI

/// Pure-SwiftUI design-system button rendered exactly to the contract
/// (height 52, token color `color.primary` ≈ #7048E8, radius 12).
///
/// It is included to demonstrate the SwiftUI introspection gap: at runtime its
/// background color and corner radius (applied via `.background`/`.clipShape`)
/// are usually NOT exposed through `UIView`, so DesignGuard typically scans them
/// as `null`. Because this variant matches the contract, that produces no false
/// issues — it just shows up in the snapshot with missing visual fields.
struct DSButtonSwiftUI: View {
    let title: String
    var action: () -> Void = {}

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 52) // matches contract
                .background(Color(red: 0.439, green: 0.282, blue: 0.910)) // ≈ #7048E8
                .clipShape(RoundedRectangle(cornerRadius: 12))
        }
    }
}
