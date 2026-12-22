import 'package:material_ui/material_ui.dart';

import '../theme/tokens.dart';

/// Bordered, tappable surface (cards, buttons, chips).
class Box extends StatelessWidget {
  const Box({
    super.key,
    required this.child,
    this.color = C.surfaceLowest,
    this.borderColor = C.outlineVariant,
    this.borderWidth = 1,
    this.radius = R.md,
    this.padding = EdgeInsets.zero,
    this.onTap,
  });

  final Widget child;
  final Color color;
  final Color? borderColor;
  final double borderWidth;
  final double radius;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final inner = Padding(padding: padding, child: child);
    return Material(
      color: color,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radius),
        side: borderColor == null
            ? BorderSide.none
            : BorderSide(color: borderColor!, width: borderWidth),
      ),
      child: onTap == null ? inner : InkWell(onTap: onTap, child: inner),
    );
  }
}

class Pill extends StatelessWidget {
  const Pill(
    this.label, {
    super.key,
    required this.bg,
    required this.fg,
    this.style,
    this.padding = const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
  });
  final String label;
  final Color bg;
  final Color fg;
  final TextStyle? style;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(R.full),
      ),
      child: Text(label, style: (style ?? T.labelSm).copyWith(color: fg)),
    );
  }
}

(Color, Color) priorityColors(String p) {
  switch (p) {
    case 'Urgent':
      return (C.errorContainer, C.onErrorContainer);
    case 'High':
      return (C.warningContainer, C.onWarningContainer);
    default:
      return (C.surfaceContainer, C.onSurfaceVariant);
  }
}

(Color, Color) statusColors(String s) {
  switch (s) {
    case 'Acknowledged':
    case 'Forwarded':
      return (C.infoContainer, C.onInfoContainer);
    case 'Pending':
      return (C.warningContainer, C.onWarningContainer);
    case 'In Progress':
      return (C.surfaceHigh, C.onSurface);
    case 'Completed':
      return (C.successContainer, C.onSuccessContainer);
    case 'Overdue':
      return (C.errorContainer, C.onErrorContainer);
    default: // New
      return (C.secondaryContainer, C.onSecondaryContainer);
  }
}

class PriorityPill extends StatelessWidget {
  const PriorityPill(this.priority, {super.key, this.label});
  final String priority;
  final String? label;
  @override
  Widget build(BuildContext context) {
    final c = priorityColors(priority);
    return Pill(label ?? priority, bg: c.$1, fg: c.$2);
  }
}

class StatusPill extends StatelessWidget {
  const StatusPill(this.status, {super.key, this.label, this.padding});
  final String status;
  final String? label;
  final EdgeInsetsGeometry? padding;
  @override
  Widget build(BuildContext context) {
    final c = statusColors(status);
    return Pill(
      label ?? status,
      bg: c.$1,
      fg: c.$2,
      padding:
          padding ?? const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    );
  }
}

class Avatar extends StatelessWidget {
  const Avatar(this.asset, {super.key, this.size = 40, this.border = false});
  final String asset;
  final double size;
  final bool border;

  @override
  Widget build(BuildContext context) {
    if (!asset.startsWith('assets/')) {
      return CircleAvatar(
        radius: size / 2,
        backgroundColor: C.secondaryContainer,
        child: Text(
          asset.isEmpty ? '?' : asset[0].toUpperCase(),
          style: TextStyle(
            color: C.onSecondaryContainer,
            fontSize: size * 0.45,
          ),
        ),
      );
    }
    final img = ClipOval(
      child: Image.asset(
        asset,
        width: size,
        height: size,
        fit: BoxFit.cover,
        cacheWidth: 256,
      ),
    );
    if (!border) return img;
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: C.outlineVariant),
      ),
      child: img,
    );
  }
}

/// Sticky-style top bar: 1px bottom border, safe-area aware.
class EchoHeader extends StatelessWidget {
  const EchoHeader({
    super.key,
    required this.left,
    this.right,
    this.bottom,
    this.divider = false,
  });
  final bool divider;
  final Widget left;
  final Widget? right;
  final Widget? bottom;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.of(context).padding.top;
    return Container(
      decoration: BoxDecoration(
        color: C.surface,
        border: divider
            ? const Border(bottom: BorderSide(color: C.outlineVariant))
            : null,
      ),
      padding: EdgeInsets.fromLTRB(12, 12 + top, 12, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          Row(
            spacing: 12,
            children: [
              Expanded(child: left),
              if (right != null) right!,
            ],
          ),
          if (bottom != null) bottom!,
        ],
      ),
    );
  }
}

