import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../l10n/l10n.dart';
import 'theme.dart';

class SIcon extends StatelessWidget {
  const SIcon(this.name, {super.key, this.size = 24, this.color});
  final String name;
  final double size;
  final Color? color;

  /// Icon keys arrive from the dashboard, so an unknown one falls back to the bell.
  static const known = {
    'home', 'quran', 'compass', 'bell', 'more', 'calendar', 'sun', 'moon', 'sunrise', 'sunset', 'mosque', 'kaaba', //
    'tasbih', 'settings', 'search', 'bookmark', 'play', 'pause', 'next', 'previous', 'volume', 'silent', 'clock',
    'location', 'download', 'check', 'plus', 'close', 'back', 'forward', 'globe', 'headphones', 'info', 'shield',
    'wifi-off', 'storage', 'star', 'share', 'text-size', 'repeat', 'heart', 'trash', 'layers'
  };

  @override
  Widget build(BuildContext context) => SvgPicture.asset('assets/icons/${known.contains(name) ? name : 'bell'}.svg',
      width: size,
      height: size,
      excludeFromSemantics: true,
      colorFilter: ColorFilter.mode(color ?? context.c.gold, BlendMode.srcIn));
}

/// Rounded card; [gold] adds the gold frame and the geometric corners of the design.
class Panel extends StatelessWidget {
  const Panel(
      {super.key, required this.child, this.padding = const EdgeInsets.all(16), this.gold = false, this.onTap, this.radius = 20});
  final Widget child;
  final EdgeInsetsGeometry padding;
  final bool gold;
  final VoidCallback? onTap;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final c = context.c, r = BorderRadius.circular(radius);
    return DecoratedBox(
      decoration: BoxDecoration(borderRadius: r, boxShadow: [
        BoxShadow(
            color: Colors.black.withValues(alpha: context.isDark ? .25 : .06), blurRadius: 12, offset: const Offset(0, 4))
      ]),
      child: Material(
        color: c.surface,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
            borderRadius: r, side: BorderSide(color: gold ? c.gold : c.border, width: gold ? 1.3 : .8)),
        child: InkWell(
          onTap: onTap,
          child: Ink(
            decoration: context.isDark
                ? BoxDecoration(
                    gradient: LinearGradient(
                        begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [c.raised.withValues(alpha: .55), c.surface]))
                : null,
            child: Stack(fit: StackFit.passthrough, children: [
              if (gold) ...const [
                PositionedDirectional(top: 0, start: 0, child: _Corner(flip: false)),
                PositionedDirectional(top: 0, end: 0, child: _Corner(flip: true)),
              ],
              Padding(padding: padding, child: child),
            ]),
          ),
        ),
      ),
    );
  }
}

class _Corner extends StatelessWidget {
  const _Corner({required this.flip});
  final bool flip;

  @override
  Widget build(BuildContext context) {
    final left = flip == (Directionality.of(context) == TextDirection.rtl);
    return ExcludeSemantics(
      child: ClipPath(
        clipper: _CornerClip(left),
        child: Opacity(
            opacity: .5,
            child: SvgPicture.asset('assets/patterns/geometric-pattern.svg',
                width: 84, height: 84, colorFilter: ColorFilter.mode(context.c.gold, BlendMode.srcIn))),
      ),
    );
  }
}

class _CornerClip extends CustomClipper<Path> {
  const _CornerClip(this.left);
  final bool left;
  @override
  Path getClip(Size s) {
    final w = s.width, h = s.height;
    return left
        ? (Path()..lineTo(w, 0)..quadraticBezierTo(w * .3, h * .3, 0, h)..close())
        : (Path()..moveTo(w, 0)..lineTo(0, 0)..quadraticBezierTo(w * .7, h * .3, w, h)..close());
  }

  @override
  bool shouldReclip(_CornerClip old) => old.left != left;
}

