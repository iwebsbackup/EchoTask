import 'package:material_ui/material_ui.dart';

import '../theme/tokens.dart';

/// Push [page] on the root navigator.
Future<T?> go<T>(BuildContext context, Widget page) {
  return Navigator.of(context)
      .push<T>(MaterialPageRoute<T>(builder: (_) => page));
}

/// Card footer: 1px top border + 4px top padding.
class CardFooter extends StatelessWidget {
  const CardFooter({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(top: 4),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: C.outlineVariant)),
      ),
      child: child,
    );
  }
}

class StatCard extends StatelessWidget {
  const StatCard(this.label, this.value, this.color, {super.key});
  final String label;
  final String value;
  final Color color;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: C.surfaceLowest,
        borderRadius: BorderRadius.circular(R.md),
        border: Border.all(color: C.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 4,
        children: [
          Text(label, style: T.labelSm.copyWith(color: C.onSurfaceVariant)),
          Text(value, style: T.headlineLg.copyWith(color: color)),
        ],
      ),
    );
  }
}

/// Section heading with optional trailing text-link.
class SectionHeader extends StatelessWidget {
  const SectionHeader(
    this.title, {
    super.key,
    this.action,
    this.onAction,
    this.icon,
  });
  final String title;
  final String? action;
  final VoidCallback? onAction;
  final IconData? icon;
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(child: Text(title, style: T.titleLg)),
        if (action != null)
          InkWell(
            onTap: onAction,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 4,
                children: [
                  if (icon != null) Icon(icon, size: 16, color: C.primary),
                  Text(action!, style: T.labelMd.copyWith(color: C.primary)),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class MicFab extends StatelessWidget {
  const MicFab({super.key, required this.onTap});
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final inset = MediaQuery.of(context).padding.bottom;
    return Positioned(
      right: 20,
      bottom: 96 + inset,
      child: Material(
        color: C.primary,
        elevation: 6,
        shadowColor: Colors.black45,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: const SizedBox(
            width: 48,
            height: 48,
            child: Icon(Icons.mic, size: 22, color: C.onPrimary),
          ),
        ),
      ),
    );
  }
}
