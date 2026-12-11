import SwiftUI
import UIKit

@MainActor
final class AEBTSettings: ObservableObject {
    @Published var menuVisible = false
    @Published var selectedTheme: AEBTTheme = .aurora {
        didSet { save() }
    }
    @Published var roundedUI = true { didSet { save() } }
    @Published var dynamicHover = true { didSet { save() } }
    @Published var softPanels = true { didSet { save() } }
    @Published var backgroundColor = Color(red: 0.035, green: 0.025, blue: 0.065) {
        didSet { save() }
    }
    @Published var accentColor = Color(red: 0.72, green: 0.36, blue: 0.98) {
        didSet { save() }
    }
    @Published var backgroundImageData: Data? {
        didSet { saveBackgroundImage() }
    }

    private let defaults = UserDefaults.standard
    private let imageName = "aebt-discord-background.jpg"

    init() {
        if let raw = defaults.string(forKey: "aebt.theme"),
           let theme = AEBTTheme(rawValue: raw) {
            selectedTheme = theme
        }
        roundedUI = defaults.object(forKey: "aebt.rounded") as? Bool ?? true
        dynamicHover = defaults.object(forKey: "aebt.dynamic") as? Bool ?? true
        softPanels = defaults.object(forKey: "aebt.softPanels") as? Bool ?? true
        if let hex = defaults.string(forKey: "aebt.bg"), let color = Color(hex: hex) {
            backgroundColor = color
        }
        if let hex = defaults.string(forKey: "aebt.accent"), let color = Color(hex: hex) {
            accentColor = color
        }
        if let data = loadBackgroundImage() { backgroundImageData = data }
        applyThemeDefaultsIfNeeded()
    }

    func applyThemeDefaultsIfNeeded() {
        switch selectedTheme {
        case .aurora:
            backgroundColor = Color(hex: "0B0815") ?? .black
            accentColor = Color(hex: "B56CFF") ?? .purple
        case .midnight:
            backgroundColor = Color(hex: "080B13") ?? .black
            accentColor = Color(hex: "65D9FF") ?? .cyan
        case .rose:
            backgroundColor = Color(hex: "160A17") ?? .black
            accentColor = Color(hex: "FF73C8") ?? .pink
        case .crimson:
            backgroundColor = Color(hex: "16090C") ?? .black
            accentColor = Color(hex: "FF5D72") ?? .red
        case .emerald:
            backgroundColor = Color(hex: "07130F") ?? .black
            accentColor = Color(hex: "4CE0A1") ?? .green
        case .graphite:
            backgroundColor = Color(hex: "111318") ?? .black
            accentColor = Color(hex: "B6BEC9") ?? .gray
        }
    }

    func setTheme(_ theme: AEBTTheme) {
        selectedTheme = theme
        applyThemeDefaultsIfNeeded()
    }

    func saveImage(_ data: Data) throws {
        let url = documentsDirectory().appendingPathComponent(imageName)
        try data.write(to: url, options: .atomic)
        backgroundImageData = data
    }

    func clearImage() {
        let url = documentsDirectory().appendingPathComponent(imageName)
        try? FileManager.default.removeItem(at: url)
        backgroundImageData = nil
    }

