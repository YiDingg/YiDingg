// 图片懒加载: 给正文图片补 loading="lazy" 与 decoding="async"
// 在 Docsify.js 之后引入; 不改变图片地址。
(function () {
    window.$docsify = window.$docsify || {};
    window.$docsify.plugins = [].concat(function (hook) {
        hook.doneEach(function () {
            document.querySelectorAll(".markdown-section img").forEach(function (img) {
                if (!img.hasAttribute("loading")) img.setAttribute("loading", "lazy");
                if (!img.hasAttribute("decoding")) img.setAttribute("decoding", "async");
            });
        });
    }, window.$docsify.plugins || []);
})();
