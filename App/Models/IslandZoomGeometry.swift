import Foundation
import CoreGraphics

/// Local display geometry; no streaming settings or input packets are changed.
enum IslandZoomGeometry {
	enum Side: Equatable { case left, right, unknown }

	static func viewport(
		in bounds: CGRect, leftInset: CGFloat, rightInset: CGFloat,
		islandSide: Side, nativeScale: CGFloat
	) -> CGRect {
		guard bounds.width > bounds.height, bounds.height > 0 else { return bounds }
		// Only called for iPhone 16 Pro Max. If iOS reports no safe insets while
		// hiding system overlays, keep a conservative 216 physical-pixel strip.
		let fallback = 216 / max(nativeScale, 1)
		let limit = bounds.width / 4
		func margin(_ primary: CGFloat, _ secondary: CGFloat) -> CGFloat {
			let measured = primary > 0 ? primary : secondary > 0 ? secondary : fallback
			return min(max(0, measured), limit)
		}
		let left = islandSide == .right ? 0 : margin(leftInset, rightInset)
		let right = islandSide == .left ? 0 : margin(rightInset, leftInset)
		return CGRect(x: bounds.minX + left, y: bounds.minY,
			width: bounds.width - left - right, height: bounds.height)
	}

	/// Full uncropped image rect (including any parts outside the drawable).
	/// TouchMouse needs this exact rect to map touches back to the source video.
	static func picture(in viewport: CGRect, aspect: CGFloat, fills: Bool) -> CGRect {
		guard viewport.width > 0, viewport.height > 0, aspect > 0 else { return .zero }
		var width = viewport.width, height = viewport.width / aspect
		if fills ? height < viewport.height : height > viewport.height {
			height = viewport.height
			width = height * aspect
		}
		return CGRect(x: viewport.midX - width / 2, y: viewport.midY - height / 2,
			width: width, height: height)
	}
}
