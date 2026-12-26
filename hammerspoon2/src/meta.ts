import u from "./utils";

const reloadFile = "/tmp/hs-is-reloading";

hs.urlevent.bind("hs-reload", (_eventName, _params) => {
	hs.fs.touch(reloadFile);
	hs.reload();
});

if (u.isSystemStart()) {
	hs.fs.deletePath(reloadFile);
	hs.notify.show("Hammerspoon 2", "✅ Reloaded");
	console.log("-------------------------- RELOAD ---------------------------");
} else {
	hs.notify.show("Hammerspoon 2", "🔨 Config loaded.");
}

//------------------------------------------------------------------------------
