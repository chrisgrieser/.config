"use strict";
var __importDefault = (this && this.__importDefault) || function (mod) {
    return (mod && mod.__esModule) ? mod : { "default": mod };
};
Object.defineProperty(exports, "__esModule", { value: true });
const utils_1 = __importDefault(require("./utils"));
const reloadFile = "/tmp/hs-is-reloading";
hs.urlevent.bind("hs-reload", (_eventName, _params) => {
    hs.fs.touch(reloadFile);
    hs.reload();
});
if (utils_1.default.isSystemStart()) {
    hs.fs.deletePath(reloadFile);
    hs.notify.show("Hammerspoon 2", "✅ Reloaded");
    console.log("-------------------------- RELOAD ---------------------------");
}
else {
    hs.notify.show("Hammerspoon 2", "🔨 Config loaded.");
}
//------------------------------------------------------------------------------
