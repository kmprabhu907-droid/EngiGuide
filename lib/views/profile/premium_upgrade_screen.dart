import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/app_theme.dart';
import '../../providers/user_provider.dart';
import '../../services/monetization_service.dart';
import '../../widgets/custom_card.dart';

class PremiumUpgradeScreen extends StatefulWidget {
  const PremiumUpgradeScreen({super.key});

  @override
  State<PremiumUpgradeScreen> createState() => _PremiumUpgradeScreenState();
}

class _PremiumUpgradeScreenState extends State<PremiumUpgradeScreen> {
  final _monetizationService = MonetizationService();
  bool _isLoading = false;

  void _handlePurchase() async {
    setState(() => _isLoading = true);
    final success = await _monetizationService.processPremiumPurchase('engiguide_premium_annual');
    if (success && mounted) {
      context.read<UserProvider>().upgradeToPremium();
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('🎉 Congratulations! You are now an EngiGuide Premium Member!'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('EngiGuide Premium'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            children: [
              const Icon(Icons.workspace_premium, size: 80, color: AppTheme.accentAmber),
              const SizedBox(height: 12),
              const Text('Unlock Full Engineering Power', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              const Text('Google Play Billing Digital Subscription', style: TextStyle(color: Colors.grey)),
              const SizedBox(height: 24),

              // Feature comparison
              const CustomCard(
                child: Column(
                  children: [
                    ListTile(
                      leading: Icon(Icons.block, color: Colors.red),
                      title: Text('100% Ad-Free Experience', style: TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text('Zero banner or interstitial ad interruptions'),
                    ),
                    Divider(),
                    ListTile(
                      leading: Icon(Icons.psychology, color: Colors.purple),
                      title: Text('Unlimited AI Study Queries', style: TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text('Unrestricted ChatGPT-style code debugging & exam tips'),
                    ),
                    Divider(),
                    ListTile(
                      leading: Icon(Icons.picture_as_pdf, color: Colors.blue),
                      title: Text('Unlimited ATS Resume Exports', style: TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text('High-resolution PDF generation and download'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Pricing Box
              const CustomCard(
                backgroundColor: AppTheme.primaryBlue,
                child: Column(
                  children: [
                    Text('Special Student Plan', style: TextStyle(color: Colors.white70, fontSize: 12)),
                    SizedBox(height: 4),
                    Text('₹199 / Year', style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)),
                    SizedBox(height: 4),
                    Text('Cancel anytime in Google Play Store', style: TextStyle(color: Colors.white70, fontSize: 11)),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              ElevatedButton.icon(
                onPressed: _isLoading ? null : _handlePurchase,
                icon: const Icon(Icons.payment),
                label: _isLoading
                    ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : const Text('Subscribe via Google Play Billing'),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                  backgroundColor: AppTheme.accentAmber,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
