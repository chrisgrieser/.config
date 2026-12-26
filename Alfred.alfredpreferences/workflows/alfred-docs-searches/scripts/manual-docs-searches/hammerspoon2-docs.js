#!/usr/bin/env osascript -l JavaScript
ObjC.import("stdlib");
const app = Application.currentApplication();
app.includeStandardAdditions = true;
//------------------------------------------------------------------------------

/** @param {string} path */
function readFile(path) {
	const fm = $.NSFileManager.defaultManager;
	const data = fm.contentsAtPath($(path).stringByStandardizingPath);
	// biome-ignore format: -
	const encoding = $.NSString.stringEncodingForDataEncodingOptionsConvertedStringUsedLossyConversion(data, $.NSDictionary.dictionary, null, null);
	if (encoding === 0) throw new Error("Unable to detect string encoding");
	const str = $.NSString.alloc.initWithDataEncoding(data, encoding);
	return ObjC.unwrap(str);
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
		const [, filename, header] = grepLine.match(/(.*)\.html:href="(.*)"/) || [];

		const fileUrl = encodeURI(`file://${docPath}${filename}.html`);
		return {
			title: header,
			subtitle: filename,
			arg: fileUrl,
			quicklookurl: fileUrl,
			uid: filename,
		};
	});

	return JSON.stringify({ items: alfredItems });
}
