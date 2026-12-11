// https://gcore.jsdelivr.net/npm/docsify-updated/src/time-updater.min.js

let defaultDocsifyUpdatedOptions = {
    text: ">Last Modify: {docsify-updated}",
    formatUpdated: "{YYYY}/{MM}/{DD}",
    whereToPlace: "bottom",
};

function pageUpdated(route) {
    var map = window.__LAST_MODIFIED__ || {},
        file = (route && (route.file || route.path)) || "";
    try {
        file = decodeURIComponent(file);
    } catch (e) {}
    file = String(file).replace(/^\/+/, "");
    return map[file] || "未知";
}

function plugin(t, d) {
    let o = d.config.timeUpdater.text,
        i = String(d.config.timeUpdater.whereToPlace).toLowerCase();
    t.beforeEach(function (content) {
        var text = o.replace(/\{page-updated\}/g, pageUpdated(d.route));
        return "top" !== i ? content + "\n\n" + text : text + "\n\n" + content;
    });
}

(window.$docsify = window.$docsify || {}),
    (window.$docsify.formatUpdated = (
        window.$docsify.timeUpdater || defaultDocsifyUpdatedOptions
    ).formatUpdated),
    (window.$docsify.timeUpdater = Object.assign(
        defaultDocsifyUpdatedOptions,
        window.$docsify.timeUpdater
    )),
    (window.$docsify.plugins = (window.$docsify.plugins || []).concat(plugin));
