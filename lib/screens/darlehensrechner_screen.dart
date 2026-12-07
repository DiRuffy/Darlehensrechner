import 'package:material_ui/material_ui.dart';

import '../models/loan_calculation.dart';
import '../utils/formatters.dart';
import '../widgets/currency_input_field.dart';
import '../widgets/scenario_comparison_card.dart';

class DarlehensrechnerScreen extends StatefulWidget {
  const DarlehensrechnerScreen({super.key});

  @override
  State<DarlehensrechnerScreen> createState() => _DarlehensrechnerScreenState();
}

class _DarlehensrechnerScreenState extends State<DarlehensrechnerScreen> {
  static const double _defaultIncome = 4500;
  static const double _defaultPrice = 270000;
  static const double _defaultEquity = 54000;
  static const double _defaultRent = 900;
  static const double _defaultCosts = 120;
  static const double _defaultUtilities = 250;

  double _netMonthlyIncome = _defaultIncome;
  double _totalPurchasePrice = _defaultPrice;
  double _equity = _defaultEquity;
  double _monthlyRentIncome = _defaultRent;
  double _nonAllocatableCosts = _defaultCosts;
  double _utilityCosts = _defaultUtilities;

  bool get _selfUse => _monthlyRentIncome <= 0;
  double get _totalOwnCosts =>
      _nonAllocatableCosts + (_selfUse ? _utilityCosts : 0);

  int _fixedYears = 10;
  bool _isCustomInterestRate = false;
  double _interestRate = 4.0;

  late final TextEditingController _netIncomeCtrl;
  late final TextEditingController _purchasePriceCtrl;
  late final TextEditingController _equityCtrl;
  late final TextEditingController _rentIncomeCtrl;
  late final TextEditingController _nonAllocatableCtrl;
  late final TextEditingController _utilityCtrl;
  late final TextEditingController _interestRateCtrl;

  static const List<double> _repaymentRates = [1.0, 1.5, 2.0];
  static const List<String> _scenarioBadges = [
    'Kleinste Rate',
    'Mittelweg',
    'Schnell fertig',
  ];

  @override
  void initState() {
    super.initState();
    _netIncomeCtrl = TextEditingController(
        text: GermanFormatters.plainWhole(_netMonthlyIncome));
    _purchasePriceCtrl = TextEditingController(
        text: GermanFormatters.plainWhole(_totalPurchasePrice));
    _equityCtrl =
        TextEditingController(text: GermanFormatters.plainWhole(_equity));
    _rentIncomeCtrl = TextEditingController(
        text: GermanFormatters.plainWhole(_monthlyRentIncome));
    _nonAllocatableCtrl = TextEditingController(
        text: GermanFormatters.plainWhole(_nonAllocatableCosts));
    _utilityCtrl = TextEditingController(
        text: GermanFormatters.plainWhole(_utilityCosts));
    _interestRate = _computeMarketRate().totalRate;
    _interestRateCtrl = TextEditingController(
        text: GermanFormatters.plainDecimal2(_interestRate));
  }

  @override
  void dispose() {
    _netIncomeCtrl.dispose();
    _purchasePriceCtrl.dispose();
    _equityCtrl.dispose();
    _rentIncomeCtrl.dispose();
    _nonAllocatableCtrl.dispose();
    _utilityCtrl.dispose();
    _interestRateCtrl.dispose();
    super.dispose();
  }

  double get _loanAmount => LoanCalculatorService.calculateLoanAmount(
        totalPurchasePrice: _totalPurchasePrice,
        equity: _equity,
      );

  MarketRateEstimate _computeMarketRate() {
    return LoanCalculatorService.estimateMarketInterestRate(
      netMonthlyIncome: _netMonthlyIncome,
      totalPurchasePrice: _totalPurchasePrice,
      loanAmount: _loanAmount,
      fixedYears: _fixedYears,
    );
  }

  void _syncAutoInterestRateIfEnabled() {
    if (!_isCustomInterestRate) {
      _interestRate = _computeMarketRate().totalRate;
      _interestRateCtrl.text = GermanFormatters.plainDecimal2(_interestRate);
    }
  }

  void _resetDefaults() {
    setState(() {
      _netMonthlyIncome = _defaultIncome;
      _totalPurchasePrice = _defaultPrice;
      _equity = _defaultEquity;
      _monthlyRentIncome = _defaultRent;
      _nonAllocatableCosts = _defaultCosts;
      _utilityCosts = _defaultUtilities;
      _utilityCtrl.text = GermanFormatters.plainWhole(_utilityCosts);
      _fixedYears = 10;
      _isCustomInterestRate = false;
      _netIncomeCtrl.text = GermanFormatters.plainWhole(_netMonthlyIncome);
      _purchasePriceCtrl.text =
          GermanFormatters.plainWhole(_totalPurchasePrice);
      _equityCtrl.text = GermanFormatters.plainWhole(_equity);
      _rentIncomeCtrl.text = GermanFormatters.plainWhole(_monthlyRentIncome);
      _nonAllocatableCtrl.text =
          GermanFormatters.plainWhole(_nonAllocatableCosts);
      _syncAutoInterestRateIfEnabled();
    });
  }

