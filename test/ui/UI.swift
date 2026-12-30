import XCTest
final class UI: XCTestCase {
  func bul(_ a: XCUIApplication, _ l: [String], _ s: Double = 5) -> XCUIElement? {
    for ad in l { let e = a.descendants(matching: .any).matching(NSPredicate(format: "label ==[c] %@ OR identifier ==[c] %@", ad, ad)).firstMatch; if e.waitForExistence(timeout: s) { return e } }; return nil }
  func dok(_ a: XCUIApplication, _ l: [String], _ s: Double = 5) -> Bool { guard let e = bul(a, l, s) else { print("ROTA yok", l); print("ROTA agac", a.debugDescription.prefix(9000)); return false }; print("ROTA dokunuldu", l, e.frame); if e.isHittable { e.tap() } else { e.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap() }; sleep(3); return true }
  func testEkle() {
    let s = XCUIApplication(bundleIdentifier: "com.apple.mobilesafari"); s.activate(); sleep(4)
    if let k = bul(s, ["Close", "Dismiss"], 2), k.isHittable { k.tap(); sleep(1) }
    if bul(s, ["ShareButton", "Share"], 2) == nil { _ = dok(s, ["MoreMenuButton", "More", "Page Menu", "PageFormatMenuButton"], 3) }
    _ = dok(s, ["ShareButton", "Share"])
    if bul(s, ["Add to Home Screen"], 3) == nil { _ = dok(s, ["View More", "More"], 2); s.swipeUp(); sleep(1) }
    _ = dok(s, ["Add to Home Screen"]); sleep(3); _ = dok(s, ["Add"]); sleep(4)
    let b = XCUIApplication(bundleIdentifier: "com.apple.springboard"); XCUIDevice.shared.press(.home); sleep(2)
    for _ in 0..<4 { if b.icons["ROTA"].exists && b.icons["ROTA"].isHittable { break }; b.swipeLeft(); sleep(1) }
    if b.icons["ROTA"].exists { print("ROTA simge var"); b.icons["ROTA"].tap() } else { print("ROTA simge yok") }
    sleep(16)
  }
}
