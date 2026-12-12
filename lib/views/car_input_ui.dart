import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../app_style.dart';

class CarInputUi extends StatefulWidget {
  const CarInputUi({super.key});

  @override
  State<CarInputUi> createState() => _CarInputUiState();
}

class _CarInputUiState extends State<CarInputUi> {
  static const _terms = [24, 36, 48, 60, 72, 84];
  static const _labelStyle =
      TextStyle(fontSize: 13, fontWeight: FontWeight.w500);
  static final _amountPattern = RegExp(
    r'^(?:(?:[0-9]+|[0-9]{1,3}(?:,[0-9]{3})+)(?:\.[0-9]*)?|\.[0-9]+)$',
  );

  final _price = TextEditingController();
  final _downPayment = TextEditingController();
  final _interest = TextEditingController();
  final _scrollController = ScrollController();
  final _resultKey = GlobalKey();

  int _months = _terms.first;
  double? _installment;

  @override
  void dispose() {
    _price.dispose();
    _downPayment.dispose();
    _interest.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  double? _readAmount(TextEditingController controller) {
    final text = controller.text.trim();
    if (!_amountPattern.hasMatch(text)) return null;

    final value = double.tryParse(text.replaceAll(',', ''));
    return value != null && value.isFinite ? value : null;
  }

  void _showWarning(String message) {
    ScaffoldMessenger.of(context)
      ..removeCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), backgroundColor: Colors.red),
      );
  }

  void _calculate() {
    FocusScope.of(context).unfocus();

    final price = _readAmount(_price);
    if (price == null || price <= 0) {
      _showWarning(
        _price.text.trim().isEmpty
            ? 'กรุณาป้อนราคารถ'
            : 'กรุณาป้อนราคารถให้ถูกต้อง',
      );
      return;
    }

    final downPaymentPercent = _readAmount(_downPayment);
    if (downPaymentPercent == null || downPaymentPercent > 100) {
      _showWarning(
        _downPayment.text.trim().isEmpty
            ? 'กรุณาป้อนจำนวนเงินดาวน์'
            : 'กรุณาป้อนจำนวนเงินดาวน์ระหว่าง 0 ถึง 100%',
      );
      return;
    }

    final interestPercent = _readAmount(_interest);
    if (interestPercent == null) {
      _showWarning(
        _interest.text.trim().isEmpty
            ? 'กรุณาป้อนดอกเบี้ย'
            : 'กรุณาป้อนดอกเบี้ยให้ถูกต้อง',
      );
      return;
    }

    final downPayment = price * (downPaymentPercent / 100);
    final principal = price - downPayment;
    final totalInterest = principal * (interestPercent / 100) * (_months / 12);
    final installment = (principal + totalInterest) / _months;
    if (!installment.isFinite) {
      _showWarning('กรุณาตรวจสอบจำนวนเงินและดอกเบี้ย');
      return;
    }

    ScaffoldMessenger.of(context).removeCurrentSnackBar();
    setState(() => _installment = installment);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final resultContext = _resultKey.currentContext;
      if (resultContext == null) return;

      Scrollable.ensureVisible(
        resultContext,
        alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  void _clearResult() {
    if (_installment != null) {
      setState(() => _installment = null);
    }
  }

  void _reset() {
    FocusScope.of(context).unfocus();
    ScaffoldMessenger.of(context).removeCurrentSnackBar();
    _price.clear();
    _downPayment.clear();
    _interest.clear();
    setState(() {
      _months = _terms.first;
      _installment = null;
    });
    _scrollController.jumpTo(0);
  }

  @override
  Widget build(BuildContext context) {
    final installment = _installment;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: navy,
        foregroundColor: Colors.white,
        scrolledUnderElevation: 0,
        centerTitle: true,
        systemOverlayStyle: SystemUiOverlayStyle.light,
        title: const Text(appTitle, style: TextStyle(fontSize: 20)),
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          controller: _scrollController,
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.fromLTRB(36, 36, 36, 32),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    appTitle,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 22),
                  Image.asset(carImage, width: 112, height: 112),
                  const SizedBox(height: 22),
                  _numberField(
                    controller: _price,
                    label: 'ราคารถ (บาท)',
                    hint: 'เช่น 1,299,990.00  879,000.00',
                  ),
                  const SizedBox(height: 12),
                  _numberField(
                    controller: _downPayment,
                    label: 'จำนวนเงินดาวน์ (%)',
                    hint: 'เช่น 15, 20',
                  ),
                  const SizedBox(height: 12),
                  const Text('ระยะเวลาผ่อน (เดือน)', style: _labelStyle),
                  _termRow(_terms.take(3)),
                  const SizedBox(height: 8),
                  _termRow(_terms.skip(3)),
                  const SizedBox(height: 12),
                  _numberField(
                    controller: _interest,
                    label: 'ดอกเบี้ย (ร้อยละต่อปี)',
                    hint: 'เช่น 1.99, 2.89',
                    last: true,
                  ),
                  const SizedBox(height: 22),
                  _actionButton('คำนวณ', navy, _calculate),
                  const SizedBox(height: 6),
                  _actionButton('ยกเลิก', resetOrange, _reset),
                  if (installment != null) _result(installment),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _numberField({
    required TextEditingController controller,
    required String label,
    required String hint,
    bool last = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ExcludeSemantics(child: Text(label, style: _labelStyle)),
        Semantics(
          label: label,
          child: TextField(
            controller: controller,
            style: const TextStyle(fontSize: 14),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            textInputAction: last ? TextInputAction.done : TextInputAction.next,
            onChanged: (_) => _clearResult(),
            onSubmitted: last ? (_) => _calculate() : null,
            decoration: InputDecoration(
              hintText: hint,
              constraints: const BoxConstraints(minHeight: 52),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(5),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 14,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _termRow(Iterable<int> terms) {
    return Row(
      spacing: 18,
      children: [
        for (final term in terms)
          Expanded(
            child: Semantics(
              selected: _months == term,
              child: FilledButton(
                onPressed: () {
                  if (_months == term) return;
                  setState(() {
                    _months = term;
                    _installment = null;
                  });
                },
                style: FilledButton.styleFrom(
                  backgroundColor:
                      _months == term ? navy : const Color(0xFFEDEDED),
                  foregroundColor:
                      _months == term ? Colors.white : const Color(0xFF3D3D3D),
                  minimumSize: const Size(0, 42),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  textStyle: const TextStyle(fontSize: 13),
                ),
                child: Text('$term'),
              ),
            ),
          ),
      ],
    );
  }

  Widget _actionButton(String label, Color color, VoidCallback onPressed) {
    return FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(46),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(7)),
        textStyle: const TextStyle(fontSize: 13),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      child: Text(label),
    );
  }

  Widget _result(double installment) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      key: _resultKey,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 20),
        Text(
          'ผลค่างวดรถ',
          textAlign: TextAlign.center,
          style: textTheme.headlineSmall,
        ),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 16),
          decoration: BoxDecoration(
            color: navy,
            borderRadius: BorderRadius.circular(9),
          ),
          child: Column(
            children: [
              const Text('ค่างวดรถ', style: TextStyle(color: Colors.white)),
              Text(
                installment.toStringAsFixed(2),
                textAlign: TextAlign.center,
                style: textTheme.displaySmall?.copyWith(color: Colors.white),
              ),
              const Text('บาท/เดือน', style: TextStyle(color: Colors.white)),
            ],
          ),
        ),
      ],
    );
  }
}
