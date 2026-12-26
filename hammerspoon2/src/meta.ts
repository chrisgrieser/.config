import u from "./utils";

const reloadFile = "/tmp/hs-is-reloading";

hs.urlevent.bind("hs-reload", (_eventName, _params) => {
	hs.fs.touch(reloadFile);
	hs.reload();
});

if (u.isSystemStart()) {
	hs.fs.deletePath(reloadFile);
	u.notifyAndLog("✅ Reloaded");
	console.warn("-------------------------- RELOAD ---------------------------");
} else {
	u.notifyAndLog("🔨 Config loaded.");
}

//------------------------------------------------------------------------------
