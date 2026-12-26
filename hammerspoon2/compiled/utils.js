"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.default = {
    isSystemStart: () => hs.fs.isFile("/tmp/hs-is-reloading"),
};
