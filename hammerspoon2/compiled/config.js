"use strict";
// Show an alert when Hammerspoon loads
hs.ui.alert("Hammerspoon loaded!");
hs.notify.show("Hammerspoon 2", "Config loaded successfully.");
// Bind a hotkey with type checking
hs.hotkey.bind(["cmd", "alt"], "r", () => {
    console.log("Reloading config...");
    hs.reload();
}, null, null);
// Work with windows with autocomplete
const win = hs.window.focusedWindow();
if (win) {
    const frame = win.frame || { w: 0, h: 0 };
    console.log(`Window size: ${frame.w} x ${frame.h}`);
}
