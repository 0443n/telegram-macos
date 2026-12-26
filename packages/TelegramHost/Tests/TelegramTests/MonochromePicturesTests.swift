import ColorPalette
import Colors
import LoomCore
import LoomGeometry
import LoomUI
@testable import TelegramStart
import TelegramTheme
import XCTest

final class MonochromePicturesTests: XCTestCase {
    func testAnAvatarOfLettersLosesItsColorsWithTheMonochromeSwitch() throws {
        StartTheme.install { .standart }
        let before = ContentFilter.current
        defer { ContentFilter.current = before }
        func pixel() throws -> [UInt8] {
            let colors = (top: PlatformColor(0xff0000).cgColor, bottom: PlatformColor(0xff0000).cgColor)
            let image = try XCTUnwrap(emptyAvatarImage(CGSize(width: 40, height: 40), type: .peer(colors: colors, letter: [], font: .avatar(20), cornerRadius: nil), bubble: false, scale: 1))
            var drawing = LoomPictureDrawing(size: image.pixelSize, space: deviceColorSpace), pixel: [UInt8] = []
            drawing.draw(image, in: drawing.bounds, quality: .none, blend: .copy)
            _ = drawing.image { pixels, _, _, bytesPerRow in pixel = Array(pixels[(20 * bytesPerRow + 20 * 4)...].prefix(4)) }
            return pixel
        }
        XCTAssertEqual(try pixel(), [0, 0, 255, 255])
        ContentFilter.current = .monochrome
        XCTAssertEqual(try pixel(), [76, 76, 76, 255])
    }
}
