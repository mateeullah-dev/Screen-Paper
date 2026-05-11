import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/errors/failure.dart';
import '../../../../router/app_router.dart';
import '../../domain/entities/auth_state.dart';
import '../providers/auth_provider.dart';
import '../providers/resend_timer_provider.dart';
import '../widgets/auth_primary_button.dart';

class EmailVerificationScreen extends ConsumerStatefulWidget {
  const EmailVerificationScreen({super.key, required this.email});
  final String email;

  @override
  ConsumerState<EmailVerificationScreen> createState() =>
      _EmailVerificationScreenState();
}

class _EmailVerificationScreenState
    extends ConsumerState<EmailVerificationScreen> {
  String? _inlineError;

  @override
  void initState() {
    super.initState();
    // Start the resend cooldown so user can't immediately spam resend
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(resendTimerNotifierProvider.notifier).start();
    });
  }

  void _onVerify() {
    setState(() => _inlineError = null);
    ref.read(authNotifierProvider.notifier).checkEmailVerified();
  }

  void _onResend() {
    ref.read(authNotifierProvider.notifier).resendVerificationEmail();
    ref.read(resendTimerNotifierProvider.notifier).start();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(authNotifierProvider, (_, next) {
      next.whenData((state) {
        if (state is AuthAuthenticated) {
          context.go(AppRoutes.wallpapers);
        }
      });
      if (next is AsyncError) {
        final failure = next.error;
        if (failure is ServerFailure) {
          setState(() => _inlineError = failure.message);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Something went wrong.')),
          );
        }
      }
    });

    final isLoading = ref.watch(authNotifierProvider) is AsyncLoading;
    final secondsLeft = ref.watch(resendTimerNotifierProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Verify Email')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'A verification link has been sent to\n${widget.email}',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 8),
              Text(
                'Open it in your email app to confirm your account, then tap the button below.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 32),
              AuthPrimaryButton(
                label: "I've verified my email",
                onPressed: isLoading ? null : _onVerify,
                isLoading: isLoading,
              ),
              if (_inlineError != null) ...[
                const SizedBox(height: 12),
                Text(
                  _inlineError!,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.error,
                  ),
                ),
              ],
              const SizedBox(height: 16),
              Center(
                child: TextButton(
                  onPressed: secondsLeft > 0 ? null : _onResend,
                  child: Text(
                    secondsLeft > 0
                        ? 'Resend in ${secondsLeft}s'
                        : 'Resend email',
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
