import 'package:flutter/material.dart';

import '../../models/payment_method.dart';

class PaymentMethodsSettingsScreen extends StatelessWidget {
  const PaymentMethodsSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Payment Methods')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Text(
              'These payment methods are available when adding an expense.',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 16),
            Card(
              child: Column(
                children: PaymentMethod.values.map((m) {
                  return ListTile(
                    leading: Icon(m.icon),
                    title: Text(m.label),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
