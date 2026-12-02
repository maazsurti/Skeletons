import Testing
@testable import Skeletons

private struct Row: SkeletonSampling, Equatable {
    let id: String
    let title: String

    static func skeletonSample(_ index: Int) -> Row {
        Row(id: SkeletonSample.id(index, scope: "row"), title: SkeletonSample.text(words: 2))
    }
}

struct SkeletonSampleTests {

    // A list keyed by id keeps every sample row, so each one needs its own id.
    @Test func samplesAreIndexedWithDistinctIds() {
        let rows = Row.skeletonSamples(3)
        #expect(rows.map(\.id) == ["skeleton-row-0", "skeleton-row-1", "skeleton-row-2"])
        #expect(Row.skeletonSamples(-1).isEmpty)
    }

    // Sample copy sizes the real view, so its length follows the word count asked for.
    @Test func textHasTheWordsAskedFor() {
        #expect(SkeletonSample.text(words: 3).split(separator: " ").count == 3)
        #expect(SkeletonSample.text(words: 0).isEmpty == false)
        #expect(SkeletonSample.id(4) == "skeleton-4")
    }
}
