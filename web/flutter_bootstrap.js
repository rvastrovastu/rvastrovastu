{{flutter_js}}
{{flutter_build_config}}

// No service worker: it served the previous release from its cache after a
// deploy (people saw old screens until a second reload). The site's
// Cache-Control headers keep repeat visits fast instead.
_flutter.loader.load();