  @override
  Widget build(BuildContext context) {
    final marketEstimate = _computeMarketRate();
    final effectiveRate =
        _isCustomInterestRate ? _interestRate : marketEstimate.totalRate;

    final scenarios = _repaymentRates
        .map(
          (rate) => LoanCalculatorService.calculateScenario(
            loanAmount: _loanAmount,
            interestRate: effectiveRate,
            repaymentRate: rate,
            fixedYears: _fixedYears,
            monthlyRentIncome: _monthlyRentIncome,
            nonAllocatableCosts: _totalOwnCosts,
            netMonthlyIncome: _netMonthlyIncome,
          ),
        )
        .toList();

    final equityRatio = _totalPurchasePrice > 0
        ? ((_equity / _totalPurchasePrice) * 100.0).clamp(0.0, 100.0)
        : 0.0;

    final width = MediaQuery.sizeOf(context).width;
    final pad = width < 600 ? 12.0 : 20.0;

    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(child: _buildHeader(width < 600)),
          SliverPadding(
            padding: EdgeInsets.symmetric(horizontal: pad, vertical: 20),
            sliver: SliverToBoxAdapter(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1180),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final isWide = constraints.maxWidth >= 860;
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _buildIncomeAndInterestSection(
                            isWide: isWide,
                            marketEstimate: marketEstimate,
                            effectiveRate: effectiveRate,
                          ),
                          const SizedBox(height: 16),
                          _buildPurchaseAndLoanSection(
                            isWide: isWide,
                            ltvPercent: marketEstimate.ltvPercent,
                            equityRatio: equityRatio,
                          ),
                          const SizedBox(height: 16),
                          _buildRentAndCostsSection(isWide: isWide),
                          const SizedBox(height: 24),
                          _buildComparisonHeader(),
                          const SizedBox(height: 14),
                          _buildThreeColumnComparison(
                            isWide: isWide,
                            scenarios: scenarios,
                          ),
                          const SizedBox(height: 28),
                          _buildFooterNote(),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(bool compact) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF0F172A), Color(0xFF1E3A8A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      padding: EdgeInsets.symmetric(
          horizontal: compact ? 14 : 20, vertical: compact ? 16 : 24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1180),
          child: Row(
            children: [
              const Icon(Icons.home_rounded, color: Colors.white, size: 30),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Kreditrechner für dein Haus oder deine Wohnung',
                      style: TextStyle(
                        fontSize: compact ? 18 : 24,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      'Finde heraus, was dich jeden Monat kostet – oder was dir bleibt.',
                      style: TextStyle(fontSize: 13, color: Color(0xFFCBD5E1)),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Alles zurücksetzen',
                onPressed: _resetDefaults,
                icon: const Icon(Icons.refresh_rounded, color: Colors.white),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _twoCols(bool isWide, Widget a, Widget b, {int fa = 1, int fb = 1}) {
    if (isWide) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(flex: fa, child: a),
          const SizedBox(width: 24),
          Expanded(flex: fb, child: b),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [a, const SizedBox(height: 18), b],
    );
  }

  Widget _buildIncomeAndInterestSection({
    required bool isWide,
    required MarketRateEstimate marketEstimate,
    required double effectiveRate,
  }) {
    final incomeField = CurrencyInputField(
      label: 'Dein Gehalt (netto, pro Monat)',
      helperText:
          'Alles, was bei dir nach Steuern ankommt. Daraus schätzen wir die Zinsen.',
      controller: _netIncomeCtrl,
      prefixIcon: Icons.payments_outlined,
      highlightBorder: true,
      onChanged: (val) => setState(() {
        _netMonthlyIncome = GermanFormatters.parseNumber(val);
        _syncAutoInterestRateIfEnabled();
      }),
      onFormatOnBlur: () {
        _netIncomeCtrl.text = GermanFormatters.plainWhole(_netMonthlyIncome);
      },
    );

    final interestControls = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            const Text(
              'Zinsen pro Jahr',
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1E293B),
              ),
            ),
            if (_isCustomInterestRate)
              TextButton(
                onPressed: () => setState(() {
                  _isCustomInterestRate = false;
                  _syncAutoInterestRateIfEnabled();
                }),
                style: TextButton.styleFrom(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(
                  'Zurück zu üblichen Zinsen (${GermanFormatters.percent2(marketEstimate.totalRate)})',
                  style: const TextStyle(fontSize: 12),
                ),
              )
            else
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFDBEAFE),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: const Text(
                  'Automatisch geschätzt',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1D4ED8),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            SizedBox(
              width: 110,
              child: TextField(
                controller: _interestRateCtrl,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF0F172A),
                ),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: const Color(0xFFF8FAFC),
                  suffixText: '%',
                  contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
                  ),
                ),
                onChanged: (val) {
                  final parsed = GermanFormatters.parseNumber(val);
                  if (parsed > 0 && parsed <= 15) {
                    setState(() {
                      _isCustomInterestRate = true;
                      _interestRate = parsed;
                    });
                  }
                },
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Slider(
                value: effectiveRate.clamp(1.0, 8.0),
                min: 1.0,
                max: 8.0,
                divisions: 140,
                label: GermanFormatters.percent2(effectiveRate),
                onChanged: (val) {
                  final rounded = (val * 20).round() / 20.0;
                  setState(() {
                    _isCustomInterestRate = true;
                    _interestRate = rounded;
                    _interestRateCtrl.text =
                        GermanFormatters.plainDecimal2(rounded);
                  });
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          'Üblich sind aktuell ca. ${GermanFormatters.percent2(marketEstimate.baseRate)} bei $_fixedYears Jahren fester Laufzeit. '
          'Mit deinem Gehalt und deinem Eigenkapital schätzen wir ${GermanFormatters.percent2(marketEstimate.totalRate)}. '
          'Du kannst den Wert jederzeit selbst ändern.',
          style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
        ),
      ],
    );

