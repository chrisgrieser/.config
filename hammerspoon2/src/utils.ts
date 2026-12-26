export default {
	isSystemStart: () => hs.fs.isFile("/tmp/hs-is-reloading"),
};
