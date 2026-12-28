import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../state/app_state.dart';
import '../../theme/welearn_theme.dart';
import '../../widgets/welearn_components.dart';
import 'reset_password_screen.dart';

class SecurityScreen extends StatelessWidget {
  const SecurityScreen({super.key});

  IconData _deviceIcon(String icon) {
    switch (icon) {
      case 'laptop':
        return Icons.laptop_mac;
      case 'tablet':
        return Icons.tablet_mac;
      default:
        return Icons.phone_iphone;
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();

    return Scaffold(
      appBar: AppBar(title: const Text('Security')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text('Signing in', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          WeLearnCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                SwitchListTile(
                  secondary: const Icon(Icons.verified_user_outlined),
                  title: const Text('Two-step verification'),
                  subtitle: const Text('A code each time you sign in'),
                  value: app.user.twoStepEnabled,
                  onChanged: app.toggleTwoStep,
                ),
                const Divider(),
                SwitchListTile(
                  secondary: const Icon(Icons.face_retouching_natural),
                  title: const Text('Face ID unlock'),
                  value: app.user.biometricEnabled,
                  onChanged: app.toggleBiometric,
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.key_outlined),
                  title: const Text('Change password'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const ResetPasswordScreen()),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text('Active sessions', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          WeLearnCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (int i = 0; i < app.sessions.length; i++) ...[
                  if (i > 0) const Divider(),
                  ListTile(
                    leading: Icon(_deviceIcon(app.sessions[i].icon)),
                    title: Text(app.sessions[i].device),
                    subtitle: Text(app.sessions[i].location),
                    trailing: app.sessions[i].isCurrent
                        ? StatusPill(
                            label: 'This device',
                            bg: context.wlSuccessSoft,
                            fg: context.wlSuccess,
                          )
                        : TextButton(
                            onPressed: () => app.revokeSession(app.sessions[i].id),
                            child: Text(
                              'Sign out',
                              style: TextStyle(color: context.wlAction),
                            ),
                          ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
          WeLearnButton(
            label: 'Sign out of all other devices',
            variant: WeLearnButtonVariant.dangerOutline,
            onPressed: app.sessions.length > 1 ? app.signOutOtherSessions : null,
          ),
        ],
      ),
    );
  }
}
