import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:share_plus/share_plus.dart';

class SettingsScreen extends StatefulWidget {
  static const String routeName = '/settings';
  
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  // App settings state
  bool _darkMode = false;
  bool _notificationsEnabled = true;
  bool _biometricAuth = false;
  String _selectedLanguage = 'English';
  String _selectedUnitSystem = 'Metric';
  final String _appVersion = '1.0.0';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          // Account Settings
          _buildSectionHeader('Account'),
          _buildListTile(
            title: 'Edit Profile',
            icon: Icons.person_outline,
            onTap: () {
              // TODO: Navigate to edit profile
            },
          ),
          _buildListTile(
            title: 'Change Password',
            icon: Icons.lock_outline,
            onTap: () {
              // TODO: Navigate to change password
            },
          ),
          
          // App Settings
          _buildSectionHeader('App Settings'),
          SwitchListTile(
            title: const Text('Dark Mode'),
            subtitle: const Text('Enable dark theme'),
            secondary: const Icon(Icons.dark_mode_outlined),
            value: _darkMode,
            onChanged: (value) {
              setState(() {
                _darkMode = value;
                // TODO: Implement theme change
              });
            },
          ),
          _buildListTile(
            title: 'Language',
            subtitle: _selectedLanguage,
            icon: Icons.language,
            trailing: const Icon(Icons.chevron_right),
            onTap: _showLanguageDialog,
          ),
          _buildListTile(
            title: 'Unit System',
            subtitle: _selectedUnitSystem,
            icon: Icons.straighten_outlined,
            trailing: const Icon(Icons.chevron_right),
            onTap: _showUnitSystemDialog,
          ),
          
          // Notifications
          _buildSectionHeader('Notifications'),
          SwitchListTile(
            title: const Text('Enable Notifications'),
            subtitle: const Text('Receive app notifications'),
            secondary: const Icon(Icons.notifications_outlined),
            value: _notificationsEnabled,
            onChanged: (value) {
              setState(() {
                _notificationsEnabled = value;
                // TODO: Update notification settings
              });
            },
          ),
          
          // Security
          _buildSectionHeader('Security'),
          SwitchListTile(
            title: const Text('Biometric Authentication'),
            subtitle: const Text('Use fingerprint or face ID to login'),
            secondary: const Icon(Icons.fingerprint_outlined),
            value: _biometricAuth,
            onChanged: (value) {
              setState(() {
                _biometricAuth = value;
                // TODO: Update biometric settings
              });
            },
          ),
          
          // Support & About
          _buildSectionHeader('Support & About'),
          _buildListTile(
            title: 'Help & Support',
            icon: Icons.help_outline,
            onTap: () {
              // TODO: Navigate to help & support
            },
          ),
          _buildListTile(
            title: 'Rate Us',
            icon: Icons.star_border,
            onTap: () {
              // TODO: Launch app store for rating
            },
          ),
          _buildListTile(
            title: 'Share App',
            icon: Icons.share_outlined,
            onTap: _shareApp,
          ),
          _buildListTile(
            title: 'Privacy Policy',
            icon: Icons.privacy_tip_outlined,
            onTap: () => _launchUrl('https://example.com/privacy'),
          ),
          _buildListTile(
            title: 'Terms of Service',
            icon: Icons.description_outlined,
            onTap: () => _launchUrl('https://example.com/terms'),
          ),
          
          // App Info
          _buildSectionHeader('About'),
          _buildListTile(
            title: 'Version',
            subtitle: 'v$_appVersion',
            icon: Icons.info_outline,
            onTap: () {
              // TODO: Show app info dialog
            },
          ),
          
