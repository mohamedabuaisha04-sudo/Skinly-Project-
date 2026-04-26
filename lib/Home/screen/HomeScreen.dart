import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../auth/services/auth_repository.dart';
import '../../core/resources/AssetsManager.dart';
import '../../core/resources/ColorsManager.dart';
import '../../core/resources/RoutesManager.dart';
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
      backgroundColor: const Color(0xFFF4F6FA),
      body: pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: ColorsManager.greenColor,
        unselectedItemColor: ColorsManager.textFieldFocusedColor,
        onTap: (index) => setState(() => _currentIndex = index),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.workspace_premium_outlined),
            label: 'Premium',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            label: 'Profile',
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
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 14),
          const _TopBrandRow(),
          const SizedBox(height: 20),
          Text(
            'Hello ${user?.name?.split(' ').first ?? ''} 👋',
            style: const TextStyle(
              color: ColorsManager.textFieldFocusedColor,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            "Let's check your skin today",
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w700,
              color: ColorsManager.grayColor,
            ),
          ),
          const SizedBox(height: 18),
          _ActionBanner(
            icon: Icons.photo_camera_outlined,
            title: 'Scan Your Skin',
            buttonText: 'Start Scan',
            onPressed: () {},
          ),
          const SizedBox(height: 12),
          _ActionBanner(
            icon: Icons.chat_bubble_outline,
            title: 'Chat with AI Assistant',
            buttonText: 'Start Chat',
            onPressed: () {
              Navigator.pushNamed(context, RoutesManager.ChatBotScreen);
            },
          ),
          const SizedBox(height: 18),
          const Text(
            'Quick Access',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const Expanded(
                child: _QuickActionCard(
                  icon: Icons.history,
                  title: 'History',
                  onTap: null,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _QuickActionCard(
                  icon: Icons.forum_outlined,
                  title: 'AI Chat',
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
            'Welcome back, Dr. ${user?.name?.split(' ').first ?? ''} 👋',
            style: const TextStyle(
              color: ColorsManager.textFieldFocusedColor,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Your Patients Dashboard',
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 14),
          const Row(
            children: [
              Expanded(
                child: _StatCard(number: '3', label: 'Patients'),
              ),
              SizedBox(width: 10),
              Expanded(
                child: _StatCard(number: '1', label: 'Active'),
              ),
              SizedBox(width: 10),
              Expanded(
                child: _StatCard(number: '1', label: 'Pending'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Text(
            'Quick Actions',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _QuickActionCard(
                  icon: Icons.chat_outlined,
                  title: 'Patient Chat',
                  onTap: () {
                    Navigator.pushNamed(context, RoutesManager.ChatBotScreen);
                  },
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: _QuickActionCard(
                  icon: Icons.history_toggle_off,
                  title: 'Medical History',
                  onTap: null,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PremiumTab extends StatelessWidget {
  const _PremiumTab();

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 10),
          const Text(
            'Subscription Plans',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 14),
          _PlanCard(
            title: 'Basic Plan',
            price: 'Free',
            features: const [
              'AI image analysis',
              'Skin condition detection',
              'Basic diagnosis',
            ],
            buttonText: 'Current Plan',
            highlighted: false,
          ),
          const SizedBox(height: 14),
          _PlanCard(
            title: 'Premium Plan',
            price: '199 EGP / month',
            features: const [
              'Doctor consultation',
              'Book appointments',
              'Personalized treatment recommendations',
              'Direct chat with doctors',
              'Priority support',
            ],
            buttonText: 'Subscribe Now',
            highlighted: true,
          ),
        ],
      ),
    );
  }
}

class _DoctorHistoryTab extends StatelessWidget {
  const _DoctorHistoryTab();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text(
        'Patient medical history will appear here.',
        textAlign: TextAlign.center,
        style: TextStyle(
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
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 10),
          const Text(
            'Profile',
            style: TextStyle(fontSize: 26, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 18),
            decoration: BoxDecoration(
              color: Colors.white,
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
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFBCC2CC),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'Basic Plan',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _SettingsItem(
            icon: Icons.manage_accounts_outlined,
            title: 'Account Settings',
            onTap: () {},
          ),
          _SettingsItem(
            icon: Icons.notifications_none,
            title: 'Notifications',
            onTap: () {},
          ),
          _SettingsItem(
            icon: Icons.privacy_tip_outlined,
            title: 'Privacy',
            onTap: () {},
          ),
          _SettingsItem(icon: Icons.language, title: 'Language', onTap: () {}),
          _SettingsItem(
            icon: Icons.help_outline,
            title: 'Help & Support',
            onTap: () {},
          ),
          _SettingsItem(
            icon: Icons.logout,
            title: 'Logout',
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
            color: const Color(0xFFF0F3F7),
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
        gradient: const LinearGradient(
          colors: [ColorsManager.greenColor, ColorsManager.green],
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
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFE8EDF4)),
        ),
        child: Column(
          children: [
            Icon(icon, color: ColorsManager.greenColor),
            const SizedBox(height: 8),
            Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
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

  const _PlanCard({
    required this.title,
    required this.price,
    required this.features,
    required this.buttonText,
    required this.highlighted,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: highlighted ? const Color(0xFFE7F8F5) : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: highlighted
              ? ColorsManager.greenColor
              : const Color(0xFFE6ECF3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(
            price,
            style: const TextStyle(
              fontSize: 22,
              color: ColorsManager.greenColor,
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
                  Expanded(child: Text(item)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                backgroundColor: ColorsManager.greenColor,
                foregroundColor: Colors.white,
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
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE7EDF4)),
      ),
      child: Column(
        children: [
          Text(
            number,
            style: const TextStyle(
              fontSize: 22,
              color: ColorsManager.greenColor,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            label,
            style: const TextStyle(color: ColorsManager.textFieldFocusedColor),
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
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        onTap: onTap,
        leading: Icon(icon, color: iconColor ?? ColorsManager.greenColor),
        title: Text(
          title,
          style: TextStyle(
            color: titleColor ?? ColorsManager.grayColor,
            fontWeight: FontWeight.w500,
          ),
        ),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}
