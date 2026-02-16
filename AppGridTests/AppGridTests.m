#import <XCTest/XCTest.h>
#import "SDGridMath.h"
#import "SDPreferences.h"

#pragma mark - SDGridMath Tests

@interface SDGridMathTests : XCTestCase
@end

@implementation SDGridMathTests

#pragma mark - realFrameForScreen Y-axis flipping

- (void)testRealFrameForScreen_primaryScreen {
    // Primary screen: 1920x1080, visible frame excludes 25px menu bar at top
    CGRect primaryFrame = CGRectMake(0, 0, 1920, 1080);
    CGRect visibleFrame = CGRectMake(0, 0, 1920, 1055); // 25px menu bar

    CGRect result = SDRealFrameForScreenFrames(primaryFrame, visibleFrame);

    // Y should flip: 1080 - 1055 - 0 = 25
    XCTAssertEqual(result.origin.x, 0);
    XCTAssertEqual(result.origin.y, 25);
    XCTAssertEqual(result.size.width, 1920);
    XCTAssertEqual(result.size.height, 1055);
}

- (void)testRealFrameForScreen_secondaryScreenBelow {
    // Primary screen: 2560x1440
    // Secondary screen below and offset: visibleFrame origin at (100, -1080) in NSScreen coords
    CGRect primaryFrame = CGRectMake(0, 0, 2560, 1440);
    CGRect visibleFrame = CGRectMake(100, -1080, 1920, 1080);

    CGRect result = SDRealFrameForScreenFrames(primaryFrame, visibleFrame);

    // Y flips: 1440 - 1080 - (-1080) = 1440
    XCTAssertEqual(result.origin.x, 100);
    XCTAssertEqual(result.origin.y, 1440);
    XCTAssertEqual(result.size.width, 1920);
    XCTAssertEqual(result.size.height, 1080);
}

- (void)testRealFrameForScreen_secondaryScreenAbove {
    // Primary screen: 1920x1080
    // Secondary screen above: visibleFrame origin at (0, 1080) in NSScreen coords
    CGRect primaryFrame = CGRectMake(0, 0, 1920, 1080);
    CGRect visibleFrame = CGRectMake(0, 1080, 1920, 1055);

    CGRect result = SDRealFrameForScreenFrames(primaryFrame, visibleFrame);

    // Y flips: 1080 - 1055 - 1080 = -1055
    XCTAssertEqual(result.origin.x, 0);
    XCTAssertEqual(result.origin.y, -1055);
    XCTAssertEqual(result.size.width, 1920);
    XCTAssertEqual(result.size.height, 1055);
}

#pragma mark - Pixel to Grid conversion

- (void)testPixelToGrid_topLeftCell {
    // Screen: origin (0, 25), size 1920x1055, grid width 3
    CGRect screenRect = CGRectMake(0, 25, 1920, 1055);
    CGRect windowFrame = CGRectMake(0, 25, 640, 527);

    CGRect grid = SDPixelToGrid(windowFrame, screenRect, 3);

    XCTAssertEqualWithAccuracy(grid.origin.x, 0, 0.01);
    XCTAssertEqualWithAccuracy(grid.origin.y, 0, 0.01);
    XCTAssertEqualWithAccuracy(grid.size.width, 1, 0.01);
    XCTAssertEqualWithAccuracy(grid.size.height, 1, 0.01);
}

- (void)testPixelToGrid_bottomRightCell {
    // Screen: origin (0, 25), size 1920x1055, grid width 3
    CGRect screenRect = CGRectMake(0, 25, 1920, 1055);
    // Bottom-right cell: x=2*640=1280, y=25+527.5=552.5, w=640, h=527.5
    CGRect windowFrame = CGRectMake(1280, 552, 640, 528);

    CGRect grid = SDPixelToGrid(windowFrame, screenRect, 3);

    XCTAssertEqualWithAccuracy(grid.origin.x, 2, 0.01);
    XCTAssertEqualWithAccuracy(grid.origin.y, 1, 0.01);
    XCTAssertEqualWithAccuracy(grid.size.width, 1, 0.01);
    XCTAssertEqualWithAccuracy(grid.size.height, 1, 0.01);
}

