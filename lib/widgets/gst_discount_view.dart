import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../logic/gst_discount_logic.dart';
import '../theme/calculator_theme.dart';

/// Built-in GST & Discount calculator with quick presets and instant summary.
class GstDiscountView extends StatefulWidget {
  const GstDiscountView({super.key});

  @override
  State<GstDiscountView> createState() => _GstDiscountViewState();
}

class _GstDiscountViewState extends State<GstDiscountView> {
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _customRateController = TextEditingController(
    text: '18',
  );

  GstToolMode _mode = GstToolMode.addGst;
  double _rate = 18.0;

  static const List<double> _gstPresets = [5, 12, 18, 28];
  static const List<double> _discountPresets = [5, 10, 15, 20, 25, 50];

  @override
  void dispose() {
    _amountController.dispose();
    _customRateController.dispose();
    super.dispose();
  }

  double get _amount =>
      double.tryParse(_amountController.text.replaceAll(',', '').trim()) ?? 0.0;

  List<double> get _presets =>
      _mode == GstToolMode.discount ? _discountPresets : _gstPresets;

  void _selectMode(GstToolMode mode) {
    if (_mode == mode) return;
    HapticFeedback.lightImpact();
    setState(() {
      _mode = mode;
      final defaultRate = mode == GstToolMode.discount ? 10.0 : 18.0;
      _rate = defaultRate;
      _customRateController.text = defaultRate.toStringAsFixed(0);
    });
  }

  void _selectPreset(double preset) {
    HapticFeedback.lightImpact();
    setState(() {
      _rate = preset;
      _customRateController.text = preset % 1 == 0
          ? preset.toStringAsFixed(0)
          : preset.toString();
    });
  }

