#!/usr/bin/env osascript -l JavaScript
ObjC.import("stdlib");
const app = Application.currentApplication();
app.includeStandardAdditions = true;
//------------------------------------------------------------------------------

/** @param {string} str */
function camelCaseMatch(str) {
	const subwords = str.replace(/[-_./]/g, " ");
	const fullword = str.replace(/[-_./]/g, "");
	const camelCaseSeparated = str.replace(/([A-Z])/g, " $1");
	return [subwords, camelCaseSeparated, fullword, str].join(" ") + " ";
}

//------------------------------------------------------------------------------

/** @type {AlfredRun} */
// biome-ignore lint/correctness/noUnusedVariables: Alfred run
function run() {
	const docPath = "/Applications/Hammerspoon 2.app/Contents/Resources/js/html/";

	const headersInDocsFiles = app.doShellScript(
		`cd "${docPath}" && grep --only-matching --extended-regexp 'href="#[^[:space:]]+"' *.html`,
	);

	/** @type {AlfredItem[]|{}} */
	const alfredItems = headersInDocsFiles.split("\r").map((grepLine) => {
		// example: UIWebView.html:href="#evalJSResult"
		const [, filename, header] = grepLine.match(/(.*)\.html:href="#(.*)"/) || [];

		// needs to use the web-URL instead of the file:// Url, since the later
		// has problems with supporting jumping to #-headers
		const url = `https://www.hammerspoon.org/2/latest/js/${filename}.html#${header}`;
		const fileUrl = `file://${docPath}${filename}.html#${header}`;
		const copyText = filename.startsWith("hs.") ? `${filename}.${header}()` : filename;

		return {
			title: header,
			subtitle: filename,
			arg: url,
			match: camelCaseMatch(filename) + camelCaseMatch(header),
			quicklookurl: fileUrl, // quicker loading
			mods: {
				cmd: { arg: copyText },
			},
			uid: filename,
		};
	});

	// no need for caching results, since the const search is more than quick
	// enough. This avoids outdated data in case of hammerspoon updates
	return JSON.stringify({ items: alfredItems });
}
