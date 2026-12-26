// Hammerspoon 2 configuration
//
// This file is loaded on startup, and reloaded whenever you choose "Reload Config"
// from the menu bar icon.
//
// Full API documentation: https://www.hammerspoon.org/2
// You can also browse it locally at any time with: hs.docs.show()
//
// See also:
// - https://www.hammerspoon.org/2/main/js/getting-started.html
// - https://www.hammerspoon.org/2/main/js/migration-guide.html

//------------------------------------------------------------------------------

require("./compiled/config");

hs.urlevent.bind("hs-reload", (_eventName, _params) => {
	console.log("---------------------- RELOAD --------------------------------");
	hs.reload();
});
