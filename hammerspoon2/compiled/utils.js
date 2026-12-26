"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
const M = {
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
    //---------------------------------------------------------------------------
    isSystemStart: () => hs.fs.isFile("/tmp/hs-is-reloading"),
    notifyAndLog: (msg) => {
        hs.notify.show("Hammerspoon 2", msg);
        console.log("💬 " + msg);
    },
    userIdleFor: (mins) => (hs.hostinfo.idleTime() || 0) / 60 > mins,
    defer: (delaySecs, callback) => {
        const delays = Array.isArray(delaySecs) ? delaySecs : [delaySecs];
        delays.forEach((delay) => {
            hs.timer.doAfter(delay, callback);
        });
    },
    app: (idOrName) => hs.application.matchingBundleID(idOrName) || hs.application.matchingName(idOrName),
    openApps: (bundleIds) => {
        const ids = Array.isArray(bundleIds) ? bundleIds : [bundleIds];
        ids.forEach((id) => {
            hs.application.launchOrFocus(id);
        });
    },
    quitApps: (appNames) => {
        const names = Array.isArray(appNames) ? appNames : [appNames];
        names.forEach((name) => {
            M.app(name)?.kill();
        });
    },
    closeBrowserTabsWith: (urlPart, except) => {
        except = except || [];
        const browser = "Brave Browser";
        if (!M.app(browser))
            return;
        if (urlPart === "all")
            urlPart = ".";
        const script = `
			tell application "${browser}"
				repeat with win in (every window)
					set tabsToClose to {}

					repeat with theTab in every tab in win
						set tabURL to URL of theTab
						if tabURL contains "${urlPart}" then
							set shouldClose to true

							repeat with exclusion in {${except.map((s) => `"${s}"`).join(", ") || '"__NEVER__"'}}
								if tabURL contains exclusion then
									set shouldClose to false
								end if
							end repeat

							if shouldClose then set end of tabsToClose to theTab
						end if
					end repeat

					repeat with theTab in tabsToClose
						close theTab
					end repeat
				end repeat
			end tell
		`;
        hs.osascript.applescript(script);
    },
    quitVideoApps: () => {
        // prevent the automatic quitting of audio-apps from triggering a music start
        // const appWatcherForMusic = require("apps.music").aw_music
        // appWatcherForMusic:stop()
        M.quitApps(M.videoAndAudioApps);
        // M.defer(1, function() appWatcherForMusic:start() end)
    },
    closeAllFinderWins: () => {
        M.app("Finder")?.allWindows.forEach((win) => {
            win.close();
        });
        // require("win-management.auto-tile").resetWinCount("Finder");
    },
    sound: (name) => {
        const sound = hs.sound.named(name);
        if (!sound) {
            console.warn(`Failed to play system sound "${name}".`);
            return;
        }
        sound.play();
    },
};
//------------------------------------------------------------------------------
exports.default = M;
