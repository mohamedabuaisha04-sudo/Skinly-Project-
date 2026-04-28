import 'package:flutter/material.dart';

import '../../core/resources/ColorsManager.dart';
import '../../core/resources/RoutesManager.dart';
import '../../l10n/app_localizations.dart';

class PremiumPaymentDetailsScreen extends StatefulWidget {
  const PremiumPaymentDetailsScreen({super.key});

  @override
  State<PremiumPaymentDetailsScreen> createState() => _PremiumPaymentDetailsScreenState();
}

class _PremiumPaymentDetailsScreenState extends State<PremiumPaymentDetailsScreen> {
  final TextEditingController _cardholderController = TextEditingController(text: 'Ahmed Mohamed');
  final TextEditingController _cardNumberController = TextEditingController(text: '1234 5678 9012 3456');
  final TextEditingController _expiryController = TextEditingController();
  final TextEditingController _cvvController = TextEditingController();

  String _method = 'visa';

  @override
  void dispose() {
    _cardholderController.dispose();
    _cardNumberController.dispose();
    _expiryController.dispose();
    _cvvController.dispose();
    super.dispose();
  }

  bool get _visaReady {
    return _cardholderController.text.trim().isNotEmpty &&
        _cardNumberController.text.trim().isNotEmpty &&
        _expiryController.text.trim().isNotEmpty &&
        _cvvController.text.trim().isNotEmpty;
  }

  void _openSuccess(String methodLabel) {
    Navigator.pushNamed(
      context,
      RoutesManager.PremiumSuccessScreen,
      arguments: methodLabel,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: ColorsManager.greenColor,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Container(
              constraints: const BoxConstraints(maxWidth: 360),
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 20),
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: BorderRadius.circular(28),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        l10n.t('payment.title'),
                        style: TextStyle(
                          color: theme.textTheme.bodyLarge?.color,
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l10n.t('payment.subtitle'),
                    style: TextStyle(color: theme.textTheme.bodySmall?.color),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _MethodCard(
                          selected: _method == 'visa',
                          icon: Icons.credit_card_outlined,
                          title: l10n.t('payment.visa_card'),
                          onTap: () => setState(() => _method = 'visa'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _MethodCard(
                          selected: _method == 'wallet',
                          icon: Icons.account_balance_wallet_outlined,
                          title: l10n.t('payment.mobile_wallet'),
                          onTap: () => setState(() => _method = 'wallet'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  if (_method == 'visa') ...[
                    _InputField(
                      controller: _cardholderController,
                      label: l10n.t('payment.cardholder_name'),
                      icon: Icons.person_outline,
                    ),
                    const SizedBox(height: 12),
                    _InputField(
                      controller: _cardNumberController,
                      label: l10n.t('payment.card_number'),
                      icon: Icons.credit_card,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _InputField(
                            controller: _expiryController,
                            label: l10n.t('payment.expiry_date'),
                            icon: Icons.date_range_outlined,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _InputField(
                            controller: _cvvController,
                            label: l10n.t('payment.cvv'),
                            icon: Icons.lock_outline,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    _SecureBox(message: l10n.t('payment.secure_info')),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _visaReady
                            ? () {
                                _openSuccess('Visa Card');
                              }
                            : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: ColorsManager.greenColor,
                          foregroundColor: Colors.white,
                          minimumSize: const Size.fromHeight(52),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: Text(l10n.t('payment.pay_199')),
                      ),
                    ),
                  ] else ...[
                    _SecureBox(message: l10n.t('payment.wallet_notice')),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pushNamed(context, RoutesManager.PremiumWalletScreen);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: ColorsManager.greenColor,
                          foregroundColor: Colors.white,
                          minimumSize: const Size.fromHeight(52),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: Text(l10n.t('payment.continue_wallet')),
                      ),
                    ),
                  ],
                  const SizedBox(height: 14),
                  _OrderSummary(method: _method == 'visa' ? 'Visa Card' : 'Mobile Wallet'),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MethodCard extends StatelessWidget {
  final bool selected;
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  const _MethodCard({
    required this.selected,
    required this.icon,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final borderColor = selected ? ColorsManager.greenColor : Theme.of(context).dividerColor;
    final backgroundColor = selected ? const Color(0xFFEAF8F4) : Theme.of(context).cardColor;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 10),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: borderColor, width: selected ? 1.4 : 1),
        ),
        child: Column(
          children: [
            Icon(icon, color: selected ? ColorsManager.greenColor : ColorsManager.textFieldFocusedColor),
            const SizedBox(height: 8),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: selected ? ColorsManager.greenColor : Theme.of(context).textTheme.bodyMedium?.color,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InputField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final IconData icon;

  const _InputField({required this.controller, required this.label, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(color: Theme.of(context).textTheme.bodySmall?.color)),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          decoration: InputDecoration(
            prefixIcon: Icon(icon, size: 20),
            filled: true,
            fillColor: Theme.of(context).brightness == Brightness.dark ? const Color(0xFF101010) : Colors.white,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
          ),
        ),
      ],
    );
  }
}

class _SecureBox extends StatelessWidget {
  final String message;

  const _SecureBox({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF2FF),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          const Icon(Icons.lock_outline, color: Color(0xFF3366FF)),
          const SizedBox(width: 10),
          Expanded(child: Text(message, style: const TextStyle(color: Color(0xFF3355AA)))),
        ],
      ),
    );
  }
}

class _OrderSummary extends StatelessWidget {
  final String method;

  const _OrderSummary({required this.method});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark ? const Color(0xFF111111) : const Color(0xFFF7F8FB),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppLocalizations.of(context).t('premium.summary.plan'),
                  style: TextStyle(color: Theme.of(context).textTheme.bodySmall?.color),
                ),
                const SizedBox(height: 8),
                Text(
                  AppLocalizations.of(context).t('premium.summary.billing'),
                  style: TextStyle(color: Theme.of(context).textTheme.bodySmall?.color),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              const Text('199 EGP', style: TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              Text(method == 'Visa Card' ? 'Monthly' : 'Monthly'),
            ],
          ),
        ],
      ),
    );
  }
}
