import 'package:expens_manage/core/basic_import.dart';
import 'package:material_ui/material_ui.dart';

/// Custom 4x5 calculator keypad displayed below the transaction form.
class TxKeypadGrid extends StatelessWidget {
  /// Creates a [TxKeypadGrid].
  const TxKeypadGrid({
    super.key,
    required this.hasOperator,
    required this.typeAccent,
    required this.onKeyTap,
    required this.onClearAll,
  });

  final bool hasOperator;
  final Color typeAccent;
  final ValueChanged<String> onKeyTap;
  final VoidCallback onClearAll;

  static const List<List<String>> _rows = <List<String>>[
    <String>['7', '8', '9', '÷'],
    <String>['4', '5', '6', '×'],
    <String>['1', '2', '3', '−'],
    <String>['.', '0', '⌫', '+'],
  ];

  static const Set<String> _operators = <String>{'÷', '×', '−', '+'};

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        ..._rows.map((List<String> row) {
          return Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.xxs),
            child: Row(
              children: row.map((String key) {
                final isOperator = _operators.contains(key);
                return _KeypadKey(
                  label: key,
                  bgColor: isOperator
                      ? scheme.surfaceContainer
                      : scheme.surfaceContainerLow,
                  fgColor: isOperator ? typeAccent : scheme.onSurface,
                  onTap: () => onKeyTap(key),
                  onLongPress: key == '⌫' ? onClearAll : null,
                );
              }).toList(),
            ),
          );
        }),
        Row(
          children: <Widget>[
            _KeypadKey(
              label: 'C',
              bgColor: scheme.surfaceContainer,
              fgColor: scheme.onSurfaceVariant,
              onTap: onClearAll,
            ),
            _KeypadKey(
              label: '00',
              bgColor: scheme.surfaceContainerLow,
              fgColor: scheme.onSurface,
              onTap: () => onKeyTap('00'),
            ),
            _KeypadKey(
              label: '=',
              flex: 2,
              bgColor: hasOperator
                  ? typeAccent
                  : typeAccent.withValues(alpha: 0.14),
              fgColor: hasOperator ? AppColors.onColor(typeAccent) : typeAccent,
              side: BorderSide(
                color: hasOperator
                    ? typeAccent
                    : typeAccent.withValues(alpha: 0.35),
              ),
              onTap: () => onKeyTap('='),
            ),
          ],
        ),
      ],
    );
  }
}

class _KeypadKey extends StatelessWidget {
  const _KeypadKey({
    required this.label,
    required this.onTap,
    this.onLongPress,
    this.flex = 1,
    this.bgColor,
    this.fgColor,
    this.side,
  });

  final String label;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final int flex;
  final Color? bgColor;
  final Color? fgColor;
  final BorderSide? side;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    const keyHeight = 40.0;

    return Expanded(
      flex: flex,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppDimens.s3),
        child: Material(
          color: bgColor ?? scheme.surfaceContainerLow,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
            side: side ?? BorderSide(color: scheme.outlineVariant),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            onLongPress: onLongPress,
            child: SizedBox(
              height: keyHeight,
              child: Center(
                child: Text(
                  label,
                  style: context.fontSemiBold16.copyWith(
                    color: fgColor ?? scheme.onSurface,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
