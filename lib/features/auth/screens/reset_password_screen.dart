import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../state/auth_controller.dart';

class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({super.key, required this.controller});

  final AuthController controller;

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _tokenController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;

  @override
  void dispose() {
    _emailController.dispose();
    _tokenController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) {
      return;
    }
    await widget.controller.resetPassword(
      email: _emailController.text.trim(),
      token: _tokenController.text.trim(),
      password: _passwordController.text,
      passwordConfirmation: _confirmPasswordController.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = widget.controller.state;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.resetPassword),
        centerTitle: true,
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight - 56,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 440),
                    child: AnimatedBuilder(
                      animation: widget.controller,
                      builder: (context, _) {
                        return Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const _BrandHeader(),
                            const SizedBox(height: AppSpacing.xxl),
                            Card(
                              child: Padding(
                                padding: const EdgeInsets.all(28),
                                child: Form(
                                  key: _formKey,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      Text(
                                        l10n.resetPasswordTitle,
                                        style: Theme.of(context)
                                            .textTheme
                                            .headlineMedium
                                            ?.copyWith(fontSize: 26),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        l10n.resetPasswordSubtitle,
                                        style: TextStyle(
                                          color: AppTheme.mutedText,
                                          height: 1.5,
                                        ),
                                      ),
                                      if (state.resetPasswordErrorMessage !=
                                          null) ...[
                                        const SizedBox(height: 20),
                                        _ErrorBanner(
                                          message: state
                                              .resetPasswordErrorMessage!,
                                        ),
                                      ],
                                      if (state.resetPasswordStatus ==
                                          ResetPasswordStatus.reset) ...[
                                        const SizedBox(height: 20),
                                        _SuccessBanner(
                                          message: l10n.passwordResetSuccess,
                                        ),
                                      ],
                                      const SizedBox(height: 24),
                                      TextFormField(
                                        controller: _emailController,
                                        keyboardType:
                                            TextInputType.emailAddress,
                                        textInputAction:
                                            state.resetPasswordStatus ==
                                                    ResetPasswordStatus.resetting
                                                ? null
                                                : TextInputAction.next,
                                        autofillHints: const [
                                          AutofillHints.email,
                                        ],
                                        autocorrect: false,
                                        enabled:
                                            state.resetPasswordStatus !=
                                                ResetPasswordStatus.resetting &&
                                            state.resetPasswordStatus !=
                                                ResetPasswordStatus.reset,
                                        decoration: InputDecoration(
                                          labelText: l10n.emailAddress,
                                          hintText: 'name@company.com',
                                          prefixIcon: Icon(Icons.mail_outline),
                                        ),
                                        validator: (value) =>
                                            _validateEmail(context, value),
                                      ),
                                      const SizedBox(height: 16),
                                      TextFormField(
                                        controller: _tokenController,
                                        textInputAction:
                                            state.resetPasswordStatus ==
                                                    ResetPasswordStatus.resetting
                                                ? null
                                                : TextInputAction.next,
                                        enabled:
                                            state.resetPasswordStatus !=
                                                ResetPasswordStatus.resetting &&
                                            state.resetPasswordStatus !=
                                                ResetPasswordStatus.reset,
                                        decoration: InputDecoration(
                                          labelText: l10n.resetToken,
                                          hintText: l10n.resetTokenHint,
                                          prefixIcon: Icon(Icons.vpn_key),
                                        ),
                                        validator: (value) {
                                          if (value == null ||
                                              value.trim().isEmpty) {
                                            return l10n.resetTokenRequired;
                                          }
                                          return null;
                                        },
                                      ),
                                      const SizedBox(height: 16),
                                      TextFormField(
                                        controller: _passwordController,
                                        obscureText: !_isPasswordVisible,
                                        textInputAction:
                                            state.resetPasswordStatus ==
                                                    ResetPasswordStatus.resetting
                                                ? null
                                                : TextInputAction.next,
                                        enabled:
                                            state.resetPasswordStatus !=
                                                ResetPasswordStatus.resetting &&
                                            state.resetPasswordStatus !=
                                                ResetPasswordStatus.reset,
                                        decoration: InputDecoration(
                                          labelText: l10n.newPassword,
                                          prefixIcon: Icon(Icons.lock_outline),
                                          suffixIcon: IconButton(
                                            tooltip: _isPasswordVisible
                                                ? l10n.hidePassword
                                                : l10n.showPassword,
                                            onPressed: () {
                                              setState(() {
                                                _isPasswordVisible =
                                                    !_isPasswordVisible;
                                              });
                                            },
                                            icon: Icon(
                                              _isPasswordVisible
                                                  ? Icons
                                                      .visibility_off_outlined
                                                  : Icons.visibility_outlined,
                                            ),
                                          ),
                                        ),
                                        validator: (value) {
                                          if (value == null ||
                                              value.isEmpty) {
                                            return l10n.passwordRequired;
                                          }
                                          if (value.length < 8) {
                                            return l10n.passwordLength;
                                          }
                                          return null;
                                        },
                                      ),
                                      const SizedBox(height: 16),
                                      TextFormField(
                                        controller:
                                            _confirmPasswordController,
                                        obscureText: !_isConfirmPasswordVisible,
                                        textInputAction: TextInputAction.done,
                                        enabled:
                                            state.resetPasswordStatus !=
                                                ResetPasswordStatus.resetting &&
                                            state.resetPasswordStatus !=
                                                ResetPasswordStatus.reset,
                                        decoration: InputDecoration(
                                          labelText: l10n.confirmPassword,
                                          prefixIcon: Icon(Icons.lock_outline),
                                          suffixIcon: IconButton(
                                            tooltip:
                                                _isConfirmPasswordVisible
                                                    ? l10n.hidePassword
                                                    : l10n.showPassword,
                                            onPressed: () {
                                              setState(() {
                                                _isConfirmPasswordVisible =
                                                    !_isConfirmPasswordVisible;
                                              });
                                            },
                                            icon: Icon(
                                              _isConfirmPasswordVisible
                                                  ? Icons
                                                      .visibility_off_outlined
                                                  : Icons.visibility_outlined,
                                            ),
                                          ),
                                        ),
                                        onFieldSubmitted:
                                            state.resetPasswordStatus ==
                                                    ResetPasswordStatus
                                                .resetting
                                                ? null
                                                : (_) => _submit(),
                                        validator: (value) {
                                          if (value == null ||
                                              value.isEmpty) {
                                            return l10n.passwordRequired;
                                          }
                                          if (value !=
                                              _passwordController.text) {
                                            return l10n.passwordsDoNotMatch;
                                          }
                                          return null;
                                        },
                                      ),
                                      const SizedBox(height: 24),
                                      SizedBox(
                                        height: 52,
                                        child: FilledButton(
                                          onPressed:
                                              state.resetPasswordStatus ==
                                                      ResetPasswordStatus
                                                  .resetting ||
                                                  state.resetPasswordStatus ==
                                                      ResetPasswordStatus
                                                          .reset
                                                  ? null
                                                  : _submit,
                                          child:
                                              state.resetPasswordStatus ==
                                                      ResetPasswordStatus
                                                  .resetting
                                                  ? const SizedBox(
                                                      width: 22,
                                                      height: 22,
                                                      child:
                                                          CircularProgressIndicator(
                                                        strokeWidth: 2.2,
                                                        color: Colors.white,
                                                      ),
                                                    )
                                                  : Text(
                                                      l10n.resetPasswordButton,
                                                      style: TextStyle(
                                                        fontSize: 16,
                                                      ),
                                                    ),
                                        ),
                                      ),
                                      const SizedBox(height: 16),
                                      TextButton(
                                        onPressed: state.resetPasswordStatus ==
                                                ResetPasswordStatus.resetting
                                            ? null
                                            : () => Navigator.of(context).pop(),
                                        child: Text(l10n.cancel),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  String? _validateEmail(BuildContext context, String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) {
      return AppLocalizations.of(context).emailRequired;
    }
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      return AppLocalizations.of(context).emailInvalid;
    }
    return null;
  }
}

class _BrandHeader extends StatelessWidget {
  const _BrandHeader();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 58,
          height: 58,
          decoration: BoxDecoration(
            color: AppTheme.navy,
            borderRadius: BorderRadius.circular(18),
          ),
          child: const Icon(
            Icons.checklist_rounded,
            color: Colors.white,
            size: 31,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          AppLocalizations.of(context).appTitle,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleLarge
              ?.copyWith(color: AppTheme.navy, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 6),
        Text(
          AppLocalizations.of(context).brandSlogan,
          textAlign: TextAlign.center,
          style: TextStyle(color: AppTheme.mutedText),
        ),
      ],
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppTheme.errorBackground,
        borderRadius: BorderRadius.circular(AppRadius.control),
        border: Border.all(color: AppTheme.errorBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.error_outline, size: 20, color: AppTheme.error),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(color: AppTheme.errorText, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}

class _SuccessBanner extends StatelessWidget {
  const _SuccessBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppTheme.successBackground,
        borderRadius: BorderRadius.circular(AppRadius.control),
        border: Border.all(color: AppTheme.successBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.check_circle_outline,
              size: 20, color: AppTheme.success),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(color: AppTheme.successText, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}
