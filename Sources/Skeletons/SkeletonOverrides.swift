import UIKit

/// Per-call values that replace a theme's settings for one skeleton. Every value is optional; nil
/// keeps the theme. A stated `cornerRadius` is also the fallback for the card, field and text
/// radii, which a named value still overrides.
public struct SkeletonOverrides {

    /// The radius every block uses.
    public var cornerRadius: CGFloat?

    /// The radius a card uses.
    public var cardRadius: CGFloat?

    /// The radius a loading field uses.
    public var fieldRadius: CGFloat?

    /// The radius text and line bars use.
    public var textCornerRadius: CGFloat?

    /// The share of the window the shimmer band covers.
    public var shimmerBandWidthFraction: CGFloat?

    /// The band's minimum width in points.
    public var shimmerBandMinWidth: CGFloat?

    public init(
        cornerRadius: CGFloat? = nil,
        cardRadius: CGFloat? = nil,
        fieldRadius: CGFloat? = nil,
        textCornerRadius: CGFloat? = nil,
        shimmerBandWidthFraction: CGFloat? = nil,
        shimmerBandMinWidth: CGFloat? = nil
    ) {
        self.cornerRadius = cornerRadius
        self.cardRadius = cardRadius
        self.fieldRadius = fieldRadius
        self.textCornerRadius = textCornerRadius
        self.shimmerBandWidthFraction = shimmerBandWidthFraction
        self.shimmerBandMinWidth = shimmerBandMinWidth
    }
}

public extension SkeletonTheme {

    /// A theme with this call's overrides applied. Overrides win over the theme; named values win
    /// over the general `cornerRadius` fallback.
    func applying(_ overrides: SkeletonOverrides) -> SkeletonTheme {
        var theme = self
        if let radius = overrides.cornerRadius {
            theme.cornerRadius = radius
            theme.cardRadius = radius
            theme.fieldRadius = radius
            theme.textCornerRadius = radius
        }
        if let value = overrides.cardRadius { theme.cardRadius = value }
        if let value = overrides.fieldRadius { theme.fieldRadius = value }
        if let value = overrides.textCornerRadius { theme.textCornerRadius = value }
        if let value = overrides.shimmerBandWidthFraction { theme.shimmerBandWidthFraction = value }
        if let value = overrides.shimmerBandMinWidth { theme.shimmerBandMinWidth = value }
        return theme
    }
}
