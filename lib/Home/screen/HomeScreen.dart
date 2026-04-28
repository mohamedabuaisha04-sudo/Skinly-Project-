import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../l10n/app_localizations.dart';

import '../../auth/services/auth_repository.dart';
import '../../core/resources/AssetsManager.dart';
import '../../core/resources/ColorsManager.dart';
import '../../core/resources/RoutesManager.dart';
import '../../core/services/subscription_service.dart';
import '../../model/user_dm.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  Future<void> _logout() async {
    await AuthRepository.instance.logout();
    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(
      context,
      RoutesManager.LoginOrRegister,
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final user = UserDM.currentUser;
    final isDoctor = (user?.role ?? '').toLowerCase() == 'doctor';

    final pages = isDoctor
        ? <Widget>[
            _DoctorHomeTab(user: user),
            const _DoctorHistoryTab(),
            _ProfileTab(user: user, onLogout: _logout),
          ]
        : <Widget>[
            _PatientHomeTab(user: user),
            const _PremiumTab(),
            _ProfileTab(user: user, onLogout: _logout),
          ];

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Theme.of(context).colorScheme.primary,
        unselectedItemColor: Theme.of(context).textTheme.bodyMedium?.color,
        onTap: (index) => setState(() => _currentIndex = index),
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.home_outlined),
            label: l10n.t('bottom.home'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.workspace_premium_outlined),
            label: l10n.t('bottom.premium'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.person_outline),
            label: l10n.t('bottom.profile'),
          ),
        ],
      ),
    );
  }
}

class _PatientHomeTab extends StatelessWidget {
  final UserDM? user;