/// 40x40 square icon button used in headers.
class IconBox extends StatelessWidget {
  const IconBox(this.icon, {super.key, this.onTap, this.dot = false});
  final IconData icon;
  final VoidCallback? onTap;
  final bool dot;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 40,
      height: 40,
      child: Box(
        radius: R.full,
        onTap: onTap,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Icon(icon, size: 24, color: C.onSurface),
            if (dot)
              Positioned(
                top: 6,
                right: 6,
                child: Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: C.accent,
                    shape: BoxShape.circle,
                    border: Border.all(color: C.surfaceLowest, width: 2),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class BackBox extends StatelessWidget {
  const BackBox({super.key, this.onTap});
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => IconBox(
    Icons.arrow_back,
    onTap: onTap ?? () => Navigator.of(context).maybePop(),
  );
}

class CountBadge extends StatelessWidget {
  const CountBadge(this.text, {super.key});
  final String text;
  @override
  Widget build(BuildContext context) => Pill(
    text,
    bg: C.secondaryContainer,
    fg: C.onSecondaryContainer,
    style: T.monoSm,
  );
}

class PlayCircle extends StatelessWidget {
  const PlayCircle({
    super.key,
    this.size = 32,
    this.bg = C.primary,
    this.fg = C.onPrimary,
    this.icon = Icons.play_arrow,
    this.iconSize,
    this.onTap,
  });
  final double size;
  final Color bg;
  final Color fg;
  final IconData icon;
  final double? iconSize;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: bg,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: size,
          height: size,
          child: Icon(icon, size: iconSize ?? size * 0.6, color: fg),
        ),
      ),
    );
  }
}

const List<double> kWavePattern = [
  8,
  20,
  12,
  24,
  16,
  8,
  20,
  12,
  16,
  8,
  20,
  12,
  24,
  16,
  8,
  12,
  20,
  16,
];

/// Waveform bars. Fixed bar list, or [fill] to fill available width.
class Waveform extends StatelessWidget {
  const Waveform({
    super.key,
    this.bars = kWavePattern,
    this.count = 12,
    this.active = 0,
    this.activeColor = C.primary,
    this.inactiveColor = C.outlineVariant,
    this.height = 24,
    this.fill = false,
    this.center = false,
    this.shift = 0,
  });

  final List<double> bars;
  final int count;
  final int active;
  final Color activeColor;
  final Color inactiveColor;
  final double height;
  final bool fill;
  final bool center;
  final int shift;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: LayoutBuilder(
        builder: (context, c) {
          final n = fill
              ? (((c.maxWidth.isFinite ? c.maxWidth : 200) + 4) / 8).floor()
              : count;
          final bar = <Widget>[];
          for (var i = 0; i < n; i++) {
            if (i > 0) bar.add(const SizedBox(width: 4));
            final h = bars[(i + shift) % bars.length]
                .clamp(2.0, height)
                .toDouble();
            bar.add(
              Container(
                width: 4,
                height: h,
                decoration: BoxDecoration(
                  color: i < active ? activeColor : inactiveColor,
                  borderRadius: BorderRadius.circular(R.full),
                ),
              ),
            );
          }
          return Row(
            mainAxisAlignment: center
                ? MainAxisAlignment.center
                : MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: bar,
          );
        },
      ),
    );
  }
}

