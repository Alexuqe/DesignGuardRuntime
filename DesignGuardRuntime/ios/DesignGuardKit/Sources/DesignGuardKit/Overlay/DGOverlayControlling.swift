import Foundation

@MainActor
protocol DGOverlayControlling: AnyObject {
    func start()
    func stop()
}
