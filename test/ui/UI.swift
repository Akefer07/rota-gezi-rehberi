import XCTest
final class UI: XCTestCase {
  func testAc() {
    let b = XCUIApplication(bundleIdentifier: "com.apple.springboard")
    for ad in ["R11", "R11", "R21", "R31", "R41", "R51", "R61", "R10", "R20", "R30", "R40", "R50"] {
      b.activate(); XCUIDevice.shared.press(.home); sleep(3)
      let s = b.icons[ad]
      for _ in 0..<3 { if s.exists && s.isHittable { break }; b.swipeLeft(); sleep(1) }
      if !s.exists { print("ROTA yok", ad, b.icons.allElementsBoundByIndex.map { $0.label }); continue }
      s.tap(); print("ROTA acildi", ad); sleep(17)
      let e = XCUIScreen.main.screenshot(); try? e.pngRepresentation.write(to: URL(fileURLWithPath: "/tmp/g/\(ad).png"))
      b.coordinate(withNormalizedOffset: CGVector(dx: 0.12, dy: 0.945)).press(forDuration: 0.05); sleep(1)
      let k = b.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.75)); k.press(forDuration: 0.05, thenDragTo: b.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.45))); sleep(2)
      try? XCUIScreen.main.screenshot().pngRepresentation.write(to: URL(fileURLWithPath: "/tmp/g/\(ad)-cek.png"))
    }
  }
}