class RowTile extends StatelessWidget {
  const RowTile(
      {super.key, required this.title, this.icon, this.subtitle, this.trailing, this.onTap, this.value, this.leading});
  final String title;
  final String? icon, subtitle, value;
  final Widget? trailing, leading;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Panel(
        onTap: onTap,
        radius: 16,
        padding: const EdgeInsetsDirectional.fromSTEB(14, 10, 12, 10),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Row(children: [
            if (leading != null || icon != null) ...[
              leading ??
                  Container(
                      width: 42,
                      height: 42,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(color: c.gold.withValues(alpha: .14), borderRadius: BorderRadius.circular(12)),
                      child: SIcon(icon!)),
              const SizedBox(width: 12),
            ],
            Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16, height: 1.35)),
              if (subtitle != null) Text(subtitle!, style: TextStyle(color: c.muted, fontSize: 13, height: 1.4)),
            ])),
            if (value != null)
              Expanded(
                  child: Padding(
                      padding: const EdgeInsetsDirectional.only(start: 8),
                      child: Text(value!, textAlign: TextAlign.end, style: TextStyle(color: c.muted, fontSize: 14)))),
            if (trailing != null)
              trailing!
            else if (onTap != null)
              Icon(Icons.chevron_right, color: c.gold), // mirrors itself in RTL
          ]),
        ),
      ),
    );
  }
}

class SwitchTile extends StatelessWidget {
  const SwitchTile(
      {super.key, required this.title, this.subtitle, this.icon, required this.value, required this.onChanged, this.onTap});
  final String title;
  final String? subtitle, icon;
  final bool value;
  final ValueChanged<bool>? onChanged;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => MergeSemantics(
      child: RowTile(
          title: title,
          subtitle: subtitle,
          icon: icon,
          onTap: onTap ?? (onChanged == null ? null : () => onChanged!(!value)),
          trailing: Switch(value: value, onChanged: onChanged)));
}

class GoldButton extends StatelessWidget {
  const GoldButton(this.label, {super.key, required this.onPressed, this.icon});
  final String label;
  final String? icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => Opacity(
        opacity: onPressed == null ? .5 : 1,
        child: Semantics(
          button: true,
          child: Material(
            color: Colors.transparent,
            child: Ink(
              decoration: BoxDecoration(gradient: SakColors.goldGradient, borderRadius: BorderRadius.circular(18)),
              child: InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: onPressed,
                child: Container(
                    constraints: const BoxConstraints(minHeight: 52),
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                      if (icon != null) ...[SIcon(icon!, color: SakColors.ink), const SizedBox(width: 8)],
                      Flexible(
                          child: Text(label,
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: SakColors.ink, fontSize: 17, fontWeight: FontWeight.w700))),
                    ])),
              ),
            ),
          ),
        ),
      );
}

/// Round navy button used on top of photographs.
class CircleAction extends StatelessWidget {
  const CircleAction(this.icon, {super.key, required this.label, required this.onTap, this.dot = false, this.active = false});
  final String icon, label;
  final VoidCallback onTap;
  final bool dot, active;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: label,
        child: Tooltip(
          message: label,
          excludeFromSemantics: true,
          child: Material(
            color: active ? SakColors.brightGold : SakColors.navy.withValues(alpha: .88),
            shape: const CircleBorder(side: BorderSide(color: Color(0x99F4C66D))),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onTap,
              child: SizedBox.square(
                  dimension: 48,
                  child: Stack(alignment: Alignment.center, children: [
                    SIcon(icon, color: active ? SakColors.ink : SakColors.brightGold),
                    if (dot)
                      const PositionedDirectional(
                          top: 10, end: 11, child: CircleAvatar(radius: 4.5, backgroundColor: SakColors.brightGold)),
                  ])),
            ),
          ),
        ),
      );
}

