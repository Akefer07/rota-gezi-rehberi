import XCTest
final class UI: XCTestCase {
  func cek(_ ad: String) { try? XCUIScreen.main.screenshot().pngRepresentation.write(to: URL(fileURLWithPath: "/tmp/g/\(ad).png")) }
  func bul(_ a: XCUIApplication, _ l: [String], _ s: Double) -> XCUIElement? {
    for ad in l { let e = a.descendants(matching: .any).matching(NSPredicate(format: "label ==[c] %@ OR identifier ==[c] %@", ad, ad)).firstMatch; if e.waitForExistence(timeout: s) { return e } }; return nil }
  func dok(_ a: XCUIApplication, _ l: [String], _ s: Double = 8) -> Bool {
    guard let e = bul(a, l, s) else { print("ROTA yok", l); print("ROTA agac", a.debugDescription.replacingOccurrences(of: "\n", with: "~").suffix(7000)); return false }
    print("ROTA dokunuldu", l, e.frame); if e.isHittable { e.tap() } else { e.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap() }; sleep(3); return true }
  func testEkle() {
    let s = XCUIApplication(bundleIdentifier: "com.apple.mobilesafari"), b = XCUIApplication(bundleIdentifier: "com.apple.springboard")
    for k in ["a1", "a0"] {
      XCUIDevice.shared.system.open(URL(string: "http://localhost:8000/aday/\(k)/")!); sleep(25); s.activate(); sleep(3); cek("\(k)-1safari")
      if let x = bul(s, ["Continue", "Close"], 1), x.isHittable { x.tap(); sleep(1) }
      if !dok(s, ["ShareButton", "Share"]) { s.swipeDown(); _ = dok(s, ["ShareButton", "Share"]) }
      cek("\(k)-2paylas")
      for _ in 0..<3 { if let x = bul(s, ["Add to Home Screen"], 2), x.isHittable { break }; let u = s.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.8)); u.press(forDuration: 0.05, thenDragTo: s.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.3))); sleep(2) }
      cek("\(k)-3liste"); _ = dok(s, ["Add to Home Screen"]); sleep(3); cek("\(k)-4ekle"); _ = dok(s, ["Add"]); sleep(5)
    }
    for k in ["Ra1", "Ra0", "Ra1"] {
      b.activate(); XCUIDevice.shared.press(.home); sleep(3); let i = b.icons[k]
      for _ in 0..<3 { if i.exists && i.isHittable { break }; b.swipeLeft(); sleep(1) }
      if !i.exists { print("ROTA simge yok", k); cek("\(k)-yok"); continue }
      i.tap(); print("ROTA acildi", k); sleep(20); cek("\(k)-5app")
      b.coordinate(withNormalizedOffset: CGVector(dx: 0.3, dy: 0.945)).press(forDuration: 0.05); sleep(4); cek("\(k)-6rehber")
      b.coordinate(withNormalizedOffset: CGVector(dx: 0.1, dy: 0.945)).press(forDuration: 0.05); sleep(2)
      b.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.12)).press(forDuration: 0.05); sleep(1)
    }
  }
}
