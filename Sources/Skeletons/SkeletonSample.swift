import Foundation

/// A model a skeleton can fill its real view with before the real models load.
///
/// Conform in the host app, beside the model, so screens ask for samples rather
/// than build them:
///
/// ```swift
/// extension OrderSummary: SkeletonSampling {
///     static func skeletonSample(_ index: Int) -> OrderSummary {
///         OrderSummary(id: SkeletonSample.id(index), title: SkeletonSample.text(words: 3))
///     }
/// }
///
/// let skeletonView = OrderListView(orders: OrderSummary.skeletonSamples(3)).skeletonized()
/// ```
public protocol SkeletonSampling {
    /// The sample at `index`. Give each index its own id so lists keyed by id keep every row.
    static func skeletonSample(_ index: Int) -> Self
}

public extension SkeletonSampling {
    /// `count` samples, indexed from zero.
    static func skeletonSamples(_ count: Int) -> [Self] {
        (0..<max(count, 0)).map(skeletonSample)
    }
}

/// Values for sample models. Only their size matters: the skeleton hides them.
public enum SkeletonSample {
    /// An id no real model uses, unique per `index` within `scope`.
    public static func id(_ index: Int, scope: String = "") -> String {
        scope.isEmpty ? "skeleton-\(index)" : "skeleton-\(scope)-\(index)"
    }

    /// `words` words of six letters, about as wide as real copy of that length.
    public static func text(words: Int) -> String {
        Array(repeating: "Sample", count: max(words, 1)).joined(separator: " ")
    }
}