/// Wordmark drawn with real text under a gold dome.
class Brand extends StatelessWidget {
  const Brand({super.key, this.slogan = true, this.scale = 1, this.onDark = true});
  final bool slogan, onDark;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final fg = onDark ? SakColors.ivory : SakColors.ink;
    return MediaQuery.withNoTextScaling(
      child: Semantics(
        label: 'سكينة Sakeenah',
        excludeSemantics: true,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          CustomPaint(size: Size(92 * scale, 50 * scale), painter: const _DomePainter()),
          Transform.translate(
            offset: Offset(0, -20 * scale),
            child: ShaderMask(
                shaderCallback: SakColors.goldGradient.createShader,
                blendMode: onDark ? BlendMode.srcIn : BlendMode.dst,
                child: Text('سكينة', style: TextStyle(fontSize: 42 * scale, height: 1.35, fontWeight: FontWeight.w700, color: fg))),
          ),
          Transform.translate(
              offset: Offset(0, -24 * scale),
              child: Text('Sakeenah', style: TextStyle(fontSize: 15 * scale, height: 1, letterSpacing: 2, color: fg))),
          if (slogan)
            Transform.translate(
                offset: Offset(0, -16 * scale),
                child: Text('رفيقك في كل صلاة', style: TextStyle(fontSize: 13 * scale, height: 1.1, color: fg))),
        ]),
      ),
    );
  }
}

class _DomePainter extends CustomPainter {
  const _DomePainter();
  @override
  void paint(Canvas canvas, Size s) {
    final w = s.width, h = s.height, rect = Offset.zero & s;
    final p = Paint()
      ..shader = SakColors.goldGradient.createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * .028
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(
        Path()
          ..moveTo(0, h)
          ..cubicTo(0, h * .62, w * .42, h * .6, w * .5, h * .32)
          ..cubicTo(w * .58, h * .6, w, h * .62, w, h),
        p);
    final r = w * .065, o = Offset(w * .5, h * .13);
    canvas.drawPath(
        Path.combine(PathOperation.difference, Path()..addOval(Rect.fromCircle(center: o, radius: r)),
            Path()..addOval(Rect.fromCircle(center: o + Offset(r * .5, -r * .25), radius: r * .85))),
        Paint()..shader = SakColors.goldGradient.createShader(rect));
  }

  @override
  bool shouldRepaint(_) => false;
}

/// Photo header with the brand, fading into the page background.
class PhotoHeader extends StatelessWidget {
  const PhotoHeader(
      {super.key, required this.image, this.height = 260, this.start, this.end, this.title, this.slogan = true, this.alignment = Alignment.center});
  final String image;
  final double height;
  final Widget? start, end;
  final String? title;
  final bool slogan;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    final c = context.c, top = MediaQuery.paddingOf(context).top;
    return SizedBox(
      height: height + top,
      child: Stack(fit: StackFit.expand, children: [
        Image.asset('assets/images/$image.webp',
            fit: BoxFit.cover,
            alignment: alignment,
            excludeFromSemantics: true,
            cacheWidth: (MediaQuery.sizeOf(context).width * MediaQuery.devicePixelRatioOf(context)).round().clamp(1, 1280)),
        DecoratedBox(
            decoration: BoxDecoration(
                gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, stops: const [
          0,
          .55,
          1
        ], colors: [
          const Color(0xB303182B), // keeps the brand legible over any photograph
          const Color(0x3303182B),
          c.bg,
        ]))),
        Positioned(
            top: top + 8,
            left: 0,
            right: 0,
            child: Column(children: [
              Brand(slogan: slogan),
              if (title != null)
                Text(title!, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: SakColors.ivory)),
            ])),
        if (start != null) PositionedDirectional(top: top + 12, start: 16, child: start!),
        if (end != null) PositionedDirectional(top: top + 12, end: 16, child: end!),
      ]),
    );
  }
}

/// Standard inner page: back button, title, and a lazily built list limited to a readable width.
class SubPage extends StatelessWidget {
  const SubPage({super.key, required this.title, required this.children, this.actions, this.bottom, this.fab});
  final String title;
  final List<Widget> children;
  final List<Widget>? actions;
  final Widget? bottom, fab;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(title), leading: const _Back(), actions: actions),
        floatingActionButton: fab,
        bottomNavigationBar:
            bottom == null ? null : SafeArea(child: Padding(padding: const EdgeInsets.fromLTRB(16, 8, 16, 12), child: bottom)),
        body: ListView.builder(
            padding: pagePadding(context), itemCount: children.length, itemBuilder: (_, i) => children[i]),
      );
}

