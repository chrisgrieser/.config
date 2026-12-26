
hs.urlevent.bind("hs-reload", (_eventName, _params) => {
	console.log("██████████████████████████ RELOAD ██████████████████████████");
	hs.reload();
});

hs.notify.show("Hammerspoon 2", "Config loaded.");

//------------------------------------------------------------------------------
export {};
