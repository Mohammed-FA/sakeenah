import 'package:web/web.dart' as web;

/// Flutter on the web reports no safe area, so the iPhone's home indicator covered bottom bars.
/// The browser only reveals the inset once the page asks to cover the whole screen.
double webBottomInset() {
  final meta = web.document.querySelector('meta[name=viewport]');
  final content = meta?.getAttribute('content') ?? '';
  if (meta != null && !content.contains('viewport-fit')) meta.setAttribute('content', '$content, viewport-fit=cover');
  final probe = web.document.createElement('div') as web.HTMLElement;
  probe.style.cssText = 'position:fixed;bottom:0;visibility:hidden;padding-bottom:env(safe-area-inset-bottom)';
  web.document.body!.append(probe);
  final inset = double.tryParse(web.window.getComputedStyle(probe).paddingBottom.replaceAll('px', '')) ?? 0;
  probe.remove();
  return inset;
}
