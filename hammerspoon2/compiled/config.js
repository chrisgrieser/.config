"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
hs.notify.show("Hammerspoon 2", "Config loaded.");
hs.urlevent.bind("hs-reload", (_eventName, _params) => {
    console.log("██████████████████████████ RELOAD ██████████████████████████");
    hs.reload();
});