class EchoButton extends StatelessWidget {
  const EchoButton(
    this.label, {
    super.key,
    this.icon,
    this.onTap,
    this.bg = C.primary,
    this.fg = C.onPrimary,
    this.borderColor,
    this.radius = R.md,
    this.padding = const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
    this.style,
    this.iconSize = 20,
    this.leading,
  });
  final Widget? leading;
  final String label;
  final IconData? icon;
  final VoidCallback? onTap;
  final Color bg;
  final Color fg;
  final Color? borderColor;
  final double radius;
  final EdgeInsetsGeometry padding;
  final TextStyle? style;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    return Box(
      color: bg,
      borderColor: borderColor,
      radius: radius,
      onTap: onTap,
      padding: padding,
      child: Center(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 8,
          children: [
            if (leading != null) leading!,
            if (icon != null) Icon(icon, size: iconSize, color: fg),
            Flexible(
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: (style ?? T.labelLg).copyWith(color: fg),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class FilterPill extends StatelessWidget {
  const FilterPill(
    this.label, {
    super.key,
    required this.selected,
    this.onTap,
    this.style,
  });
  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    return Box(
      color: selected ? C.primary : C.surfaceLowest,
      borderColor: selected ? null : C.outlineVariant,
      radius: R.full,
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Text(
        label,
        style: (style ?? T.labelMd).copyWith(
          color: selected ? C.onPrimary : C.onSurfaceVariant,
        ),
      ),
    );
  }
}

/// Horizontal scrolling row of chips.
class ChipRow extends StatelessWidget {
  const ChipRow({super.key, required this.children});
  final List<Widget> children;
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(spacing: 8, children: children),
    );
  }
}

class SearchField extends StatelessWidget {
  const SearchField({
    super.key,
    required this.hint,
    this.controller,
    this.onChanged,
    this.autofocus = false,
  });
  final String hint;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final b = OutlineInputBorder(
      borderRadius: BorderRadius.circular(R.sm),
      borderSide: const BorderSide(color: C.outlineVariant),
    );
    return TextField(
      controller: controller,
      onChanged: onChanged,
      autofocus: autofocus,
      style: T.bodyMd,
      cursorColor: C.primary,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: T.bodyMd.copyWith(color: C.onSurfaceVariant),
        filled: true,
        fillColor: C.surfaceLowest,
        isDense: true,
        prefixIcon: const Icon(
          Icons.search,
          size: 20,
          color: C.onSurfaceVariant,
        ),
        prefixIconConstraints: const BoxConstraints(
          minWidth: 40,
          minHeight: 40,
        ),
        contentPadding: const EdgeInsets.fromLTRB(0, 10, 12, 10),
        border: b,
        enabledBorder: b,
        focusedBorder: b.copyWith(
          borderSide: const BorderSide(color: C.primary, width: 1.5),
        ),
      ),
    );
  }
}

/// Modal card used for confirmations.
Future<T?> showEchoDialog<T>(BuildContext context, Widget child) {
  return showDialog<T>(
    context: context,
    barrierColor: C.onSurface.withValues(alpha: 0.5),
    builder: (_) => Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16),
      backgroundColor: C.surfaceLowest,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(R.lg),
        side: const BorderSide(color: C.outlineVariant),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 384),
        child: Padding(padding: const EdgeInsets.all(24), child: child),
      ),
    ),
  );
}

/// Success confirmation content (check icon, title, message, CTA).
class SuccessDialogBody extends StatelessWidget {
  const SuccessDialogBody({
    super.key,
    required this.title,
    required this.message,
    required this.cta,
    required this.onCta,
  });
  final String title;
  final InlineSpan message;
  final String cta;
  final VoidCallback onCta;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 12,
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: const BoxDecoration(
            color: C.successContainer,
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.check_circle_outline,
            size: 24,
            color: C.onSuccessContainer,
          ),
        ),
        Text(title, style: T.headlineMd, textAlign: TextAlign.center),
        Text.rich(
          message,
          textAlign: TextAlign.center,
          style: T.bodyMd.copyWith(color: C.onSurfaceVariant),
        ),
        SizedBox(
          width: double.infinity,
          child: EchoButton(
            cta,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            onTap: onCta,
          ),
        ),
      ],
    );
  }
}

/// Selectable person row (radio style) used in recipient pickers.
class PersonRadioRow extends StatelessWidget {
  const PersonRadioRow({
    super.key,
    required this.name,
    required this.subtitle,
    required this.avatar,
    required this.selected,
    required this.onTap,
  });
  final String name;
  final String subtitle;
  final String avatar;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Box(
      borderColor: selected ? C.primary : C.outlineVariant,
      borderWidth: selected ? 2 : 1,
      onTap: onTap,
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Avatar(avatar, size: 40),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: T.titleMd),
                Text(
                  subtitle,
                  style: T.bodySm.copyWith(color: C.onSurfaceVariant),
                ),
              ],
            ),
          ),
          Icon(
            selected ? Icons.check_circle : Icons.radio_button_unchecked,
            size: 24,
            color: selected ? C.primary : C.outline,
          ),
        ],
      ),
    );
  }
}

/// Page scroll body with standard 16px margins.
class PageBody extends StatelessWidget {
  const PageBody({
    super.key,
    required this.children,
    this.bottom = 24,
    this.spacing = 24,
  });
  final List<Widget> children;
  final double bottom;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(12, 12, 12, bottom),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: spacing,
        children: children,
      ),
    );
  }
}

class EmptyNote extends StatelessWidget {
  const EmptyNote(this.text, {super.key});
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 32),
    child: Center(
      child: Text(text, style: T.bodyMd.copyWith(color: C.onSurfaceVariant)),
    ),
  );
}