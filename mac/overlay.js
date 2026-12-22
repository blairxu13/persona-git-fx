/* global ObjC, $, Ref */
ObjC.import("AppKit");

function run(argv) {
    const directory = argv[0];
    const names = ObjC.deepUnwrap($.NSFileManager.defaultManager.contentsOfDirectoryAtPathError(directory, Ref()))
        .filter(name => name.endsWith(".png")).sort();
    if (!names.length) throw Error("No animation frames in " + directory);
    const frames = names.map(name => $.NSImage.alloc.initWithContentsOfFile(directory + "/" + name));
    const app = $.NSApplication.sharedApplication;
    app.setActivationPolicy($.NSApplicationActivationPolicyAccessory);
    app.finishLaunching;

    // Use the display containing the pointer when recording on a second monitor.
    const screens = $.NSScreen.screens;
    const pointer = $.NSEvent.mouseLocation;
    let screen = $.NSScreen.mainScreen;
    for (let i = 0; i < Number(screens.count); i++) {
        const candidate = screens.objectAtIndex(i);
        const area = candidate.frame;
        if (pointer.x >= area.origin.x && pointer.x < area.origin.x + area.size.width &&
            pointer.y >= area.origin.y && pointer.y < area.origin.y + area.size.height) {
            screen = candidate;
            break;
        }
    }
    const bounds = screen.visibleFrame;
    const width = Math.min(630, bounds.size.width * 0.595);
    const height = width * 9 / 16;
    const rect = $.NSMakeRect(bounds.origin.x + (bounds.size.width - width) / 2,
        bounds.origin.y + (bounds.size.height - height) / 2, width, height);
    const panel = $.NSPanel.alloc.initWithContentRectStyleMaskBackingDefer(rect,
        $.NSWindowStyleMaskNonactivatingPanel, $.NSBackingStoreBuffered, false);
    panel.setOpaque(false);
    panel.setBackgroundColor($.NSColor.clearColor);
    panel.setHasShadow(false);
    panel.setIgnoresMouseEvents(true);
    panel.setHidesOnDeactivate(false);
    panel.setLevel($.NSFloatingWindowLevel);
    panel.setCollectionBehavior(Number($.NSWindowCollectionBehaviorCanJoinAllSpaces) |
        Number($.NSWindowCollectionBehaviorFullScreenAuxiliary));
    const image = $.NSImageView.alloc.initWithFrame($.NSMakeRect(0, 0, width, height));
    image.setImageScaling($.NSImageScaleProportionallyUpOrDown);
    panel.setContentView(image);
    try {
        image.setImage(frames[0]);
        panel.orderFrontRegardless;
        const start = Date.now();
        let previous = -1;
        while (true) {
            const index = Math.floor((Date.now() - start) * 20 / 1000);
            if (index >= frames.length) break;
            if (index !== previous) {
                image.setImage(frames[index]);
                panel.display;
                previous = index;
            }
            $.NSRunLoop.currentRunLoop.runUntilDate($.NSDate.dateWithTimeIntervalSinceNow(0.008));
        }
    } finally {
        panel.orderOut(null);
    }
}
