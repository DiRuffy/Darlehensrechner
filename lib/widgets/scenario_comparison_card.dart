import 'package:material_ui/material_ui.dart';

import '../models/loan_calculation.dart';
import '../utils/formatters.dart';

/// Eine Spalte im Vergleich (1 %, 1,5 % oder 2 % Rückzahlung).
class ScenarioComparisonCard extends StatelessWidget {
  const ScenarioComparisonCard({
    super.key,
    required this.scenario,
    required this.badgeLabel,
    required this.extraCosts,
    required this.rent,
    this.highlight = false,
  });

  final RepaymentScenario scenario;
  final String badgeLabel;
  final double extraCosts;
  final double rent;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final isPlus = scenario.monthlyNetRate <= 0;
    final amount = scenario.monthlyNetRate.abs();
    final good = const Color(0xFF047857);
    final bad = const Color(0xFFB91C1C);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: highlight ? const Color(0xFF2563EB) : const Color(0xFFE2E8F0),
          width: highlight ? 2 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            decoration: const BoxDecoration(
              color: Color(0xFFF8FAFC),
              borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    '${GermanFormatters.percent1(scenario.repaymentRate)} zurückzahlen',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE2E8F0),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    badgeLabel,
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF334155),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Draufzahlen / Plus
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: isPlus
                        ? const Color(0xFFECFDF5)
                        : const Color(0xFFFEF2F2),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isPlus
                          ? const Color(0xFFA7F3D0)
                          : const Color(0xFFFECACA),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isPlus ? 'Monatlich Plus' : 'Monatlich Draufzahlen',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: isPlus ? good : bad,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${isPlus ? '+' : '−'} ${GermanFormatters.euroExact(amount)}',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          color: isPlus ? good : bad,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        isPlus
                            ? 'Das bleibt dir jeden Monat übrig.'
                            : 'Das musst du jeden Monat aus eigener Tasche zahlen.',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                _Row(
                  label: 'Rate an die Bank',
                  value: GermanFormatters.euroExact(scenario.monthlyBankRate),
                ),
                const SizedBox(height: 6),
                _Row(
                  label: '+ Eigene Kosten (z. B. Hausverwaltung)',
                  value: GermanFormatters.euroExact(extraCosts),
                ),
                const SizedBox(height: 6),
                _Row(
                  label: '− Miete, die du bekommst',
                  value: GermanFormatters.euroExact(rent),
                  valueColor: good,
                ),
                const Divider(height: 24, color: Color(0xFFE2E8F0)),
                Text(
                  'Noch offen nach ${scenario.fixedYears} Jahren',
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF475569),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  GermanFormatters.euroWhole(scenario.remainingDebt),
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF1E3A8A),
                  ),
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: scenario.repaidProgress,
                    minHeight: 8,
                    backgroundColor: const Color(0xFFE2E8F0),
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      Color(0xFF2563EB),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${GermanFormatters.percent1(scenario.repaidProgress * 100)} vom Kredit sind dann bezahlt',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF64748B),
                  ),
                ),
                const Divider(height: 24, color: Color(0xFFE2E8F0)),
                _Row(
                  label: 'Davon abbezahlt (${scenario.fixedYears} J.)',
                  value: GermanFormatters.euroWhole(scenario.totalPrincipalPaid),
                  valueColor: good,
                ),
                const SizedBox(height: 6),
                _Row(
                  label: 'Gezahlte Zinsen (${scenario.fixedYears} J.)',
                  value: GermanFormatters.euroWhole(scenario.totalInterestPaid),
                ),
                const SizedBox(height: 6),
                _Row(
                  label: 'Kredit ganz abbezahlt nach',
                  value: scenario.loanAmount <= 0
                      ? '0 Jahren'
                      : 'ca. ${scenario.estimatedTotalYears.toStringAsFixed(1).replaceAll('.', ',')} Jahren',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.label,
    required this.value,
    this.valueColor,
  });

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Flexible(
          child: Text(
            label,
            style: const TextStyle(fontSize: 13, color: Color(0xFF475569)),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          value,
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
            color: valueColor ?? const Color(0xFF0F172A),
          ),
        ),
      ],
    );
  }
}
