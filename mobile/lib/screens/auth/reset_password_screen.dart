import 'package:flutter/material.dart';
import '../../theme/welearn_theme.dart';
import '../../widgets/geometric_art.dart';
import '../../widgets/welearn_components.dart';

class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({super.key});

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _emailController = TextEditingController();
  int _step = 0; // 0 = email, 1 = check messages, 2 = set new password
  final _newPassController = TextEditingController();
  final _repeatController = TextEditingController();
  bool _obscure1 = true;
  bool _obscure2 = true;

  @override
  void dispose() {
    _emailController.dispose();
    _newPassController.dispose();
    _repeatController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final email = _emailController.text.trim().isEmpty
        ? 'maya@welearn.example'
        : _emailController.text.trim();

    final pass = _newPassController.text;
    final hasLen = pass.length >= 8;
    final hasCase = pass.contains(RegExp(r'[A-Z]')) && pass.contains(RegExp(r'[a-z]'));
    final hasNum = pass.contains(RegExp(r'[0-9]'));
    final hasSym = pass.contains(RegExp(r'[!@#\$%^&*(),.?":{}|<>_\-]'));
    final score = [hasLen, hasCase, hasNum, hasSym].where((e) => e).length;

    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: _step == 0
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Reset your password',
                        style: Theme.of(context).textTheme.displaySmall),
                    const SizedBox(height: 8),
                    Text('We will send a link to set a new one.',
                        style: Theme.of(context).textTheme.bodySmall),
                    const SizedBox(height: 24),
                    Text('Email or phone',
                        style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _emailController,
                      decoration: const InputDecoration(
                        hintText: 'name@email.com',
                        prefixIcon: Icon(Icons.mail_outline, size: 19),
                      ),
                    ),
                    const SizedBox(height: 20),
                    WeLearnButton(
                      label: 'Send reset link',
                      onPressed: () => setState(() => _step = 1),
                    ),
                  ],
                )
              : _step == 1
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const TeardropBadge(
                          color: WeLearnColors.lilac,
                          child: Icon(Icons.mark_email_read_outlined,
                              size: 32, color: WeLearnColors.night),
                        ),
                        const SizedBox(height: 24),
                        Text('Check your messages',
                            style: Theme.of(context).textTheme.displaySmall),
                        const SizedBox(height: 8),
                        Text(
                          'If $email has an account, a reset link is on its way.',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        const SizedBox(height: 24),
                        WeLearnButton(
                          label: 'Open reset link',
                          onPressed: () => setState(() => _step = 2),
                        ),
                        const SizedBox(height: 12),
                        Center(
                          child: TextButton(
                            onPressed: () => setState(() => _step = 0),
                            child: const Text('Use a different address'),
                          ),
                        ),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Set a new password',
                            style: Theme.of(context).textTheme.displaySmall),
                        const SizedBox(height: 8),
                        Text('This signs you out on all other devices.',
                            style: Theme.of(context).textTheme.bodySmall),
                        const SizedBox(height: 24),
                        Text('New password',
                            style: Theme.of(context).textTheme.titleMedium),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _newPassController,
                          obscureText: _obscure1,
                          onChanged: (_) => setState(() {}),
                          decoration: InputDecoration(
                            prefixIcon: const Icon(Icons.lock_outline, size: 19),
                            suffixIcon: IconButton(
                              icon: Icon(_obscure1
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined),
                              onPressed: () => setState(() => _obscure1 = !_obscure1),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: List.generate(4, (i) {
                            return Expanded(
                              child: Container(
                                height: 4,
                                margin: EdgeInsets.only(right: i < 3 ? 6 : 0),
                                decoration: BoxDecoration(
                                  color: i < score
                                      ? (score >= 3
                                          ? WeLearnColors.sun
                                          : context.wlError)
                                      : context.wlSoftFill,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                              ),
                            );
                          }),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          score >= 3 ? 'Good' : 'Keep adding characters',
                          style: Theme.of(context).textTheme.labelSmall,
                        ),
                        const SizedBox(height: 18),
                        Text('Repeat password',
                            style: Theme.of(context).textTheme.titleMedium),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _repeatController,
                          obscureText: _obscure2,
                          onChanged: (_) => setState(() {}),
                          decoration: InputDecoration(
                            prefixIcon: const Icon(Icons.lock_outline, size: 19),
                            suffixIcon: IconButton(
                              icon: Icon(_obscure2
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined),
                              onPressed: () => setState(() => _obscure2 = !_obscure2),
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                        WeLearnButton(
                          label: 'Save password',
                          onPressed: hasLen &&
                                  _newPassController.text == _repeatController.text
                              ? () => Navigator.of(context).pop()
                              : null,
                        ),
                      ],
                    ),
        ),
      ),
    );
  }
}
