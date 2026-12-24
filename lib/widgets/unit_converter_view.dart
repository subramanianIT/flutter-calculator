import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../logic/unit_converter_logic.dart';
import '../models/unit_conversion.dart';
import '../theme/calculator_theme.dart';

/// Instant two-way unit converter supporting Length, Weight, Temperature, and
/// Digital Storage.
class UnitConverterView extends StatefulWidget {
  const UnitConverterView({super.key});

  @override
  State<UnitConverterView> createState() => _UnitConverterViewState();
}

class _UnitConverterViewState extends State<UnitConverterView> {
  final TextEditingController _fromController = TextEditingController(
    text: '1',
  );
  final TextEditingController _toController = TextEditingController();

  UnitCategory _category = UnitCategory.length;
  late UnitDefinition _fromUnit;
  late UnitDefinition _toUnit;
  bool _editingFrom = true;

  @override
  void initState() {
    super.initState();
    _initCategory(UnitCategory.length);
  }

  @override
  void dispose() {
    _fromController.dispose();
    _toController.dispose();
    super.dispose();
  }

  void _initCategory(UnitCategory category) {
    final units = UnitCatalog.unitsFor(category);
    _category = category;
    switch (category) {
      case UnitCategory.length:
        _fromUnit = units[3]; // km
        _toUnit = units[2]; // m
      case UnitCategory.weight:
        _fromUnit = units[2]; // kg
        _toUnit = units[1]; // g
      case UnitCategory.temperature:
        _fromUnit = units[0]; // °C
        _toUnit = units[1]; // °F
      case UnitCategory.digitalStorage:
        _fromUnit = units[3]; // GB
        _toUnit = units[2]; // MB
    }
    _fromController.text = '1';
    _editingFrom = true;
    _recalculate();
  }

  void _recalculate() {
    if (_editingFrom) {
      final raw = _fromController.text.trim();
      final val = double.tryParse(raw);
      if (raw.isEmpty || val == null) {
        _toController.text = '';
        return;
      }
      final converted = convertUnit(value: val, from: _fromUnit, to: _toUnit);
      _toController.text = formatConvertedValue(converted);
    } else {
      final raw = _toController.text.trim();
      final val = double.tryParse(raw);
      if (raw.isEmpty || val == null) {
        _fromController.text = '';
        return;
      }
      final converted = convertUnit(value: val, from: _toUnit, to: _fromUnit);
      _fromController.text = formatConvertedValue(converted);
    }
  }

  void _swapUnits() {
    HapticFeedback.lightImpact();
    setState(() {
      final temp = _fromUnit;
      _fromUnit = _toUnit;
      _toUnit = temp;
      _editingFrom = true;
      _recalculate();
    });
  }

