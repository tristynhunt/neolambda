import QtQuick
import qs.components

// a screensaver card, drawn wherever its Body is
BrutalBox {
    property Body body

    x: body?.x ?? 0
    y: body?.y ?? 0
    rotation: body?.angle ?? 0
    pressed: body?.squished ?? false
    onWidthChanged: report()
    onHeightChanged: report()
    onShadowChanged: report()
    onBodyChanged: report()

    // the motion needs the cards size to bounce it off the edges
    function report(): void {
        if (!body)
            return;
        body.w = width;
        body.h = height;
        body.shadow = shadow;
    }
}