  const _PatientHomeTab({required this.user});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 14),
          const _TopBrandRow(),
          const SizedBox(height: 20),
          Text(
            '${l10n.t('greeting.hello')} ${user?.name?.split(' ').first ?? ''} 👋',
            style: TextStyle(
              color: Theme.of(context).textTheme.bodyMedium?.color ?? ColorsManager.textFieldFocusedColor,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            l10n.t('home.subtitle'),
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w700,
              color: Theme.of(context).textTheme.titleLarge?.color ?? ColorsManager.grayColor,
            ),
          ),
          const SizedBox(height: 18),
          _ActionBanner(
            icon: Icons.photo_camera_outlined,
            title: AppLocalizations.of(context).t('action.scan'),
            buttonText: AppLocalizations.of(context).t('start.scan'),
            onPressed: () {
              Navigator.pushNamed(context, RoutesManager.SkinScanScreen);
            },
          ),
          const SizedBox(height: 12),
          _ActionBanner(
            icon: Icons.chat_bubble_outline,
            title: AppLocalizations.of(context).t('action.chat'),
            buttonText: AppLocalizations.of(context).t('start.chat'),
            onPressed: () {
              Navigator.pushNamed(context, RoutesManager.ChatBotScreen);
            },
          ),
          const SizedBox(height: 12),
          FutureBuilder<bool>(
            future: SubscriptionService.instance.isPremiumActive(),
            builder: (context, snapshot) {
              final isPremium = snapshot.data ?? false;
              if (!isPremium) return const SizedBox.shrink();
              return Column(
                children: [
                  _ActionBanner(
                    icon: Icons.medical_services_outlined,
                    title: l10n.t('premium.chat_doctor'),
                    buttonText: l10n.t('doctor_chat.start'),
                    onPressed: () {
                      Navigator.pushNamed(context, RoutesManager.DoctorChatScreen);
                    },
                  ),
                  const SizedBox(height: 18),
                ],
              );
            },
          ),
          const SizedBox(height: 18),
          Text(
            AppLocalizations.of(context).t('quick.access'),
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _QuickActionCard(
                  icon: Icons.history,
                  title: l10n.t('history'),
                  onTap: () {
                    Navigator.pushNamed(context, RoutesManager.HistoryScreen);
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _QuickActionCard(
                  icon: Icons.forum_outlined,
                  title: l10n.t('ai_chat'),
                  onTap: () {
                    Navigator.pushNamed(context, RoutesManager.ChatBotScreen);
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DoctorHomeTab extends StatelessWidget {
  final UserDM? user;

  const _DoctorHomeTab({required this.user});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 14),
          Row(
            children: [
              SvgPicture.asset(
                AssetsManager.icon2,
                width: 22,
                height: 22,
                colorFilter: const ColorFilter.mode(
                  ColorsManager.greenColor,
                  BlendMode.srcIn,
                ),
              ),
              const SizedBox(width: 8),
              const Text(
                'Skinly Doctor',
                style: TextStyle(
                  color: ColorsManager.greenColor,
                  fontWeight: FontWeight.w700,
                  fontSize: 22,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            '${l10n.t('welcome_back_doctor')} ${user?.name?.split(' ').first ?? ''} 👋',
            style: TextStyle(
              color: Theme.of(context).textTheme.bodyMedium?.color ?? ColorsManager.textFieldFocusedColor,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            l10n.t('your_patients_dashboard'),
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w700,
              color: Theme.of(context).textTheme.bodyLarge?.color,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _StatCard(number: '3', label: l10n.t('patients')),
              ),
              SizedBox(width: 10),
              Expanded(
                child: _StatCard(number: '1', label: l10n.t('active')),
              ),
              SizedBox(width: 10),
              Expanded(
                child: _StatCard(number: '1', label: l10n.t('pending')),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            l10n.t('quick_actions'),
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _QuickActionCard(
                  icon: Icons.chat_outlined,
                  title: l10n.t('patient_chat'),
                  onTap: () {
                    Navigator.pushNamed(context, RoutesManager.ChatBotScreen);
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _QuickActionCard(
                  icon: Icons.history_toggle_off,
                  title: l10n.t('medical_history'),
                  onTap: () {
                    Navigator.pushNamed(context, RoutesManager.HistoryScreen);
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PremiumTab extends StatefulWidget {
  const _PremiumTab();

  @override
  State<_PremiumTab> createState() => _PremiumTabState();
}

class _PremiumTabState extends State<_PremiumTab> {
  Future<void> _confirmUnsubscribe() async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.t('premium.unsubscribe_confirm_title')),
        content: Text(l10n.t('premium.unsubscribe_confirm_message')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.t('cancel'))),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l10n.t('premium.unsubscribe'))),
        ],
      ),
    );

    if (confirmed == true) {
      await SubscriptionService.instance.resetPremium();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppLocalizations.of(context).t('premium.unsubscribed'))));
      Navigator.pushReplacementNamed(context, RoutesManager.HomeScreen);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return FutureBuilder<bool>(
      future: SubscriptionService.instance.isPremiumActive(),
      builder: (context, snapshot) {
        final isPremium = snapshot.data ?? false;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 10),
              Text(
                l10n.t('subscription_plans'),
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: Theme.of(context).textTheme.bodyLarge?.color,
                ),
              ),
              if (isPremium) ...[
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Theme.of(context).brightness == Brightness.dark
                        ? const Color(0xFF111111)
                        : const Color(0xFFEAF8F4),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: ColorsManager.greenColor),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.workspace_premium_outlined, color: ColorsManager.greenColor),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          l10n.t('premium.active_banner'),
                          style: TextStyle(
                            color: Theme.of(context).textTheme.bodyMedium?.color,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: _confirmUnsubscribe,
                    child: Text(l10n.t('premium.unsubscribe')),
                  ),
                ),
              ],
              const SizedBox(height: 14),
              _PlanCard(
                title: l10n.t('basic_plan'),
                price: l10n.t('free'),
                features: [
                  l10n.t('ai_image_analysis'),
                  l10n.t('skin_condition_detection'),
                  l10n.t('basic_diagnosis'),
                  l10n.t('basic_skincare_recommendations'),
                ],
                buttonText: l10n.t('current_plan'),
                highlighted: false,
                selected: !isPremium,
                buttonEnabled: false,
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(l10n.t('premium.current_active'))),
                  );
                },
              ),
              const SizedBox(height: 14),
              _PlanCard(
                title: l10n.t('premium_plan'),
                price: '199 EGP / month',
                features: [
                  l10n.t('doctor_consultation'),
                  l10n.t('book_appointments'),
                  l10n.t('personalized_treatment_recommendations'),
                  l10n.t('direct_chat_with_doctors'),
                  l10n.t('priority_support'),
                ],
                buttonText: isPremium ? l10n.t('current_plan') : l10n.t('subscribe_now'),
                highlighted: true,
                selected: isPremium,
                buttonEnabled: !isPremium,
                onPressed: () {
                  Navigator.pushNamed(context, RoutesManager.PremiumSubscriptionScreen);
                },
              ),
            ],
          ),
        );
      },
    );
  }
}

