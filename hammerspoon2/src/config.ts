hs.urlevent.bind("hs-reload", (_eventName, _params) => {
	hs.reload();
	hs.ui.alert("Reload finished").show()
	hs.notify.show("Hammerspoon 2", "Fooooooooo");
});

hs.notify.show("Hammerspoon 2", "Config loaded.");

//------------------------------------------------------------------------------
export {};
