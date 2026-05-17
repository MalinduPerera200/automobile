import 'package:flutter/material.dart';
import 'package:sample/l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/app_utils.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../core/utils/error_handler.dart';
import 'package:go_router/go_router.dart';
import '../widgets/widgets.dart';
import '../../logic/auth_controller.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _emailController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  void _sendResetLink() async {
    final l10n = AppLocalizations.of(context)!;
    
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final email = _emailController.text.trim();
    final authController = context.read<AuthController>();
    final success = await authController.sendPasswordResetEmail(email);

    if (!mounted) return;

    if (success) {
      SnackBarUtils.showSuccess(context, l10n.passwordResetLinkSent);
      context.pop(); // Go back to login
    } else {
      final errorMsg = ErrorHandler.getLocalizedMessage(
          context, authController.errorCode,
          fallbackMessage: authController.errorMessage ?? l10n.failedToSendResetEmail);
      SnackBarUtils.showError(context, errorMsg);
      authController.clearError();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SizedBox(height: MediaQuery.of(context).size.height * 0.05),
                  AuthScreenHeader(
                    icon: Icons.lock_reset_rounded,
                    title: l10n.forgotPassword,
                    subtitle: l10n.forgotPasswordSubtitle,
                  ),
                  const SizedBox(height: 40),
                  Consumer<AuthController>(
                    builder: (context, authController, _) {
                      final isLoading = authController.isLoading;
                      return Column(
                        children: [
                          CustomTextField(
                            controller: _emailController,
                            label: l10n.email,
                            hint: l10n.enterYourEmail,
                            prefixIcon: Icons.email_outlined,
                            keyboardType: TextInputType.emailAddress,
                            enabled: !isLoading,
                            validator: (value) {
                              final trimmedValue = value?.trim() ?? '';
                              if (trimmedValue.isEmpty) {
                                return l10n.emailIsRequired;
                              }
                              if (!RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$').hasMatch(trimmedValue)) {
                                return l10n.enterValidEmail;
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 32),
                          CustomButton(
                            label: isLoading ? l10n.sending : l10n.sendResetLink,
                            onPressed: isLoading ? null : _sendResetLink,
                          ),
                          const SizedBox(height: 24),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                l10n.rememberPassword,
                                style: const TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 14,
                                ),
                              ),
                              GestureDetector(
                                onTap: isLoading ? null : () => context.pop(),
                                child: Text(
                                  l10n.login,
                                  style: TextStyle(
                                    color: isLoading ? Colors.grey : AppColors.primary,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