class _DoctorHistoryTab extends StatelessWidget {
  const _DoctorHistoryTab();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        AppLocalizations.of(context).t('patient_history_placeholder'),
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontSize: 16,
          color: ColorsManager.textFieldFocusedColor,
        ),
      ),
    );
  }
}

class _ProfileTab extends StatelessWidget {
  final UserDM? user;
  final Future<void> Function() onLogout;

  const _ProfileTab({required this.user, required this.onLogout});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 10),
          Text(
            l10n.t('profile.title'),
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w700,
              color: Theme.of(context).textTheme.bodyLarge?.color,
            ),
          ),
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 18),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                Container(
                  width: 74,
                  height: 74,
                  decoration: BoxDecoration(
                    color: ColorsManager.greenColor,
                    borderRadius: BorderRadius.circular(37),
                  ),
                  child: const Icon(
                    Icons.person_outline,
                    color: Colors.white,
                    size: 40,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  user?.name ?? 'User',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: Theme.of(context).textTheme.bodyLarge?.color,
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: FutureBuilder<bool>(
                    future: SubscriptionService.instance.isPremiumActive(),
                    builder: (context, snapshot) {
                      final isPremium = snapshot.data ?? false;
                      return Text(
                        isPremium ? l10n.t('premium_plan') : l10n.t('basic_plan'),
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          FutureBuilder<bool>(
            future: SubscriptionService.instance.isPremiumActive(),
            builder: (context, snapshot) {
              final isPremium = snapshot.data ?? false;
              if (!isPremium) return const SizedBox.shrink();
              return _SettingsItem(
                icon: Icons.remove_circle_outline,
                title: l10n.t('premium.unsubscribe'),
                onTap: () async {
                  final confirm = await showDialog<bool>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: Text(l10n.t('premium.unsubscribe_confirm_title')),
                      content: Text(l10n.t('premium.unsubscribe_confirm_message')),
                      actions: [
                        TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.t('cancel'))),
                        TextButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l10n.t('premium.unsubscribe'))),
                      ],
                    ),
                  );
                  if (confirm == true) {
                    await SubscriptionService.instance.resetPremium();
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.t('premium.unsubscribed'))));
                    Navigator.pushReplacementNamed(context, RoutesManager.HomeScreen);
                  }
                },
              );
            },
          ),
          _SettingsItem(
            icon: Icons.manage_accounts_outlined,
            title: l10n.t('account.settings'),
            onTap: () {
              Navigator.pushNamed(context, RoutesManager.SettingsScreen);
            },
          ),
          _SettingsItem(
            icon: Icons.logout,
            title: l10n.t('logout'),
            titleColor: Colors.red,
            iconColor: Colors.red,
            onTap: () => onLogout(),
          ),
        ],
      ),
    );
  }
}

class _TopBrandRow extends StatelessWidget {
  const _TopBrandRow();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SvgPicture.asset(
          AssetsManager.icon,
          width: 22,
          height: 22,
          colorFilter: const ColorFilter.mode(
            ColorsManager.greenColor,
            BlendMode.srcIn,
          ),
        ),
        const SizedBox(width: 8),
        const Text(
          'Skinly',
          style: TextStyle(
            color: ColorsManager.greenColor,
            fontWeight: FontWeight.w700,
            fontSize: 22,
          ),
        ),
        const Spacer(),
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(17),
          ),
          child: const Icon(
            Icons.person_outline,
            color: ColorsManager.textFieldFocusedColor,
          ),
        ),
      ],
    );
  }
}

