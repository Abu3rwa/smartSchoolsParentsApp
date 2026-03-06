import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../core/network/api_client.dart';
import '../../../core/storage/token_store.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../application/parent_session_controller.dart';

class ParentLoginPage extends StatefulWidget {
  const ParentLoginPage({super.key});

  @override
  State<ParentLoginPage> createState() => _ParentLoginPageState();
}

class _ParentLoginPageState extends State<ParentLoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  String _appName = 'NextGen School';
  bool _obscurePassword = true;

  @override
  void initState() {
    super.initState();
    _prefillSavedCredentials();
    _loadAppName();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _prefillSavedCredentials() async {
    try {
      final saved = await context
          .read<TokenStore>()
          .readParentLoginCredentials();
      if (!mounted || saved == null) return;
      if (_emailController.text.trim().isEmpty && saved.email.isNotEmpty) {
        _emailController.text = saved.email;
      }
    } catch (_) {
      // Best-effort preload only.
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    try {
      await context.read<ParentSessionController>().login(email, password);
      try {
        await context.read<TokenStore>().saveParentLoginCredentials(
          email: email,
          password: '',
        );
      } catch (_) {
        // Keep login successful even if secure storage write fails.
      }
    } catch (error) {
      if (!mounted) return;
      final message =
          context.read<ParentSessionController>().error ?? error.toString();
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    }
  }

  Future<void> _loadAppName() async {
    try {
      final result = await context.read<ApiClient>().getJson(
        '/api/landing/content',
        retryOnAuthFailure: false,
      );
      final data = result['data'];
      final content = data is Map ? data['content'] : null;
      final brand = content is Map ? content['brand'] : null;
      final appName = brand is Map
          ? (brand['name'] ?? '').toString().trim()
          : '';
      if (!mounted || appName.isEmpty) return;
      setState(() => _appName = appName);
    } catch (_) {
      // Keep default app name if landing content is unavailable.
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final sessionController = context.watch<ParentSessionController>();
    final screenH = MediaQuery.sizeOf(context).height;

    return Scaffold(
      backgroundColor: AppColors.brandBlueDark,
      resizeToAvoidBottomInset: true,
      body: Stack(
        children: [
          // ── Hero gradient background ──────────────────────────────────────
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Container(
              height: screenH * 0.42,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppColors.brandBlueDark,
                    AppColors.brandBlue,
                    AppColors.brandBlueLight,
                  ],
                  stops: [0.0, 0.6, 1.0],
                ),
              ),
            ),
          ),

          // ── Decorative circle accents ─────────────────────────────────────
          Positioned(
            top: -60,
            right: -60,
            child: Container(
              width: 220,
              height: 220,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.05),
              ),
            ),
          ),
          Positioned(
            top: 40,
            left: -40,
            child: Container(
              width: 140,
              height: 140,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.04),
              ),
            ),
          ),

          // ── Full scroll body ──────────────────────────────────────────────
          SafeArea(
            child: SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              child: Column(
                children: [
                  // ── Top brand panel ────────────────────────────────────────
                  SizedBox(
                    height: screenH * 0.32,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Logo circle
                        Container(
                          width: 72,
                          height: 72,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.15),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.35),
                              width: 1.5,
                            ),
                          ),
                          child: const Icon(
                            Icons.school_rounded,
                            color: Colors.white,
                            size: 36,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          _appName,
                          style: theme.textTheme.headlineSmall?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.3,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          l10n?.stayConnectedToYourChildsSchoolJourney ??
                              'Stay connected to your child\'s school journey',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: Colors.white.withValues(alpha: 0.82),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // ── White form panel ───────────────────────────────────────
                  Container(
                    width: double.infinity,
                    constraints: const BoxConstraints(minHeight: 500),
                    decoration: const BoxDecoration(
                      color: AppColors.authPanelBackground,
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(32),
                      ),
                    ),
                    padding: const EdgeInsets.fromLTRB(24, 32, 24, 32),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: AppLayout.maxAuthPanelWidth,
                      ),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n?.parentSignIn ?? 'Parent Sign In',
                              style: theme.textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              l10n?.accessYourChildsAttendanceUpdatesAndRequests ??
                                  'Access your child\'s attendance, updates, and requests.',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),

                            // ── Inline error ─────────────────────────────────
                            if ((sessionController.error ?? '').isNotEmpty) ...[
                              const SizedBox(height: 16),
                              _InlineError(text: sessionController.error!),
                            ],

                            const SizedBox(height: 24),

                            // Email
                            TextFormField(
                              controller: _emailController,
                              keyboardType: TextInputType.emailAddress,
                              textInputAction: TextInputAction.next,
                              decoration: InputDecoration(
                                labelText:
                                    l10n?.emailAddress ?? 'Email address',
                                prefixIcon: const Icon(
                                  Icons.alternate_email_rounded,
                                ),
                              ),
                              validator: (value) {
                                final v = (value ?? '').trim();
                                if (v.isEmpty) {
                                  return l10n?.emailIsRequired ??
                                      'Email is required';
                                }
                                if (!v.contains('@'))
                                  return l10n?.enterAValidEmail ??
                                      'Enter a valid email';
                                return null;
                              },
                            ),
                            const SizedBox(height: 14),

                            // Password
                            TextFormField(
                              controller: _passwordController,
                              obscureText: _obscurePassword,
                              textInputAction: TextInputAction.done,
                              onFieldSubmitted: (_) => _submit(),
                              decoration: InputDecoration(
                                labelText: l10n?.password ?? 'Password',
                                prefixIcon: const Icon(
                                  Icons.lock_outline_rounded,
                                ),
                                suffixIcon: IconButton(
                                  tooltip: _obscurePassword
                                      ? (l10n?.showPassword ?? 'Show password')
                                      : (l10n?.hidePassword ?? 'Hide password'),
                                  onPressed: () => setState(
                                    () => _obscurePassword = !_obscurePassword,
                                  ),
                                  icon: Icon(
                                    _obscurePassword
                                        ? Icons.visibility_outlined
                                        : Icons.visibility_off_outlined,
                                  ),
                                ),
                              ),
                              validator: (value) =>
                                  (value == null || value.isEmpty)
                                  ? (l10n?.passwordIsRequired ??
                                        'Password is required')
                                  : null,
                            ),
                            const SizedBox(height: 24),

                            // Sign In button
                            SizedBox(
                              width: double.infinity,
                              child: FilledButton.icon(
                                onPressed: sessionController.isAuthLoading
                                    ? null
                                    : _submit,
                                icon: sessionController.isAuthLoading
                                    ? const SizedBox(
                                        width: 18,
                                        height: 18,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2.5,
                                          color: Colors.white,
                                        ),
                                      )
                                    : const Icon(Icons.login_rounded),
                                label: Text(
                                  sessionController.isAuthLoading
                                      ? (l10n?.signingIn ?? 'Signing in...')
                                      : (l10n?.signIn ?? 'Sign In'),
                                ),
                              ),
                            ),
                            const SizedBox(height: 20),

                            // Help text
                            Center(
                              child: Text(
                                l10n?.needHelpContactYourSchoolAdminForAccountSupport ??
                                    'Need help? Contact your school admin for account support.',
                                textAlign: TextAlign.center,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                            const SizedBox(height: 32),

                            // Footer branding
                            Center(
                              child: Text(
                                'Powered by $_appName',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant
                                      .withValues(alpha: 0.5),
                                  letterSpacing: 0.3,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InlineError extends StatelessWidget {
  const _InlineError({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: theme.colorScheme.errorContainer.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: theme.colorScheme.error.withValues(alpha: 0.4),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.error_outline_rounded,
            size: 18,
            color: theme.colorScheme.error,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.error,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
