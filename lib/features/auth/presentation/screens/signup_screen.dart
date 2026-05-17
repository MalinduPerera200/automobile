import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sample/l10n/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/app_utils.dart';
import '../../../../core/widgets/widgets.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/utils/error_handler.dart';
import '../../logic/auth_controller.dart';
import '../widgets/widgets.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _agreeToTerms = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _signUp() async {
    final l10n = AppLocalizations.of(context)!;
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (!_agreeToTerms) {
      SnackBarUtils.showInfo(context, l10n.pleaseAgreeToTerms);
      return;
    }

    final authController = context.read<AuthController>();
    final success = await authController.signUp(
      name: _nameController.text.trim(),
      email: _emailController.text.trim(),
      password: _passwordController.text,
    );

    if (!mounted) return;

    if (success) {
      SnackBarUtils.showSuccess(context, l10n.accountCreatedSuccessfully);
    } else {
      final errorMsg = ErrorHandler.getLocalizedMessage(
          context, authController.errorCode,
          fallbackMessage: authController.errorMessage ?? l10n.signUpFailed);
      SnackBarUtils.showError(context, errorMsg);
      authController.clearError();
    }
  }

  void _googleSignIn() async {
    final l10n = AppLocalizations.of(context)!;
    final authController = context.read<AuthController>();
    final success = await authController.signInWithGoogle();

    if (!mounted) return;

    if (success) {
      SnackBarUtils.showSuccess(context, l10n.googleSignUpSuccessful);
    } else {
      final errorMsg = ErrorHandler.getLocalizedMessage(
          context, authController.errorCode,
          fallbackMessage: authController.errorMessage ?? l10n.googleSignUpFailed);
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
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 8),
                  AuthScreenHeader(
                    title: l10n.createAccount,
                    subtitle: l10n.signUpToGetStarted,
                  ),
                  const SizedBox(height: 32),
                  Consumer<AuthController>(
                    builder: (context, authController, _) {
                      final isLoading = authController.isLoading;
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          GoogleSignInButton(
                            onPressed: isLoading ? () {} : _googleSignIn,
                            isLoading: isLoading,
                            label: l10n.signUpWithGoogle,
                          ),
                          const SizedBox(height: 24),
                          const OrDivider(),
                          const SizedBox(height: 24),
                          CustomTextField(
                            controller: _nameController,
                            label: l10n.fullName,
                            hint: l10n.enterYourFullName,
                            prefixIcon: Icons.person_outline,
                            textCapitalization: TextCapitalization.words,
                            enabled: !isLoading,
                            validator: (value) {
                              final trimmedValue = value?.trim() ?? '';
                              if (trimmedValue.isEmpty) {
                                return l10n.fullNameIsRequired;
                              }
                              if (trimmedValue.length < 2) {
                                return l10n.nameTooShort;
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),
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
                              if (!RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$')
                                  .hasMatch(trimmedValue)) {
                                return l10n.enterValidEmail;
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),
                          CustomTextField(
                            controller: _passwordController,
                            label: l10n.password,
                            hint: l10n.enterYourPassword,
                            prefixIcon: Icons.lock_outline,
                            isPassword: true,
                            enabled: !isLoading,
                            validator: (value) {
                              if (value?.isEmpty ?? true) {
                                return l10n.passwordIsRequired;
                              }
                              if (value!.length < 6) {
                                return l10n.passwordMinLength;
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),
                          CustomTextField(
                            controller: _confirmPasswordController,
                            label: l10n.confirmPassword,
                            hint: l10n.confirmYourPassword,
                            prefixIcon: Icons.lock_outline,
                            isPassword: true,
                            enabled: !isLoading,
                            validator: (value) {
                              if (value?.isEmpty ?? true) {
                                return l10n.pleaseConfirmPassword;
                              }
                              if (value != _passwordController.text) {
                                return l10n.passwordsDoNotMatch;
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),
                          Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: 24,
                        height: 24,
                        child: Checkbox(
                          value: _agreeToTerms,
                          onChanged: isLoading ? null : (value) {
                            setState(() {
                              _agreeToTerms = value ?? false;
                            });
                          },
                          activeColor: AppColors.primary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: RichText(
                          text: TextSpan(
                            text: l10n.agreeToTerms,
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 13,
                            ),
                            children: [
                              TextSpan(
                                text: l10n.termsAndConditions,
                                style: const TextStyle(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                          const SizedBox(height: 28),
                          CustomButton(
                            label: isLoading
                                ? l10n.creatingAccount
                                : l10n.createAccount,
                            onPressed: isLoading ? null : _signUp,
                          ),
                          const SizedBox(height: 24),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                l10n.alreadyHaveAccount,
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
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