- (void)testPixelToGrid_fullWidthTopRow {
    CGRect screenRect = CGRectMake(0, 25, 1920, 1055);
    CGRect windowFrame = CGRectMake(0, 25, 1920, 527);

    CGRect grid = SDPixelToGrid(windowFrame, screenRect, 3);

    XCTAssertEqualWithAccuracy(grid.origin.x, 0, 0.01);
    XCTAssertEqualWithAccuracy(grid.origin.y, 0, 0.01);
    XCTAssertEqualWithAccuracy(grid.size.width, 3, 0.01);
    XCTAssertEqualWithAccuracy(grid.size.height, 1, 0.01);
}

- (void)testPixelToGrid_minimumWidth {
    CGRect screenRect = CGRectMake(0, 25, 1920, 1055);
    // Very small window — should clamp to width=1, height=1
    CGRect windowFrame = CGRectMake(0, 25, 10, 10);

    CGRect grid = SDPixelToGrid(windowFrame, screenRect, 3);

    XCTAssertEqualWithAccuracy(grid.size.width, 1, 0.01);
    XCTAssertEqualWithAccuracy(grid.size.height, 1, 0.01);
}

#pragma mark - Grid to Pixel conversion

- (void)testGridToPixel_noMargins {
    CGRect screenRect = CGRectMake(0, 25, 1920, 1056);
    CGRect gridProps = CGRectMake(0, 0, 1, 1);

    CGRect pixel = SDGridToPixel(gridProps, screenRect, 3, NO, 0);

    XCTAssertEqual(pixel.origin.x, 0);
    XCTAssertEqual(pixel.origin.y, 25);
    XCTAssertEqual(pixel.size.width, 640);
    XCTAssertEqual(pixel.size.height, 528);
}

- (void)testGridToPixel_withMargins {
    CGRect screenRect = CGRectMake(0, 25, 1920, 1056);
    CGRect gridProps = CGRectMake(0, 0, 1, 1);

    CGRect pixel = SDGridToPixel(gridProps, screenRect, 3, YES, 10);

    // Without margins: (0, 25, 640, 528)
    // With 10px inset: (10, 35, 620, 508)
    XCTAssertEqual(pixel.origin.x, 10);
    XCTAssertEqual(pixel.origin.y, 35);
    XCTAssertEqual(pixel.size.width, 620);
    XCTAssertEqual(pixel.size.height, 508);
}

- (void)testGridToPixel_secondColumn {
    CGRect screenRect = CGRectMake(0, 25, 1920, 1056);
    CGRect gridProps = CGRectMake(1, 0, 1, 2);

    CGRect pixel = SDGridToPixel(gridProps, screenRect, 3, NO, 0);

    XCTAssertEqual(pixel.origin.x, 640);
    XCTAssertEqual(pixel.origin.y, 25);
    XCTAssertEqual(pixel.size.width, 640);
    XCTAssertEqual(pixel.size.height, 1056);
}

- (void)testGridToPixel_roundTrip {
    CGRect screenRect = CGRectMake(0, 25, 1920, 1056);
    CGRect gridProps = CGRectMake(1, 0, 2, 1);

    CGRect pixel = SDGridToPixel(gridProps, screenRect, 3, NO, 0);
    CGRect roundTrip = SDPixelToGrid(pixel, screenRect, 3);

    XCTAssertEqualWithAccuracy(roundTrip.origin.x, gridProps.origin.x, 0.01);
    XCTAssertEqualWithAccuracy(roundTrip.origin.y, gridProps.origin.y, 0.01);
    XCTAssertEqualWithAccuracy(roundTrip.size.width, gridProps.size.width, 0.01);
    XCTAssertEqualWithAccuracy(roundTrip.size.height, gridProps.size.height, 0.01);
}

#pragma mark - Direction scoring

