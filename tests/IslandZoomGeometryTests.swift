import Foundation
import CoreGraphics

@main
struct IslandZoomGeometryTests {
	static func main() {
		let full = CGRect(x: 0, y: 0, width: 956, height: 440)
		let left = IslandZoomGeometry.viewport(in: full, leftInset: 62, rightInset: 62, islandSide: .left, nativeScale: 3)
		let right = IslandZoomGeometry.viewport(in: full, leftInset: 62, rightInset: 62, islandSide: .right, nativeScale: 3)
		precondition(left == CGRect(x: 62, y: 0, width: 894, height: 440))
		precondition(right == CGRect(x: 0, y: 0, width: 894, height: 440))

		let fallback = IslandZoomGeometry.viewport(in: full, leftInset: 0, rightInset: 0, islandSide: .left, nativeScale: 3)
		precondition(fallback.minX == 72 && fallback.maxX == full.maxX)
		let unknown = IslandZoomGeometry.viewport(in: full, leftInset: 62, rightInset: 62, islandSide: .unknown, nativeScale: 3)
		precondition(unknown.minX == 62 && unknown.maxX == 894)

		let portrait = CGRect(x: 0, y: 0, width: 440, height: 956)
		precondition(IslandZoomGeometry.viewport(in: portrait, leftInset: 62, rightInset: 62, islandSide: .left, nativeScale: 3) == portrait)

		let aspect: CGFloat = 16.0 / 9.0
		let picture = IslandZoomGeometry.picture(in: left, aspect: aspect, fills: true)
		let fullZoom = IslandZoomGeometry.picture(in: full, aspect: aspect, fills: true)
		precondition(picture.contains(left))
		precondition(abs(picture.width / picture.height - aspect) < 0.0001)
		precondition(picture.height < fullZoom.height)  // less crop than full-screen zoom
		precondition(abs((left.midX - picture.minX) / picture.width - 0.5) < 0.0001)
		precondition(abs((left.midY - picture.minY) / picture.height - 0.5) < 0.0001)
		let fit = IslandZoomGeometry.picture(in: full, aspect: aspect, fills: false)
		precondition(full.contains(fit) && fit.height == full.height)
		precondition(IslandZoomGeometry.picture(in: .zero, aspect: aspect, fills: true) == .zero)
		print("Island zoom geometry: all checks passed")
	}
}
