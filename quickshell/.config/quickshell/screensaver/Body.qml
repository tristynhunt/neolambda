import QtQuick

// one screensaver cards motion, shared by every screen
// positions are in the space across all screens (0,0 is the top left of the screensavers bounds)
// and the Card drawing it reports its size
QtObject {
    property real speed: 70 // px per second
    property real x: 0
    property real y: 0
    property real vx: 0
    property real vy: 0
    property real w: 100
    property real h: 100
    property real shadow: 4
    property real rock: 2 + Math.random() * 3 // degrees each way
    property real period: 8 + Math.random() * 6 // seconds per rock
    property real phase: Math.random() * 2 * Math.PI
    property real squishUntil: 0
    // worked out in the screensavers step() from the shared clock
        // so both halves of a card sitting across two screens rock and squish together
    property real angle: 0
    property bool squished: false
}
