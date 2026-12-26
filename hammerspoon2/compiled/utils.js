"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.default = {
    isSystemStart: () => hs.fs.isFile("/tmp/hs-is-reloading"),
    hyper: ["cmd", "alt", "ctrl"], // mapped to Capslock via Karabiner elements
    videoAndAudioApps: [
        "Zoom",
        "zoom.us", // alternate app name for some zoom versions
        "IINA",
        "FaceTime",
        "Netflix",
        "YouTube",
        "Crunchyroll - Watch Popular Anime", // for some reason PWA name stay in this long form
        "Prime Video",
        "Mediathek-Kino",
    ],
    notify: (msg) => {
        hs.notify.show("Hammerspoon 2", msg);
        console.log("💬 " + msg);
    },
};
