import SwiftUI

@main
struct IroncladApp: App {
    var body: some Scene {
        WindowGroup {
            CapabilityProbeView()
                .preferredColorScheme(.dark)
        }
    }
}
