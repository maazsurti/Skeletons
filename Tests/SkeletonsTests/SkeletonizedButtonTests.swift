import Testing
import UIKit
@testable import Skeletons

@MainActor
struct SkeletonizedButtonTests {

    private func blocks(in view: UIView) -> [SkeletonView] {
        view.subviews.flatMap { subview in
            (subview as? SkeletonView).map { [$0] } ?? [] + blocks(in: subview)
        }
    }

    private func contentButton(background: UIColor? = nil) -> UIButton {
        let button = UIButton(type: .custom)
        button.backgroundColor = background
        let title = UILabel()
        title.text = "Order 1024"
        let detail = UILabel()
        detail.text = "Delivered"
        button.addSubview(title)
        button.addSubview(detail)
        return button
    }

    @Test func customButtonWithContentSkeletonizesEachView() {
        let skeleton = contentButton().skeletonized()
        #expect(blocks(in: skeleton).count == 2)
    }

    @Test func customButtonWithChromeStaysOneBlock() {
        let skeleton = contentButton(background: .systemGray5).skeletonized()
        #expect(blocks(in: skeleton).count == 1)
    }

    @Test func customButtonWithOneViewStaysOneBlock() {
        let button = UIButton(type: .custom)
        let title = UILabel()
        title.text = "Total"
        button.addSubview(title)
        let skeleton = button.skeletonized()
        #expect(blocks(in: skeleton).count == 1)
    }

    @Test func standardButtonStaysOneBlock() {
        let button = UIButton(type: .system)
        button.setTitle("Continue", for: .normal)
        let skeleton = button.skeletonized()
        #expect(blocks(in: skeleton).count == 1)
    }

    @Test func switchStaysOneBlock() {
        let skeleton = UISwitch().skeletonized()
        #expect(blocks(in: skeleton).count == 1)
    }
}