    return _SectionCard(
      title: '1. Dein Gehalt & die Zinsen',
      icon: Icons.account_balance_rounded,
      child: _twoCols(isWide, incomeField, interestControls, fa: 5, fb: 6),
    );
  }

  Widget _buildYearsToggle() {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: const Color(0xFFE2E8F0),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _TogglePill(
            label: '10 Jahre',
            selected: _fixedYears == 10,
            onTap: () => setState(() {
              _fixedYears = 10;
              _syncAutoInterestRateIfEnabled();
            }),
          ),
          _TogglePill(
            label: '15 Jahre',
            selected: _fixedYears == 15,
            onTap: () => setState(() {
              _fixedYears = 15;
              _syncAutoInterestRateIfEnabled();
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildPurchaseAndLoanSection({
    required bool isWide,
    required double ltvPercent,
    required double equityRatio,
  }) {
    final purchaseField = CurrencyInputField(
      label: 'Was kostet alles zusammen?',
      helperText:
          'Kaufpreis plus Nebenkosten (Notar, Steuer, Makler). Das sind meist ca. 10 % extra.',
      controller: _purchasePriceCtrl,
      prefixIcon: Icons.home_work_outlined,
      onChanged: (val) => setState(() {
        _totalPurchasePrice = GermanFormatters.parseNumber(val);
        _syncAutoInterestRateIfEnabled();
      }),
      onFormatOnBlur: () {
        _purchasePriceCtrl.text =
            GermanFormatters.plainWhole(_totalPurchasePrice);
      },
    );

    final equityField = CurrencyInputField(
      label: 'Wie viel eigenes Geld bringst du mit?',
      helperText:
          'Eigenkapital – das sind ${GermanFormatters.percent1(equityRatio)} vom Gesamtpreis.',
      controller: _equityCtrl,
      prefixIcon: Icons.savings_outlined,
      onChanged: (val) => setState(() {
        _equity = GermanFormatters.parseNumber(val);
        _syncAutoInterestRateIfEnabled();
      }),
      onFormatOnBlur: () {
        _equityCtrl.text = GermanFormatters.plainWhole(_equity);
      },
    );

    final loanBox = Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFEFF6FF), Color(0xFFDBEAFE)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF93C5FD)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'So viel Kredit brauchst du',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1E40AF),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            GermanFormatters.euroWhole(_loanAmount),
            style: const TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.w800,
              color: Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Das ist der Rest, den die Bank dir leiht (${GermanFormatters.percent1(ltvPercent)} vom Preis).',
            style: const TextStyle(fontSize: 12, color: Color(0xFF334155)),
          ),
        ],
      ),
    );

    return _SectionCard(
      title: '2. Kaufpreis, eigenes Geld & Kredit',
      icon: Icons.real_estate_agent_outlined,
      child: isWide
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: purchaseField),
                const SizedBox(width: 20),
                Expanded(child: equityField),
                const SizedBox(width: 20),
                Expanded(child: loanBox),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                purchaseField,
                const SizedBox(height: 16),
                equityField,
                const SizedBox(height: 16),
                loanBox,
              ],
            ),
    );
  }

  Widget _buildRentAndCostsSection({required bool isWide}) {
    final rentField = CurrencyInputField(
      label: 'Miete, die du bekommst (pro Monat)',
      helperText: 'Nur die Kaltmiete. Wohnst du selbst drin? Dann 0 eintragen.',
      controller: _rentIncomeCtrl,
      prefixIcon: Icons.key_outlined,
      onChanged: (val) => setState(() {
        _monthlyRentIncome = GermanFormatters.parseNumber(val);
      }),
      onFormatOnBlur: () {
        _rentIncomeCtrl.text = GermanFormatters.plainWhole(_monthlyRentIncome);
      },
    );

    final costsField = CurrencyInputField(
      label: 'Kosten, die du selbst tragen musst (pro Monat)',
      helperText:
          'Zum Beispiel Hausverwaltung oder Rücklage für Reparaturen. Die kann der Mieter nicht zahlen. Üblich: 120 €.',
      controller: _nonAllocatableCtrl,
      prefixIcon: Icons.build_circle_outlined,
      onChanged: (val) => setState(() {
        _nonAllocatableCosts = GermanFormatters.parseNumber(val);
      }),
      onFormatOnBlur: () {
        _nonAllocatableCtrl.text =
            GermanFormatters.plainWhole(_nonAllocatableCosts);
      },
    );

    final utilityField = CurrencyInputField(
      label: 'Nebenkosten fürs Wohnen (pro Monat)',
      helperText:
          'Weil du selbst einziehst: Heizung, Wasser, Müll usw. Üblich: 250 €. Du kannst den Wert ändern.',
      controller: _utilityCtrl,
      prefixIcon: Icons.water_drop_outlined,
      onChanged: (val) => setState(() {
        _utilityCosts = GermanFormatters.parseNumber(val);
      }),
      onFormatOnBlur: () {
        _utilityCtrl.text = GermanFormatters.plainWhole(_utilityCosts);
      },
    );

    return _SectionCard(
      title: '3. Miete & Kosten',
      icon: Icons.receipt_long_outlined,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _twoCols(isWide, rentField, costsField),
          if (_selfUse) ...[
            const SizedBox(height: 18),
            utilityField,
          ],
        ],
      ),
    );
  }

  Widget _buildComparisonHeader() {
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 12,
      runSpacing: 10,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Ergebnis: Was bleibt am Monatsende?',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: Color(0xFF0F172A),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              'Du kannst pro Jahr 1 %, 1,5 % oder 2 % vom Kredit zurückzahlen. '
              'Mehr zurückzahlen = höhere Rate, aber du bist früher schuldenfrei. '
              'Die Zinsen sind für $_fixedYears Jahre festgeschrieben.',
              style: const TextStyle(fontSize: 13, color: Color(0xFF64748B)),
            ),
          ],
        ),
        _buildYearsToggle(),
      ],
    );
  }

  Widget _buildThreeColumnComparison({
    required bool isWide,
    required List<RepaymentScenario> scenarios,
  }) {
    final cards = List.generate(scenarios.length, (i) {
      return ScenarioComparisonCard(
        scenario: scenarios[i],
        badgeLabel: _scenarioBadges[i],
        extraCosts: _totalOwnCosts,
        rent: _monthlyRentIncome,
        highlight: i == 1,
      );
    });

    if (isWide) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: cards[0]),
          const SizedBox(width: 18),
          Expanded(child: cards[1]),
          const SizedBox(width: 18),
          Expanded(child: cards[2]),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        cards[0],
        const SizedBox(height: 14),
        cards[1],
        const SizedBox(height: 14),
        cards[2],
      ],
    );
  }

  Widget _buildFooterNote() {
    return const Padding(
      padding: EdgeInsets.only(bottom: 16),
      child: Text(
        'Hinweis: Alle Zahlen sind nur eine grobe Orientierung und keine Beratung. '
        'Die Zinsen richten sich nach aktuellen üblichen Werten für Baukredite in Deutschland. '
        'Deine Bank kann andere Angebote machen.',
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.icon,
    required this.child,
  });

  final String title;
  final IconData icon;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    return Container(
      padding: EdgeInsets.all(compact ? 16 : 22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: const Color(0xFF2563EB)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF0F172A),
                  ),
                ),
              ),
            ],
          ),
          const Divider(height: 26, color: Color(0xFFE2E8F0)),
          child,
        ],
      ),
    );
  }
}

class _TogglePill extends StatelessWidget {
  const _TogglePill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        decoration: BoxDecoration(
          color: selected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color:
                selected ? const Color(0xFF1D4ED8) : const Color(0xFF475569),
          ),
        ),
      ),
    );
  }
}
