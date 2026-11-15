import CoreGraphics

struct NotchContentMetrics: Equatable {
    var lyricsFontSize: CGFloat
    var lyricsMaxWidth: CGFloat
    var navHeaderLeadingPadding: CGFloat
    var navHeaderTopPadding: CGFloat
    var navHeaderTitleFontSize: CGFloat
    var navHeaderTitleTopPadding: CGFloat
    var defaultModeIconsHorizontalPadding: CGFloat
    var activityContentBottomPadding: CGFloat

    init(widthAdjustment: CGFloat, heightAdjustment: CGFloat) {
        lyricsFontSize = 10 * heightAdjustment
        lyricsMaxWidth = 200 * widthAdjustment
        navHeaderLeadingPadding = 40 * widthAdjustment
        navHeaderTopPadding = 8 * heightAdjustment
        navHeaderTitleFontSize = 18 * heightAdjustment
        navHeaderTitleTopPadding = 10 * heightAdjustment
        defaultModeIconsHorizontalPadding = 40 * widthAdjustment
        activityContentBottomPadding = 10 * heightAdjustment
    }
}
