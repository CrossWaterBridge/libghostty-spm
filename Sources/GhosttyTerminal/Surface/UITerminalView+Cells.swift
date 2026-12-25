//
//  UITerminalView+Cells.swift
//  libghostty-spm
//

#if canImport(UIKit)
    import CoreText
    import GhosttyKit
    import UIKit

    public extension UITerminalView {
        /// Hands `body` the cells of the frame Ghostty drew last, for a host that
        /// draws the text itself. Nil until Ghostty has drawn a frame since the
        /// first call, which asks it for one. What the pointers point at is good
        /// only inside `body`.
        func readCells<Result>(_ body: (ghostty_cells_s) -> Result) -> Result? {
            guard let surface = surface?.rawValue else { return nil }
            var cells = ghostty_cells_s()
            guard ghostty_surface_read_cells(surface, &cells) else { return nil }
            return body(cells)
        }

        /// Has Ghostty leave the text of these characters, and the lines under,
        /// over and through all text, out of what it draws, for a host that draws
        /// them over it. `ranges` are in order and apart, and good until the next
        /// call. Each cell of `readCells` says whether its text was left out.
        /// None gives all of it back.
        func takeText(in ranges: [ClosedRange<UInt32>]) {
            guard let surface = surface?.rawValue else { return }
            let all = ranges.map { ghostty_codepoint_range_s(first: $0.lowerBound, last: $0.upperBound) }
            ghostty_surface_take_text(surface, all, UInt(all.count))
        }

        /// Ghostty keeps cells for its host from the first `readCells` on. This
        /// ends that, and gives back the text the host took.
        func stopReadingCells() {
            guard let surface = surface?.rawValue else { return }
            _ = ghostty_surface_read_cells(surface, nil)
        }

        /// The font of the Terminal's regular text, in points of the view.
        var cellFont: CTFont? {
            guard let surface = surface?.rawValue, let font = ghostty_surface_quicklook_font(surface) else { return nil }
            return Unmanaged<CTFont>.fromOpaque(font).takeRetainedValue()
        }
    }
#endif