  Future<void> _copyValue(String text, String unitSymbol) async {
    if (text.trim().isEmpty) return;
    await Clipboard.setData(ClipboardData(text: '$text $unitSymbol'));
    HapticFeedback.lightImpact();
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          duration: const Duration(milliseconds: 1600),
          content: Text('Copied "$text $unitSymbol"'),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final palette = CalculatorTheme.paletteOf(context);
    final units = UnitCatalog.unitsFor(_category);
    final oneUnitFactor = formatConvertedValue(
      convertUnit(value: 1, from: _fromUnit, to: _toUnit),
    );

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Category chips.
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            child: Row(
              children: [
                for (var i = 0; i < UnitCategory.values.length; i++) ...[
                  if (i > 0) const SizedBox(width: 8),
                  _CategoryChip(
                    category: UnitCategory.values[i],
                    selected: _category == UnitCategory.values[i],
                    palette: palette,
                    onTap: () {
                      HapticFeedback.lightImpact();
                      setState(() => _initCategory(UnitCategory.values[i]));
                    },
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 18),

          // FROM unit card.
          _UnitCard(
            keyLabel: 'converter_from_input',
            title: 'From',
            controller: _fromController,
            units: units,
            selectedUnit: _fromUnit,
            allowNegative: _category == UnitCategory.temperature,
            palette: palette,
            isActive: _editingFrom,
            onUnitChanged: (unit) {
              if (unit == null) return;
              setState(() {
                _fromUnit = unit;
                _recalculate();
              });
            },
            onValueChanged: (_) {
              setState(() {
                _editingFrom = true;
                _recalculate();
              });
            },
            onCopy: () => _copyValue(_fromController.text, _fromUnit.symbol),
          ),

          // Swap button centered between the two unit cards.
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Center(
              child: IconButton.filled(
                key: const Key('converter_swap_button'),
                tooltip: 'Swap units',
                style: IconButton.styleFrom(
                  backgroundColor: palette.accent,
                  foregroundColor: palette.onAccent,
                  minimumSize: const Size(48, 48),
                ),
                onPressed: _swapUnits,
                icon: const Icon(Icons.swap_vert_rounded, size: 24),
              ),
            ),
          ),

          // TO unit card.
          _UnitCard(
            keyLabel: 'converter_to_input',
            title: 'To',
            controller: _toController,
            units: units,
            selectedUnit: _toUnit,
            allowNegative: _category == UnitCategory.temperature,
            palette: palette,
            isActive: !_editingFrom,
            onUnitChanged: (unit) {
              if (unit == null) return;
              setState(() {
                _toUnit = unit;
                _recalculate();
              });
            },
            onValueChanged: (_) {
              setState(() {
                _editingFrom = false;
                _recalculate();
              });
            },
            onCopy: () => _copyValue(_toController.text, _toUnit.symbol),
          ),
          const SizedBox(height: 16),

          // Formula pill.
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: palette.accentSoft,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.info_outline_rounded,
                  size: 16,
                  color: palette.accent,
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    '1 ${_fromUnit.symbol} = $oneUnitFactor ${_toUnit.symbol}'
                    '${_category == UnitCategory.digitalStorage ? ' (1024-based)' : ''}',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: palette.accent,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
    required this.category,
    required this.selected,
    required this.palette,
    required this.onTap,
  });

  final UnitCategory category;
  final bool selected;
  final CalculatorPalette palette;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      key: Key('converter_cat_${category.name}'),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: selected ? palette.accent : palette.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? palette.accent : palette.surfaceBorder,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              category.icon,
              size: 16,
              color: selected ? palette.onAccent : palette.displaySecondaryText,
            ),
            const SizedBox(width: 6),
            Text(
              category.label,
              style: TextStyle(
                color: selected ? palette.onAccent : palette.displayPrimaryText,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _UnitCard extends StatelessWidget {
  const _UnitCard({
    required this.keyLabel,
    required this.title,
    required this.controller,
    required this.units,
    required this.selectedUnit,
    required this.allowNegative,
    required this.palette,
    required this.isActive,
    required this.onUnitChanged,
    required this.onValueChanged,
    required this.onCopy,
  });

  final String keyLabel;
  final String title;
  final TextEditingController controller;
  final List<UnitDefinition> units;
  final UnitDefinition selectedUnit;
  final bool allowNegative;
  final CalculatorPalette palette;
  final bool isActive;
  final ValueChanged<UnitDefinition?> onUnitChanged;
  final ValueChanged<String> onValueChanged;
  final VoidCallback onCopy;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: isActive ? palette.accent : palette.surfaceBorder,
          width: isActive ? 1.5 : 1.0,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                title,
                style: TextStyle(
                  color: palette.displaySecondaryText,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              IconButton(
                tooltip: 'Copy value',
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 30, minHeight: 30),
                icon: Icon(
                  Icons.copy_rounded,
                  size: 16,
                  color: palette.displaySecondaryText,
                ),
                onPressed: onCopy,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                flex: 3,
                child: TextField(
                  key: Key(keyLabel),
                  controller: controller,
                  keyboardType: TextInputType.numberWithOptions(
                    decimal: true,
                    signed: allowNegative,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(
                      allowNegative
                          ? RegExp(r'^-?\d*\.?\d*')
                          : RegExp(r'^\d*\.?\d*'),
                    ),
                  ],
                  style: TextStyle(
                    color: palette.displayPrimaryText,
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                  decoration: InputDecoration(
                    hintText: '0',
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(color: palette.surfaceBorder),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(color: palette.surfaceBorder),
                    ),
                  ),
                  onChanged: onValueChanged,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    color: palette.surfaceElevated,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: palette.surfaceBorder),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<UnitDefinition>(
                      value: selectedUnit,
                      isExpanded: true,
                      dropdownColor: palette.surface,
                      style: TextStyle(
                        color: palette.displayPrimaryText,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                      ),
                      iconEnabledColor: palette.accent,
                      items: [
                        for (final unit in units)
                          DropdownMenuItem(
                            value: unit,
                            child: Text(
                              '${unit.symbol} · ${unit.name}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                      ],
                      selectedItemBuilder: (context) => [
                        for (final unit in units)
                          Align(
                            alignment: Alignment.centerLeft,
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                unit.symbol,
                                maxLines: 1,
                                style: TextStyle(
                                  color: palette.accent,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                      ],
                      onChanged: onUnitChanged,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
