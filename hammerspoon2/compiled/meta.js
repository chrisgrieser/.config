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
    utils_1.default.notifyAndLog("✅ Reloaded");
    console.error("-------------------------- RELOAD ---------------------------");
}
else {
    utils_1.default.notifyAndLog("🔨 Config loaded.");
}
//------------------------------------------------------------------------------