  Future<void> _copyTotal(String value) async {
    await Clipboard.setData(ClipboardData(text: value));
    HapticFeedback.lightImpact();
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          duration: const Duration(milliseconds: 1600),
          content: Text('Copied total "$value"'),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final palette = CalculatorTheme.paletteOf(context);
    final result = calculateGstOrDiscount(
      amount: _amount,
      ratePercent: _rate,
      mode: _mode,
    );
    final isGst = _mode != GstToolMode.discount;
    final totalFormatted = formatToolAmount(result.totalAmount);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Mode chips: Add GST / Remove GST / Discount.
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: palette.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: palette.surfaceBorder),
            ),
            child: Row(
              children: [
                for (final mode in GstToolMode.values)
                  Expanded(
                    child: GestureDetector(
                      key: Key('gst_mode_${mode.name}'),
                      onTap: () => _selectMode(mode),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 160),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: _mode == mode
                              ? palette.accent
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          mode.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: _mode == mode
                                ? palette.onAccent
                                : palette.displaySecondaryText,
                            fontSize: 12.5,
                            fontWeight: _mode == mode
                                ? FontWeight.w700
                                : FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Amount input.
          Text(
            _mode == GstToolMode.removeGst
                ? 'Gross Amount (Incl. GST)'
                : 'Base Amount',
            style: TextStyle(
              color: palette.displaySecondaryText,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            key: const Key('gst_amount_input'),
            controller: _amountController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,4}')),
            ],
            style: TextStyle(
              color: palette.displayPrimaryText,
              fontSize: 24,
              fontWeight: FontWeight.w600,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
            decoration: InputDecoration(
              hintText: '0.00',
              hintStyle: TextStyle(
                color: palette.displaySecondaryText.withValues(alpha: 0.5),
              ),
              prefixIcon: Icon(
                Icons.payments_outlined,
                color: palette.accent,
              ),
              suffixIcon: _amountController.text.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Clear amount',
                      icon: const Icon(Icons.close_rounded, size: 20),
                      onPressed: () {
                        HapticFeedback.lightImpact();
                        setState(_amountController.clear);
                      },
                    ),
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 18),

          // Quick rate presets + custom % field.
          Text(
            isGst ? 'GST Rate (%)' : 'Discount Rate (%)',
            style: TextStyle(
              color: palette.displaySecondaryText,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final preset in _presets)
                GestureDetector(
                  key: Key('gst_preset_${preset.toStringAsFixed(0)}'),
                  onTap: () => _selectPreset(preset),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 140),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: (_rate - preset).abs() < 1e-6
                          ? palette.accent
                          : palette.surfaceElevated,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: (_rate - preset).abs() < 1e-6
                            ? palette.accent
                            : palette.surfaceBorder,
                      ),
                    ),
                    child: Text(
                      '${preset.toStringAsFixed(0)}%',
                      style: TextStyle(
                        color: (_rate - preset).abs() < 1e-6
                            ? palette.onAccent
                            : palette.displayPrimaryText,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            key: const Key('gst_custom_rate_input'),
            controller: _customRateController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
            ],
            style: TextStyle(
              color: palette.displayPrimaryText,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
            decoration: InputDecoration(
              labelText: 'Custom percentage',
              labelStyle: TextStyle(color: palette.displaySecondaryText),
              suffixText: '%',
              suffixStyle: TextStyle(
                color: palette.accent,
                fontWeight: FontWeight.w700,
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
            ),
            onChanged: (value) {
              final parsed = double.tryParse(value.trim());
              setState(() => _rate = parsed ?? 0.0);
            },
          ),
          const SizedBox(height: 22),

          // Instant Breakdown Card.
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: palette.surface,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: palette.surfaceBorder),
            ),
            child: Column(
              children: [
                _BreakdownRow(
                  label: _mode == GstToolMode.discount
                      ? 'Original Price'
                      : 'Net Amount',
                  value: formatToolAmount(result.netAmount),
                  valueKey: const Key('gst_net_value'),
                  palette: palette,
                ),
                const SizedBox(height: 12),
                _BreakdownRow(
                  label: isGst
                      ? 'GST (${_formatRate(result.ratePercent)}%)'
                      : 'Discount (${_formatRate(result.ratePercent)}%)',
                  value:
                      '${_mode == GstToolMode.discount ? '−' : '+'}${formatToolAmount(result.adjustmentAmount)}',
                  valueKey: const Key('gst_adjustment_value'),
                  palette: palette,
                  highlightColor: palette.accent,
                ),
                if (isGst) ...[
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'CGST ${_formatRate(result.ratePercent / 2)}% / SGST ${_formatRate(result.ratePercent / 2)}%',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: palette.displaySecondaryText.withValues(
                              alpha: 0.85,
                            ),
                            fontSize: 12,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${formatToolAmount(result.adjustmentAmount / 2)} each',
                        style: TextStyle(
                          color: palette.displaySecondaryText.withValues(
                            alpha: 0.85,
                          ),
                          fontSize: 12,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                ],
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: Divider(color: palette.surfaceBorder, height: 1),
                ),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _mode == GstToolMode.discount
                                ? 'Final Price'
                                : 'Total Amount',
                            style: TextStyle(
                              color: palette.displaySecondaryText,
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 4),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              totalFormatted,
                              key: const Key('gst_total_value'),
                              style: TextStyle(
                                color: palette.displayPrimaryText,
                                fontSize: 30,
                                fontWeight: FontWeight.w700,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton.filledTonal(
                      tooltip: 'Copy total',
                      style: IconButton.styleFrom(
                        backgroundColor: palette.accentSoft,
                        foregroundColor: palette.accent,
                      ),
                      onPressed: () => _copyTotal(totalFormatted),
                      icon: const Icon(Icons.copy_rounded, size: 20),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatRate(double r) {
    if (r % 1 == 0) return r.toStringAsFixed(0);
    return r.toStringAsFixed(2).replaceAll(RegExp(r'0+$'), '');
  }
}

class _BreakdownRow extends StatelessWidget {
  const _BreakdownRow({
    required this.label,
    required this.value,
    required this.palette,
    this.valueKey,
    this.highlightColor,
  });

  final String label;
  final String value;
  final CalculatorPalette palette;
  final Key? valueKey;
  final Color? highlightColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: palette.displaySecondaryText,
              fontSize: 14.5,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          value,
          key: valueKey,
          style: TextStyle(
            color: highlightColor ?? palette.displayPrimaryText,
            fontSize: 16.5,
            fontWeight: FontWeight.w600,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}