EdgeInsets pagePadding(BuildContext context, {double top = 12}) {
  final side = ((MediaQuery.sizeOf(context).width - 640) / 2).clamp(16.0, double.infinity);
  return EdgeInsets.fromLTRB(side, top, side, 24 + MediaQuery.paddingOf(context).bottom);
}

class _Back extends StatelessWidget {
  const _Back();
  @override
  Widget build(BuildContext context) => IconButton(
      tooltip: MaterialLocalizations.of(context).backButtonTooltip,
      icon: Icon(Icons.arrow_back, color: context.c.gold),
      onPressed: () => goBack(context));
}

/// Notifications open pages with no history, so "back" then leads home.
void goBack(BuildContext context) => context.canPop() ? context.pop() : context.go('/home');

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.icon, this.action});
  final String text;
  final String? icon;
  final Widget? action;
  @override
  Widget build(BuildContext context) => Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 10),
      child: Row(children: [
        if (icon != null) ...[SIcon(icon!), const SizedBox(width: 8)],
        Expanded(
            child: Semantics(header: true, child: Text(text, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)))),
        ?action,
      ]));
}

class Note extends StatelessWidget {
  const Note(this.text, {super.key, this.icon = 'info', this.action, this.onAction});
  final String text, icon;
  final String? action;
  final VoidCallback? onAction;
  @override
  Widget build(BuildContext context) => Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Panel(
          radius: 16,
          padding: const EdgeInsets.all(14),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            SIcon(icon, size: 22),
            const SizedBox(width: 10),
            Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(text, style: TextStyle(color: context.c.muted, fontSize: 14, height: 1.6)),
              if (action != null)
                TextButton(
                    style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(48, 44)),
                    onPressed: onAction,
                    child: Text(action!, style: const TextStyle(fontWeight: FontWeight.w700))),
            ])),
          ])));
}

class EmptyState extends StatelessWidget {
  const EmptyState(this.text, {super.key, this.icon = 'info'});
  final String text, icon;
  @override
  Widget build(BuildContext context) => Padding(
      padding: const EdgeInsets.all(40),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        SIcon(icon, size: 48),
        const SizedBox(height: 14),
        Text(text, textAlign: TextAlign.center, style: TextStyle(color: context.c.muted)),
      ]));
}

/// Single choice list in a bottom sheet.
Future<T?> choose<T>(BuildContext context, String title, Map<T, String> options, T current) => showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * .8, maxWidth: 640),
    builder: (x) => SafeArea(
        child: ListView(shrinkWrap: true, children: [
          Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(title, textAlign: TextAlign.center, style: Theme.of(x).textTheme.titleMedium)),
          for (final e in options.entries)
            ListTile(
                selected: e.key == current,
                title: Text(e.value),
                trailing: e.key == current ? const SIcon('check') : null,
                onTap: () => Navigator.pop(x, e.key)),
        ])));

/// Minutes after midnight, shown as a clock time in the user's own format.
String clock(BuildContext context, int minute) =>
    TimeOfDay(hour: minute ~/ 60 % 24, minute: minute % 60).format(context);

void toast(BuildContext context, String text) => ScaffoldMessenger.of(context)
  ..hideCurrentSnackBar()
  ..showSnackBar(SnackBar(content: Text(text)));

Future<bool> confirm(BuildContext context, String text, String action) async =>
    await showDialog<bool>(
        context: context,
        builder: (x) => AlertDialog(content: Text(text), actions: [
              TextButton(onPressed: () => Navigator.pop(x, false), child: Text(x.tr('إلغاء', 'Cancel'))),
              TextButton(onPressed: () => Navigator.pop(x, true), child: Text(action)),
            ])) ??
    false;