    func makeCSS() -> String {
        let bg = backgroundColor.hexString
        let accent = accentColor.hexString
        let radius = roundedUI ? "16px" : "5px"
        let hoverTransform = dynamicHover ? "translateY(-2px) scale(1.015)" : "none"
        let transitions = dynamicHover ? "all .22s cubic-bezier(.2,.8,.2,1)" : "none"
        var imageRule = ""
        if let data = backgroundImageData,
           let image = UIImage(data: data),
           let jpeg = image.jpegData(compressionQuality: 0.72) {
            let encoded = jpeg.base64EncodedString()
            imageRule = "body:before{content:'';position:fixed;inset:0;z-index:-1;pointer-events:none;background-image:linear-gradient(rgba(5,4,12,.60),rgba(5,4,12,.76)),url(data:image/jpeg;base64,\(encoded));background-size:cover;background-position:center;background-repeat:no-repeat;}"
        } else {
            imageRule = "body:before{content:'';position:fixed;inset:0;z-index:-1;pointer-events:none;background:radial-gradient(ellipse at 15% 0%,\(accent)20,transparent 48%),\(bg); }"
        }
        let panelRule = softPanels ? "background-color:rgba(18,14,29,.78)!important;backdrop-filter:blur(14px) saturate(125%);-webkit-backdrop-filter:blur(14px) saturate(125%);" : ""
        let cornerRule = roundedUI ? "border-radius:\(radius)!important;" : ""
        return """
        :root{--aebt-bg:\(bg);--aebt-accent:\(accent);--aebt-radius:\(radius);}
        html,body,#app-mount{background:transparent!important;}
        body{background:transparent!important;}
        \(imageRule)
        #app-mount{position:relative;z-index:0;}
        [class*=guilds_],[class*=guilds]{\(cornerRule)margin:5px!important;\(panelRule)}
        [class*=guilds_] [class*=listItem] [class*=wrapper], [class*=guilds] [class*=listItem] [class*=wrapper]{border-radius:\(radius)!important;transition:\(transitions)!important;}
        [class*=guilds_] [class*=listItem]:hover [class*=wrapper], [class*=guilds] [class*=listItem]:hover [class*=wrapper]{transform:\(hoverTransform)!important;box-shadow:0 0 0 1px \(accent)66,0 8px 24px \(accent)22!important;}
        [class*=sidebar] [class*=interactive], [class*=sidebar] [class*=containerDefault]{border-radius:\(roundedUI ? "11px" : "3px")!important;transition:\(transitions)!important;}
        [class*=sidebar] [class*=interactive]:hover{background:linear-gradient(100deg,\(accent)25,transparent)!important;transform:\(dynamicHover ? "translateX(3px)" : "none")!important;}
        [class*=messageListItem] [class*=message]{border-radius:\(roundedUI ? "12px" : "2px")!important;transition:\(transitions)!important;}
        [class*=messageListItem] [class*=message]:hover{background:\(accent)0D!important;}
        [class*=membersWrap] [class*=member] [class*=layout]{border-radius:11px!important;transition:\(transitions)!important;}
        [class*=membersWrap] [class*=member] [class*=layout]:hover{background:\(accent)17!important;transform:\(dynamicHover ? "translateX(3px)" : "none")!important;}
        [class*=userPopout],[class*=userProfileModal],[role=menu]{border-radius:18px!important;}
        [class*=searchBar]{border-radius:999px!important;}
        ::-webkit-scrollbar-thumb{background:\(accent)88!important;border-radius:999px!important;}
        """
    }

    private func save() {
        defaults.set(selectedTheme.rawValue, forKey: "aebt.theme")
        defaults.set(roundedUI, forKey: "aebt.rounded")
        defaults.set(dynamicHover, forKey: "aebt.dynamic")
        defaults.set(softPanels, forKey: "aebt.softPanels")
        defaults.set(backgroundColor.hexString, forKey: "aebt.bg")
        defaults.set(accentColor.hexString, forKey: "aebt.accent")
    }

    private func saveBackgroundImage() {
        // Image data is stored as a file, not in UserDefaults, to avoid oversized preferences.
    }

    private func loadBackgroundImage() -> Data? {
        try? Data(contentsOf: documentsDirectory().appendingPathComponent(imageName))
    }

    private func documentsDirectory() -> URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }
}

enum AEBTTheme: String, CaseIterable, Identifiable {
    case aurora = "Aurora"
    case midnight = "Midnight"
    case rose = "Rose"
    case crimson = "Crimson"
    case emerald = "Emerald"
    case graphite = "Graphite"
    var id: String { rawValue }
}

extension Color {
    init?(hex: String) {
        let cleaned = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        guard let value = UInt64(cleaned, radix: 16) else { return nil }
        let r, g, b: Double
        if cleaned.count == 6 {
            r = Double((value >> 16) & 0xFF) / 255
            g = Double((value >> 8) & 0xFF) / 255
            b = Double(value & 0xFF) / 255
        } else { return nil }
        self.init(red: r, green: g, blue: b)
    }

    var hexString: String {
        let ui = UIColor(self)
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        ui.getRed(&r, green: &g, blue: &b, alpha: &a)
        return String(format: "#%02X%02X%02X", Int(r * 255), Int(g * 255), Int(b * 255))
    }
}
