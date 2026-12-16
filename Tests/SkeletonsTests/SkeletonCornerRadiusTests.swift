import Testing
import UIKit
@testable import Skeletons

/// Corners come from one theme setting, with an override for one automatic walk.
@Suite(.serialized)
@MainActor
struct SkeletonCornerRadiusTests {

    private func withTheme(_ theme: SkeletonTheme, _ body: () throws -> Void) rethrows {
        let original = SkeletonTheme.current
        SkeletonTheme.current = theme
        defer { SkeletonTheme.current = original }
        try body()
    }

    private func blocks(in view: UIView) -> [SkeletonView] {
        var found: [SkeletonView] = []
        func visit(_ view: UIView) {
            if let block = view as? SkeletonView { found.append(block) }
            view.subviews.forEach(visit)
        }
        visit(view)
        return found
    }

    private func fillRadius(of view: UIView) -> CGFloat? {
        blocks(in: view).first?.subviews.first?.layer.cornerRadius
    }

    private func label(fontSize: CGFloat = 16, lines: Int = 1) -> UILabel {
        let label = UILabel()
        label.font = .systemFont(ofSize: fontSize)
        label.numberOfLines = lines
        label.text = lines == 1 ? "Order total" : "Order total\nDelivered"
        return label
    }

    @Test func defaultThemeLeavesTextBarsRounded() throws {
        #expect(SkeletonTheme().textCornerRadius == nil)
        let radius = try #require(fillRadius(of: label().skeletonized()))
        #expect(radius == 8)
    }

    @Test func themeTextRadiusSquaresTextBars() throws {
        try withTheme(SkeletonTheme(textCornerRadius: 0)) {
            let single = try #require(fillRadius(of: label().skeletonized()))
            let multi = try #require(fillRadius(of: label(lines: 2).skeletonized()))
            let line = try #require(fillRadius(of: SkeletonLine(.body).makeView()))

            #expect(single == 0)
            #expect(multi == 0)
            #expect(line == 0)
        }
    }

    @Test func themeTextRadiusSquaresFieldValueLine() throws {
        try withTheme(SkeletonTheme(textCornerRadius: 0)) {
            let field = UITextField()
            field.font = .systemFont(ofSize: 16)
            let radius = try #require(fillRadius(of: field.skeletonized()))
            #expect(radius == 0)
        }
    }

    @Test func callSiteRadiusOverridesThemeForBarsAndCopiedCorners() throws {
        try withTheme(SkeletonTheme(textCornerRadius: 0)) {
            let image = UIImageView()
            image.layer.cornerRadius = 12
            let stack = UIStackView(arrangedSubviews: [label(), image])
            let skeleton = stack.skeletonized(cornerRadius: 8)

            let radii = blocks(in: skeleton).compactMap { $0.subviews.first?.layer.cornerRadius }
            #expect(radii == [8, 8])
        }
    }

    @Test func nilCallSiteFollowsThemeAndKeepsCopiedCorners() throws {
        try withTheme(SkeletonTheme(textCornerRadius: 0)) {
            let image = UIImageView()
            image.layer.cornerRadius = 12
            let stack = UIStackView(arrangedSubviews: [label(), image])
            let radii = blocks(in: stack.skeletonized()).compactMap { $0.subviews.first?.layer.cornerRadius }
            #expect(radii == [0, 12])
        }
    }

    @Test func callSiteRadiusOverridesFieldValueLine() throws {
        try withTheme(SkeletonTheme(textCornerRadius: 0)) {
            let field = UITextField()
            field.font = .systemFont(ofSize: 16)
            let radius = try #require(fillRadius(of: field.skeletonized(cornerRadius: 6)))
            #expect(radius == 6)
        }
    }

    @Test func shimmerBandWidthFollowsTheme() {
        let view = SkeletonView()
        view.frame = CGRect(x: 0, y: 0, width: 400, height: 20)
        #expect(view.bandWidth == 140)

        withTheme(SkeletonTheme(shimmerBandWidthFraction: 0.5, shimmerBandMinWidth: 100)) {
            #expect(view.bandWidth == 200)
            view.frame.size.width = 100
            #expect(view.bandWidth == 100)
        }
    }
}
