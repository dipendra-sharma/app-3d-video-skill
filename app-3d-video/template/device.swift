enum Platform: String { case ios, android }
let PLATFORM: Platform = {
    let name = ENV["PLATFORM"] ?? "ios"
    guard let platform = Platform(rawValue: name) else { fatalError("PLATFORM must be ios or android, not \"\(name)\"") }
    return platform
}()

enum Side: CGFloat { case left = -1, right = 1 }
struct Device {
    let screen: CGSize
    let mmPerPoint: CGFloat
    let width: CGFloat, height: CGFloat, depth: CGFloat
    let bodyCorner: CGFloat, edgeRadius: CGFloat, screenCorner: CGFloat
    let rim: NSColor, rimRoughness: CGFloat
    let buttons: [(side: Side, y: CGFloat, length: CGFloat)]
    let cutout: CGRect
}
let IPHONE = Device(
    screen: CGSize(width: 402, height: 874), mmPerPoint: 66.5 / 402,
    width: 71.9, height: 150.0, depth: 8.25,
    bodyCorner: 12.4, edgeRadius: 2.0, screenCorner: 9.4,
    rim: NSColor(srgbRed: 0.74, green: 0.70, blue: 0.64, alpha: 1), rimRoughness: 0.3,
    buttons: [(.left, 44, 6.5), (.left, 27, 12), (.left, 12, 12), (.right, 31, 19), (.right, -26, 16)],
    cutout: CGRect(x: 138, y: 11, width: 126, height: 37))
let ANDROID_PHONE = Device(
    screen: CGSize(width: 402, height: 902), mmPerPoint: 65.1 / 402,
    width: 72.0, height: 152.8, depth: 8.5,
    bodyCorner: 11.6, edgeRadius: 1.2, screenCorner: 8.6,
    rim: NSColor(srgbRed: 0.72, green: 0.70, blue: 0.67, alpha: 1), rimRoughness: 0.42,
    buttons: [(.right, 27, 10), (.right, 8, 20)],
    cutout: CGRect(x: 190, y: 17, width: 22, height: 22))
let DEVICE = PLATFORM == .ios ? IPHONE : ANDROID_PHONE

func bundledFont(_ file: String) -> CTFontDescriptor {
    let url = URL(fileURLWithPath: DIR + "/android/" + file)
    guard let found = CTFontManagerCreateFontDescriptorsFromURL(url as CFURL) as? [CTFontDescriptor], let font = found.first else {
        fatalError("font missing: \(url.path)")
    }
    return font
}
func axisWeight(_ w: NSFont.Weight) -> Int {
    switch w {
    case .ultraLight: return 200
    case .thin: return 100
    case .light: return 300
    case .medium: return 500
    case .semibold: return 600
    case .bold: return 700
    case .heavy: return 800
    case .black: return 900
    default: return 400
    }
}
func fourCharCode(_ tag: String) -> Int { tag.utf8.reduce(0) { $0 << 8 | Int($1) } }
let ANDROID_TEXT = PLATFORM == .android ? bundledFont("GoogleSansFlex.ttf") : nil
let ANDROID_SYMBOLS = PLATFORM == .android ? bundledFont("MaterialSymbols.ttf") : nil
if let ANDROID_TEXT {
    FONT_OVERRIDE = { size, weight, rounded, mono in
        let axes = [fourCharCode("wght"): axisWeight(weight), fourCharCode("ROND"): rounded ? 100 : 0]
        var attributes: [CFString: Any] = [kCTFontVariationAttribute: axes]
        if mono { attributes[kCTFontFeatureSettingsAttribute] = [[kCTFontOpenTypeFeatureTag: "tnum", kCTFontOpenTypeFeatureValue: 1] as [CFString: Any]] }
        return CTFontCreateWithFontDescriptor(CTFontDescriptorCreateCopyWithAttributes(ANDROID_TEXT, attributes as CFDictionary), size, nil) as NSFont
    }
}
func versionFont() -> NSFont {
    switch PLATFORM {
    case .ios: return NSFont(name: "SFProRounded-Heavy", size: 100) ?? font(100, .heavy, rounded: true)
    case .android: return CTFontCreateWithFontDescriptor(bundledFont("GoogleSansFlex-RoundedHeavy.ttf"), 100, nil) as NSFont
    }
}

let MATERIAL_ICONS: [String: UniChar] = [
    "checkmark.circle.fill": 0xF0BE, "checkmark": 0xE668, "clock.fill": 0xEFD6, "calendar": 0xE935,
    "wifi": 0xE63E, "cellularbars": 0xE202, "battery.100percent": 0xF304, "lock.fill": 0xE899,
    "flashlight.off.fill": 0xF00B, "camera.fill": 0xE412, "touchid": 0xE90D,
    "pill.fill": 0xE11F, "inset.filled.capsule": 0xF033, "syringe.fill": 0xE133,
]
func materialIcon(_ name: String, _ pt: CGFloat, _ c: CGPoint, _ col: CGColor, alpha: CGFloat) {
    guard let ANDROID_SYMBOLS, let code = MATERIAL_ICONS[name] else { fatalError("no Android icon for \"\(name)\": add it to MATERIAL_ICONS") }
    let symbols = CTFontCreateWithFontDescriptor(ANDROID_SYMBOLS, pt * 1.3, nil)
    var character = code, glyph: CGGlyph = 0
    guard CTFontGetGlyphsForCharacters(symbols, &character, &glyph, 1) else { fatalError("MaterialSymbols.ttf has no glyph for \"\(name)\"") }
    let glyphs = tp(String(utf16CodeUnits: [code], count: 1), symbols as NSFont)
    let box = glyphs.path.boundingBox
    drawTP(glyphs, c.x - box.midX, c.y - box.midY, .solid(col), alpha: alpha)
}
