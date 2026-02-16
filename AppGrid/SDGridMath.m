#import "SDGridMath.h"

CGRect SDRealFrameForScreenFrames(CGRect primaryScreenFrame, CGRect screenVisibleFrame) {
    CGRect f = screenVisibleFrame;
    f.origin.y = CGRectGetHeight(primaryScreenFrame) - CGRectGetHeight(f) - f.origin.y;
    return f;
}

CGRect SDPixelToGrid(CGRect windowFrame, CGRect screenRect, NSInteger gridWidth) {
    double colWidth = screenRect.size.width / gridWidth;
    double halfScreenHeight = screenRect.size.height / 2.0;

    CGRect gridProps;
    gridProps.origin.x = round((windowFrame.origin.x - CGRectGetMinX(screenRect)) / colWidth);
    gridProps.origin.y = round((windowFrame.origin.y - CGRectGetMinY(screenRect)) / halfScreenHeight);
    gridProps.size.width = MAX(round(windowFrame.size.width / colWidth), 1);
    gridProps.size.height = MAX(round(windowFrame.size.height / halfScreenHeight), 1);

    return gridProps;
}

CGRect SDGridToPixel(CGRect gridProps, CGRect screenRect, NSInteger gridWidth, BOOL useMargins, NSInteger margins) {
    double colWidth = screenRect.size.width / gridWidth;
    double halfScreenHeight = screenRect.size.height / 2.0;

    CGRect newFrame;
    newFrame.origin.x = (gridProps.origin.x * colWidth) + CGRectGetMinX(screenRect);
    newFrame.origin.y = (gridProps.origin.y * halfScreenHeight) + CGRectGetMinY(screenRect);
    newFrame.size.width = gridProps.size.width * colWidth;
    newFrame.size.height = gridProps.size.height * halfScreenHeight;

    if (useMargins)
        newFrame = NSInsetRect(newFrame, margins, margins);

    newFrame = NSIntegralRect(newFrame);

    return newFrame;
}

double SDDirectionScore(double deltaX, double deltaY, double (^whichDirectionFn)(double angle)) {
    double angle = atan2(deltaY, deltaX);
    double distance = hypot(deltaX, deltaY);
    double angleDifference = whichDirectionFn(angle);
    return distance / cos(angleDifference / 2.0);
}
