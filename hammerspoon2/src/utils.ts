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
	notify: (msg: string) => {
		hs.notify.show("Hammerspoon 2", msg);
		console.log("💬 " + msg);
	},
	userIdleFor: (mins: number): boolean => (hs.hostinfo.idleTime() || 0) / 60 > mins,

	/** checks first for bundle ID, then for name */
	app: (idOrName: string) =>
		hs.application.matchingBundleID(idOrName) || hs.application.matchingName(idOrName),

	openApps: (appNames: string | string[]) => {
		const names = Array.isArray(appNames) ? appNames : [appNames];
		names.forEach((name) => {
			hs.application.launchOrFocus(name);
		});
	},

	quitApps: (appNames: string | string[]) => {
		const names = Array.isArray(appNames) ? appNames : [appNames];
		names.forEach((name) => {
			M.app(name)?.kill();
		});
	},
};

//------------------------------------------------------------------------------
export default M;
