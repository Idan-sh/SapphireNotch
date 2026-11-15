import CoreGraphics
import Testing
@testable import Sapphire

struct NotchContentMetricsTests {
    @Test func metricsScaleWithTheNotchScreen() {
        let compact = NotchContentMetrics(widthAdjustment: 0.5, heightAdjustment: 0.5)
        #expect(compact.lyricsFontSize == 5)
        #expect(compact.lyricsMaxWidth == 100)
        #expect(compact.navHeaderLeadingPadding == 20)
        #expect(compact.defaultModeIconsHorizontalPadding == 20)
        #expect(compact.activityContentBottomPadding == 5)

        let wide = NotchContentMetrics(widthAdjustment: 2, heightAdjustment: 1)
        #expect(wide.lyricsMaxWidth == 400)
        #expect(wide.lyricsFontSize == 10)
        #expect(wide.navHeaderTitleFontSize == 18)
    }
}
