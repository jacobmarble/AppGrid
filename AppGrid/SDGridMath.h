#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>

// Y-axis flipping: convert NSScreen's visibleFrame to AXUIElement coordinate space
CGRect SDRealFrameForScreenFrames(CGRect primaryScreenFrame, CGRect screenVisibleFrame);

// Pixel frame to grid coordinates
CGRect SDPixelToGrid(CGRect windowFrame, CGRect screenRect, NSInteger gridWidth);

// Grid coordinates to pixel frame, with optional margins
CGRect SDGridToPixel(CGRect gridProps, CGRect screenRect, NSInteger gridWidth, BOOL useMargins, NSInteger margins);

// Direction scoring for window focus
double SDDirectionScore(double deltaX, double deltaY, double (^whichDirectionFn)(double angle));