- (void)testDirectionScore_rightFocus {
    // Window directly to the right: deltaX=500, deltaY=0
    double (^rightFn)(double) = ^double(double angle) { return 0.0 - angle; };

    double scoreRight = SDDirectionScore(500, 0, rightFn);
    // Window at 45 degrees to the right and down
    double scoreDiag = SDDirectionScore(500, 500, rightFn);
    // Window directly to the right should score lower (better)
    XCTAssertLessThan(scoreRight, scoreDiag);
}

- (void)testDirectionScore_leftFocus {
    double (^leftFn)(double) = ^double(double angle) { return M_PI - fabs(angle); };

    // Window directly to the left
    double scoreLeft = SDDirectionScore(-500, 0, leftFn);
    // Window to the left and up
    double scoreDiag = SDDirectionScore(-500, -500, leftFn);
    XCTAssertLessThan(scoreLeft, scoreDiag);
}

- (void)testDirectionScore_upFocus {
    double (^upFn)(double) = ^double(double angle) { return -M_PI_2 - angle; };

    // Window directly above
    double scoreUp = SDDirectionScore(0, -500, upFn);
    // Window above and to the right
    double scoreDiag = SDDirectionScore(500, -500, upFn);
    XCTAssertLessThan(scoreUp, scoreDiag);
}

- (void)testDirectionScore_downFocus {
    double (^downFn)(double) = ^double(double angle) { return M_PI_2 - angle; };

    // Window directly below
    double scoreDown = SDDirectionScore(0, 500, downFn);
    // Window below and to the left
    double scoreDiag = SDDirectionScore(-500, 500, downFn);
    XCTAssertLessThan(scoreDown, scoreDiag);
}

- (void)testDirectionScore_closerWindowScoresBetter {
    double (^rightFn)(double) = ^double(double angle) { return 0.0 - angle; };

    double scoreClose = SDDirectionScore(200, 0, rightFn);
    double scoreFar = SDDirectionScore(800, 0, rightFn);
    XCTAssertLessThan(scoreClose, scoreFar);
}

@end

#pragma mark - SDPreferences Tests

@interface SDPreferencesTests : XCTestCase
@property (nonatomic, strong) NSUserDefaults *testDefaults;
@end

@implementation SDPreferencesTests

- (void)setUp {
    [super setUp];
    // Set known values before each test
    [[NSUserDefaults standardUserDefaults] setInteger:3 forKey:@"MyGridWidthDefaultsKey"];
    [[NSUserDefaults standardUserDefaults] setBool:NO forKey:@"MyUseWindowMarginsDefaultsKey"];
    [[NSUserDefaults standardUserDefaults] setInteger:0 forKey:@"MyWindowMarginsDefaultKey"];
}

- (void)testWidthReadWrite {
    XCTAssertEqual([SDPreferences width], 3);

    [SDPreferences setWidth:5];
    XCTAssertEqual([SDPreferences width], 5);

    [SDPreferences setWidth:2];
    XCTAssertEqual([SDPreferences width], 2);
}

- (void)testUsesWindowMarginsReadWrite {
    XCTAssertFalse([SDPreferences usesWindowMargins]);

    [SDPreferences setUsesWindowMargins:YES];
    XCTAssertTrue([SDPreferences usesWindowMargins]);

    [SDPreferences setUsesWindowMargins:NO];
    XCTAssertFalse([SDPreferences usesWindowMargins]);
}

- (void)testWindowMarginsReadWrite {
    XCTAssertEqual([SDPreferences windowMargins], 0);

    [SDPreferences setWindowMargins:10];
    XCTAssertEqual([SDPreferences windowMargins], 10);

    [SDPreferences setWindowMargins:25];
    XCTAssertEqual([SDPreferences windowMargins], 25);
}

- (void)tearDown {
    // Reset to defaults
    [[NSUserDefaults standardUserDefaults] setInteger:3 forKey:@"MyGridWidthDefaultsKey"];
    [[NSUserDefaults standardUserDefaults] setBool:NO forKey:@"MyUseWindowMarginsDefaultsKey"];
    [[NSUserDefaults standardUserDefaults] setInteger:0 forKey:@"MyWindowMarginsDefaultKey"];
    [super tearDown];
}

@end