          // Logout Button
          const SizedBox(height: 24),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: OutlinedButton.icon(
              onPressed: () {
                // TODO: Implement logout
                Navigator.popUntil(context, (route) => route.isFirst);
                Navigator.pushReplacementNamed(context, '/login');
              },
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.red,
                side: BorderSide(color: Colors.red.shade200),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: const Icon(Icons.logout, size: 20),
              label: const Text('Logout'),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
  
  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 8, left: 8, right: 8),
      child: Text(
        title,
        style: GoogleFonts.poppins(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: Theme.of(context).primaryColor,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
  
  Widget _buildListTile({
    required String title,
    required IconData icon,
    String? subtitle,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: Theme.of(context).dividerColor.withValues(red: 0, green: 0, blue: 0, alpha: 0.2),
        ),
      ),
      child: ListTile(
        leading: Icon(icon, color: Theme.of(context).primaryColor),
        title: Text(title),
        subtitle: subtitle != null ? Text(subtitle) : null,
        trailing: trailing ?? const Icon(Icons.chevron_right, size: 20),
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        minLeadingWidth: 8,
      ),
    );
  }
  
  Future<void> _showLanguageDialog() async {
    final languages = ['English', 'Spanish', 'French', 'German'];
    String? selectedLanguage = _selectedLanguage;
    
    final result = await showDialog<String>(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('Select Language'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final language in languages)
                      ListTile(
                        title: Text(language),
                        leading: Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: selectedLanguage == language
                                  ? Theme.of(context).primaryColor
                                  : Colors.grey,
                              width: 2,
                            ),
                          ),
                          child: selectedLanguage == language
                              ? Center(
                                  child: Container(
                                    width: 12,
                                    height: 12,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: Theme.of(context).primaryColor,
                                    ),
                                  ),
                                )
                              : null,
                        ),
                        onTap: () {
                          setState(() {
                            selectedLanguage = language;
                          });
                        },
                      ),
                  ],
                ),
              ),
              actions: <Widget>[
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('CANCEL'),
                ),
                TextButton(
                  onPressed: selectedLanguage != null
                      ? () => Navigator.pop(context, selectedLanguage)
                      : null,
                  child: const Text('OK'),
                ),
              ],
            );
          },
        );
      },
    );

    if (result != null && mounted) {
      setState(() {
        _selectedLanguage = result;
        // TODO: Implement language change
      });
    }
  }
  
  Future<void> _showUnitSystemDialog() async {
    final tempUnitSystem = ValueNotifier<String>(_selectedUnitSystem);
    
    await showDialog(
      context: context,
      builder: (context) => ValueListenableBuilder<String>(
        valueListenable: tempUnitSystem,
        builder: (context, selectedValue, _) => AlertDialog(
          title: const Text('Select Unit System'),
          content: StatefulBuilder(
            builder: (context, setState) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  RadioMenuButton<String>(
                    value: 'Metric',
                    groupValue: selectedValue,
                    onChanged: (value) {
                      if (value != null) {
                        tempUnitSystem.value = value;
                      }
                    },
                    child: const Text('Metric'),
                  ),
                  RadioMenuButton<String>(
                    value: 'Imperial',
                    groupValue: selectedValue,
                    onChanged: (value) {
                      if (value != null) {
                        tempUnitSystem.value = value;
                      }
                    },
                    child: const Text('Imperial'),
                  ),
                ],
              );
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('CANCEL'),
            ),
            TextButton(
              onPressed: () {
                setState(() => _selectedUnitSystem = tempUnitSystem.value);
                // TODO: Update unit system preferences
                Navigator.pop(context);
              },
              child: const Text('OK'),
            ),
          ],
        ),
      ),
    );
    
    tempUnitSystem.dispose();
  }
  
  Future<void> _launchUrl(String url) async {
    try {
      final uri = Uri.parse(url);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not launch URL')),
        );
      }
    }
  }
  
  Future<void> _shareApp() async {
    const String appLink = 'https://example.com/app';
    const String message = 'Check out this awesome health & fitness app! $appLink';
    
    try {
      await Share.share(
        message,
        subject: 'Check out this fitness app!',
      );
    } catch (e) {
      // Fallback if sharing fails
      if (mounted) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Share App'),
            content: const Text('Copy the link to share the app:'),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  Clipboard.setData(const ClipboardData(text: appLink));
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Link copied to clipboard')),
                    );
                  }
                },
                child: const Text('COPY LINK'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('CLOSE'),
              ),
            ],
          ),
        );
      }
    }
  }
}
