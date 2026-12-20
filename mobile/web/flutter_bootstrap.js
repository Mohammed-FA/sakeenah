{{flutter_js}}
{{flutter_build_config}}
// No serviceWorkerSettings: Flutter's own worker would remove sw.js.
// "full" is what Safari uses anyway, so every browser runs the files that sw.js stores.
_flutter.loader.load({ config: { canvasKitVariant: 'full' } });
