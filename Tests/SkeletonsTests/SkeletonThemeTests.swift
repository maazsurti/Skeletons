import Testing
import UIKit
@testable import Skeletons

@MainActor
struct SkeletonThemeTests {

    // A theme is usable with no setup at all, so a screen can show a skeleton before launch
    // configures anything.
    @Test func defaultThemeIsUsableAsIs() {
        let theme = SkeletonTheme()
        #expect(theme.cornerRadius == 8)
        #expect(theme.shimmerDuration == 1.7)
        #expect(theme.shimmerMinRest == 0.25)
        #expect(theme.loadingText == "Loading")
    }

    // Placeholders sit on dark surfaces as well as light ones, so both colours have to answer the
    // trait collection rather than pin one appearance.
    @Test func defaultColoursFollowBothAppearances() {
        let theme = SkeletonTheme()
        let light = UITraitCollection(userInterfaceStyle: .light)
        let dark = UITraitCollection(userInterfaceStyle: .dark)

        #expect(theme.base.resolvedColor(with: light) != theme.base.resolvedColor(with: dark))
        #expect(theme.highlight.resolvedColor(with: light) != theme.highlight.resolvedColor(with: dark))
    }

    // The app replaces the copy it localises and keeps every other default.
    @Test func appThemeOverridesOnlyWhatItSets() {
        let original = SkeletonTheme.current
        defer { SkeletonTheme.current = original }

        SkeletonTheme.current = SkeletonTheme(loadingText: "جارٍ التحميل", isRightToLeft: { true })
        #expect(SkeletonTheme.current.loadingText == "جارٍ التحميل")
        #expect(SkeletonTheme.current.isRightToLeft() == true)
        #expect(SkeletonTheme.current.shimmerDuration == 1.7)
    }

    // A block built for one call draws that call's highlight, and a translucent token keeps its
    // alpha at the band's peak.
    @Test func aBlocksThemeSetsItsHighlightAndKeepsItsAlpha() throws {
        let original = SkeletonTheme.current
        SkeletonTheme.current = SkeletonTheme(highlight: .blue)
        defer { SkeletonTheme.current = original }

        let theme = SkeletonTheme(highlight: UIColor.red.withAlphaComponent(0.5))
        let block = SkeletonView(theme: theme)
        let stripe = try #require(
            block.subviews.first?.layer.sublayers?.first?.sublayers?.first as? CAGradientLayer
        )
        let stops = try #require(stripe.colors as? [CGColor])
        #expect(stops.count == 11)
        #expect(abs(stops[5].alpha - 0.45) < 0.000_001)
        #expect(abs(stops[1].alpha - 0.02) < 0.000_001)
        #expect(abs(stops[4].alpha - 0.39) < 0.000_001)
        #expect(stops[0].alpha == 0)
        #expect(stops[10].alpha == 0)

        let peak = try #require(
            stops[5].converted(to: CGColorSpaceCreateDeviceRGB(), intent: .defaultIntent, options: nil)
        )
        let components = try #require(peak.components)
        #expect(abs(components[0] - 1) < 0.000_001)
        #expect(components[1] < 0.000_001)
        #expect(components[2] < 0.000_001)
    }
}
