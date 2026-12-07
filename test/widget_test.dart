import 'package:darlehensrechner/models/loan_calculation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('LoanCalculatorService', () {
    test('calculates loan amount correctly and never negative', () {
      expect(
        LoanCalculatorService.calculateLoanAmount(
          totalPurchasePrice: 350000,
          equity: 70000,
        ),
        280000,
      );
      expect(
        LoanCalculatorService.calculateLoanAmount(
          totalPurchasePrice: 200000,
          equity: 250000,
        ),
        0,
      );
    });

    test('estimates market interest rate based on income, LTV, and fixed years', () {
      final rate10HighIncome = LoanCalculatorService.estimateMarketInterestRate(
        netMonthlyIncome: 7000,
        totalPurchasePrice: 350000,
        loanAmount: 200000, // ~57% LTV
        fixedYears: 10,
      );

      final rate15LowIncome = LoanCalculatorService.estimateMarketInterestRate(
        netMonthlyIncome: 2500,
        totalPurchasePrice: 350000,
        loanAmount: 330000, // ~94% LTV
        fixedYears: 15,
      );

      expect(rate10HighIncome.totalRate, lessThan(4.0));
      expect(rate15LowIncome.totalRate, greaterThan(rate10HighIncome.totalRate));
    });

    test('calculates monthly bank rate, net rate, and remaining debt accurately', () {
      final scenario10 = LoanCalculatorService.calculateScenario(
        loanAmount: 280000,
        interestRate: 4.0,
        repaymentRate: 1.5,
        fixedYears: 10,
        monthlyRentIncome: 1100,
        nonAllocatableCosts: 120,
        netMonthlyIncome: 4500,
      );

      // Monthly bank rate = 280,000 * 5.5% / 12 = 1283.33
      expect(scenario10.monthlyBankRate, closeTo(1283.33, 0.05));
      // Monthly net rate = 1283.33 + 120 - 1100 = 303.33
      expect(scenario10.monthlyNetRate, closeTo(303.33, 0.05));
      // Remaining debt after 10 years should be significantly less than 280k
      expect(scenario10.remainingDebt, lessThan(235000));
      expect(scenario10.remainingDebt, greaterThan(220000));

      final scenario15 = LoanCalculatorService.calculateScenario(
        loanAmount: 280000,
        interestRate: 4.0,
        repaymentRate: 1.5,
        fixedYears: 15,
        monthlyRentIncome: 1100,
        nonAllocatableCosts: 120,
        netMonthlyIncome: 4500,
      );

      expect(scenario15.remainingDebt, lessThan(scenario10.remainingDebt));
    });
  });
}
