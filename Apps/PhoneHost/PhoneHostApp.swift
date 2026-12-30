import StelarTelefon
import SwiftUI

@main struct PhoneHostApp: App {
    init() { Bridge.shared.wake() }
    var body: some Scene { WindowGroup { StelarPhoneView(link: Bridge.shared) } }
}
