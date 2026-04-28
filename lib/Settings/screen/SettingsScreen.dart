import 'package:flutter/material.dart';

import '../../core/config/app_settings_controller.dart';
import '../../core/resources/RoutesManager.dart';
import '../../auth/services/auth_repository.dart';
import '../../core/resources/ColorsManager.dart';
import '../../l10n/app_localizations.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final AppSettingsController _settings = AppSettingsController.instance;

  Future<void> _openLanguageSelector() async {
    final selected = await showModalBottomSheet<String>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: Text(AppLocalizations.of(context).t('english')),
                trailing: _settings.language == 'en'
                    ? const Icon(Icons.check, color: ColorsManager.greenColor)
                    : null,
                onTap: () => Navigator.pop(context, 'en'),
              ),
              ListTile(
                title: Text(AppLocalizations.of(context).t('arabic')),
                trailing: _settings.language == 'ar'
                    ? const Icon(Icons.check, color: ColorsManager.greenColor)
                    : null,
                onTap: () => Navigator.pop(context, 'ar'),
              ),
            ],
          ),
        );
      },
    );

    if (selected == null) return;
    await _settings.setLanguage(selected);
  }

  void _showInfoDialog({required String title, required String message}) {
    final l10n = AppLocalizations.of(context);
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.t('ok')),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDeleteAccount() async {
    final l10n = AppLocalizations.of(context);
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.t('delete_account')),
        content: Text(l10n.t('delete_account_warning')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.t('cancel')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              l10n.t('delete'),
              style: TextStyle(color: Color(0xFFE85858)),
            ),
          ),
        ],
      ),
    );

    if (shouldDelete != true) return;
    if (!mounted) return;
    // show progress
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (c) => const Center(child: CircularProgressIndicator()),
    );

    try {
      await AuthRepository.instance.deleteAccount();
      if (!mounted) return;
      Navigator.of(context).pop(); // remove progress dialog
      // navigate to login and clear stack
      Navigator.pushNamedAndRemoveUntil(context, RoutesManager.LoginScreen, (r) => false);
    } catch (e) {
      if (!mounted) return;
      Navigator.of(context).pop(); // remove progress
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: Colors.black87,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          l10n.t('settings.title'),
          style: const TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.w700,
            fontSize: 20,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: AnimatedBuilder(
          animation: _settings,
          builder: (context, _) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _SectionTitle(l10n.t('preferences')),
              const SizedBox(height: 8),
              _CardContainer(
                children: [
                  _SwitchItem(
                    icon: Icons.notifications_none,
                    title: l10n.t('notifications'),
                    subtitle: l10n.t('notifications_subtitle'),
                    value: _settings.notificationsEnabled,
                    onChanged: (value) async {
                      await _settings.setNotifications(value);
                    },
                  ),
                  const _DividerLine(),
                  _SwitchItem(
                    icon: Icons.dark_mode_outlined,
                    title: l10n.t('dark_mode'),
                    subtitle: l10n.t('dark_mode_subtitle'),
                    value: _settings.darkMode,
                    onChanged: (value) async {
                      await _settings.setDarkMode(value);
                    },
                  ),
                  const _DividerLine(),
                  _ArrowItem(
                    icon: Icons.language,
                    title: AppLocalizations.of(context).t('language'),
                    trailingText: AppLocalizations.of(context).languageName(_settings.language),
                    onTap: _openLanguageSelector,
                  ),
                ],
              ),
              const SizedBox(height: 22),
              _SectionTitle(l10n.t('support')),
              const SizedBox(height: 8),
              _CardContainer(
                children: [
                  _ArrowItem(
                    icon: Icons.help_outline,
                    title: l10n.t('help_center'),
                    onTap: () => _showInfoDialog(
                      title: l10n.t('help_center'),
                      message: l10n.t('help_center_message'),
                    ),
                  ),
                  const _DividerLine(),
                  _ArrowItem(
                    icon: Icons.shield_outlined,
                    title: l10n.t('privacy_policy'),
                    onTap: () => _showInfoDialog(
                      title: l10n.t('privacy_policy'),
                      message: l10n.t('privacy_policy_message'),
                    ),
                  ),
                  const _DividerLine(),
                  _ArrowItem(
                    icon: Icons.description_outlined,
                    title: l10n.t('terms_of_service'),
                    onTap: () => _showInfoDialog(
                      title: l10n.t('terms_of_service'),
                      message: l10n.t('terms_service_message'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 22),
              _SectionTitle(l10n.t('account')),
              const SizedBox(height: 8),
              _CardContainer(
                children: [
                  _ArrowItem(
                    icon: Icons.delete_outline,
                    title: l10n.t('delete_account'),
                    titleColor: const Color(0xFFE85858),
                    iconColor: const Color(0xFFE85858),
                    onTap: _confirmDeleteAccount,
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Center(
                child: Text(
                  l10n.t('skinly_version'),
                  style: TextStyle(
                    color: Theme.of(context).textTheme.bodySmall?.color ?? ColorsManager.textFieldFocusedColor,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;

  const _SectionTitle(this.title);

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: TextStyle(
        color: Theme.of(context).textTheme.bodySmall?.color ?? ColorsManager.textFieldFocusedColor,
        fontWeight: FontWeight.w700,
        fontSize: 12,
      ),
    );
  }
}

class _CardContainer extends StatelessWidget {
  final List<Widget> children;

  const _CardContainer({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(children: children),
    );
  }
}

class _SwitchItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SwitchItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
      title: Text(
        title,
        style: TextStyle(
          color: Theme.of(context).textTheme.bodyMedium?.color ?? ColorsManager.grayColor,
          fontWeight: FontWeight.w600,
          fontSize: 16,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(
          color: Theme.of(context).textTheme.bodySmall?.color ?? ColorsManager.textFieldFocusedColor,
          fontSize: 12,
        ),
      ),
      trailing: Switch(
        value: value,
        activeThumbColor: Theme.of(context).colorScheme.primary,
        onChanged: onChanged,
      ),
    );
  }
}

class _ArrowItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? trailingText;
  final Color? iconColor;
  final Color? titleColor;
  final VoidCallback? onTap;

  const _ArrowItem({
    required this.icon,
    required this.title,
    this.trailingText,
    this.iconColor,
    this.titleColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: Icon(icon, color: iconColor ?? Theme.of(context).colorScheme.primary),
      title: Text(
        title,
        style: TextStyle(
          color: titleColor ?? Theme.of(context).textTheme.bodyMedium?.color ?? ColorsManager.grayColor,
          fontWeight: FontWeight.w500,
          fontSize: 16,
        ),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (trailingText != null) ...[
            Text(
              trailingText!,
              style: TextStyle(
                color: Theme.of(context).textTheme.bodySmall?.color ?? ColorsManager.textFieldFocusedColor,
                fontSize: 13,
              ),
            ),
            const SizedBox(width: 6),
          ],
          Icon(
            Icons.chevron_right,
            color: Theme.of(context).textTheme.bodySmall?.color ?? ColorsManager.textFieldFocusedColor,
          ),
        ],
      ),
    );
  }
}

class _DividerLine extends StatelessWidget {
  const _DividerLine();

  @override
  Widget build(BuildContext context) {
    return Divider(height: 1, color: Theme.of(context).dividerColor);
  }
}