class _ActionBanner extends StatelessWidget {
  final IconData icon;
  final String title;
  final String buttonText;
  final VoidCallback onPressed;

  const _ActionBanner({
    required this.icon,
    required this.title,
    required this.buttonText,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: Theme.of(context).brightness == Brightness.dark
              ? [const Color(0xFF111111), const Color(0xFF1A1A1A)]
              : [ColorsManager.greenColor, ColorsManager.green],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Icon(icon, color: Colors.white, size: 36),
          const SizedBox(height: 8),
          Text(
            title,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 10),
          ElevatedButton(
            onPressed: onPressed,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: ColorsManager.greenColor,
              minimumSize: const Size(110, 34),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
            child: Text(buttonText),
          ),
        ],
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback? onTap;

  const _QuickActionCard({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Ink(
        padding: const EdgeInsets.symmetric(vertical: 18),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Theme.of(context).dividerColor),
        ),
        child: Column(
          children: [
            Icon(icon, color: ColorsManager.greenColor),
            const SizedBox(height: 8),
            Text(
              title,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: Theme.of(context).textTheme.bodyMedium?.color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PlanCard extends StatelessWidget {
  final String title;
  final String price;
  final List<String> features;
  final String buttonText;
  final bool highlighted;
  final bool selected;
  final bool buttonEnabled;
  final VoidCallback onPressed;

  const _PlanCard({
    required this.title,
    required this.price,
    required this.features,
    required this.buttonText,
    required this.highlighted,
    required this.selected,
    required this.buttonEnabled,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark
            ? const Color(0xFF111111)
            : highlighted
                ? const Color(0xFFEAF8F4)
                : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: Theme.of(context).brightness == Brightness.dark
              ? Theme.of(context).dividerColor
              : highlighted
                  ? ColorsManager.greenColor
                  : const Color(0xFFE6ECF3),
        ),
        boxShadow: highlighted
            ? [
                BoxShadow(
                  color: ColorsManager.greenColor.withValues(alpha: 0.08),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ]
            : const [],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: Theme.of(context).textTheme.bodyLarge?.color,
                ),
              ),
              if (highlighted) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: ColorsManager.greenColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    AppLocalizations.of(context).t('premium.vip'),
                    style: const TextStyle(
                      color: ColorsManager.greenColor,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 4),
          Text(
            price,
            style: TextStyle(
              fontSize: 22,
              color: Theme.of(context).brightness == Brightness.dark
                  ? Colors.white
                  : ColorsManager.greenColor,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          ...features.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                children: [
                  const Icon(
                    Icons.check_circle_outline,
                    color: ColorsManager.greenColor,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      item,
                      style: TextStyle(
                        color: Theme.of(context).textTheme.bodyMedium?.color,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: buttonEnabled ? onPressed : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: buttonEnabled ? ColorsManager.greenColor : const Color(0xFFD2D8E3),
                disabledBackgroundColor: const Color(0xFFD2D8E3),
                foregroundColor: Colors.white,
                minimumSize: const Size.fromHeight(48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: Text(buttonText),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String number;
  final String label;

  const _StatCard({required this.number, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Column(
        children: [
          Text(
            number,
            style: TextStyle(
              fontSize: 22,
              color: Theme.of(context).brightness == Brightness.dark
                  ? Colors.white
                  : ColorsManager.greenColor,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              color: Theme.of(context).textTheme.bodySmall?.color ?? ColorsManager.textFieldFocusedColor,
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingsItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final Color? iconColor;
  final Color? titleColor;

  const _SettingsItem({
    required this.icon,
    required this.title,
    required this.onTap,
    this.iconColor,
    this.titleColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        onTap: onTap,
        leading: Icon(icon, color: iconColor ?? Theme.of(context).colorScheme.primary),
        title: Text(
          title,
          style: TextStyle(
            color: titleColor ?? Theme.of(context).textTheme.bodyMedium?.color ?? ColorsManager.textFieldFocusedColor,
            fontWeight: FontWeight.w500,
          ),
        ),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}
