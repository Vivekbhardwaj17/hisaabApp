import 'package:flutter/material.dart';

enum PaymentMethod {
  cash,
  upi,
  creditCard,
  debitCard,
  netBanking,
  wallet,
  other,
}

extension PaymentMethodX on PaymentMethod {
  String get label {
    switch (this) {
      case PaymentMethod.cash:
        return 'Cash';
      case PaymentMethod.upi:
        return 'UPI';
      case PaymentMethod.creditCard:
        return 'Credit Card';
      case PaymentMethod.debitCard:
        return 'Debit Card';
      case PaymentMethod.netBanking:
        return 'Net Banking';
      case PaymentMethod.wallet:
        return 'Wallet';
      case PaymentMethod.other:
        return 'Other';
    }
  }

  IconData get icon {
    switch (this) {
      case PaymentMethod.cash:
        return Icons.payments_outlined;
      case PaymentMethod.upi:
        return Icons.qr_code_scanner;
      case PaymentMethod.creditCard:
        return Icons.credit_card;
      case PaymentMethod.debitCard:
        return Icons.credit_score;
      case PaymentMethod.netBanking:
        return Icons.account_balance;
      case PaymentMethod.wallet:
        return Icons.account_balance_wallet_outlined;
      case PaymentMethod.other:
        return Icons.more_horiz;
    }
  }

  static PaymentMethod fromLabel(String label) {
    return PaymentMethod.values.firstWhere(
      (e) => e.label == label,
      orElse: () => PaymentMethod.other,
    );
  }
}
