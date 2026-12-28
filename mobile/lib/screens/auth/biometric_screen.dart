import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../state/app_state.dart';
import '../../theme/welearn_theme.dart';
import '../../widgets/geometric_art.dart';
import '../../widgets/welearn_components.dart';

class BiometricScreen extends StatelessWidget {
  const BiometricScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final isAndroid = Theme.of(context).platform == TargetPlatform.android;
    final label = isAndroid ? 'Unlock with fingerprint' : 'Unlock with Face ID';
    final toggleLabel =
        isAndroid ? 'Use fingerprint on this device' : 'Use Face ID on this device';
    final bioData = isAndroid ? 'fingerprint' : 'face';

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Spacer(),
              TeardropBadge(
                color: WeLearnColors.mint,
                size: 80,
                child: Icon(
                  isAndroid ? Icons.fingerprint : Icons.face_retouching_natural,
                  size: 38,
                  color: WeLearnColors.night,
                ),
              ),
              const SizedBox(height: 24),
              Text(label, style: Theme.of(context).textTheme.displaySmall),
              const SizedBox(height: 8),
              Text(
                'Skip the password next time. Your $bioData data stays on this phone and is never sent to us.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 24),
              WeLearnCard(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      toggleLabel,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Switch(
                      value: app.user.biometricEnabled,
                      onChanged: app.toggleBiometric,
                    ),
                  ],
                ),
              ),
              const Spacer(),
              WeLearnButton(
                label: 'Continue',
                onPressed: () {
                  context.read<AppState>().signIn();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
