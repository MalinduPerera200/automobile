import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../../core/services/theme_service.dart';
import '../../../../core/services/localization_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/app_utils.dart';
import '../../../../core/utils/error_handler.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../l10n/app_localizations.dart';
import '../../logic/auth_controller.dart';
import '../widgets/widgets.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _login() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final authController = context.read<AuthController>();
    final success = await authController.login(
      email: _emailController.text.trim(),
      password: _passwordController.text,
    );

    if (!mounted) return;

    if (success) {
      SnackBarUtils.showSuccess(context, AppLocalizations.of(context)!.loginSuccessful);
      // Navigation is handled by the Consumer in main.dart
    } else {
      SnackBarUtils.showError(
        context, 
        ErrorHandler.getLocalizedMessage(
          context, 
          authController.errorCode, 
          fallbackMessage: authController.errorMessage ?? AppLocalizations.of(context)!.loginFailed,
        ),
      );
    }
  }

  void _googleSignIn() async {
    final authController = context.read<AuthController>();
    final success = await authController.signInWithGoogle();

    if (!mounted) return;

    if (success) {
      SnackBarUtils.showSuccess(context, AppLocalizations.of(context)!.googleSignInSuccessful);
      // Navigation is handled by the Consumer in main.dart
    } else {
      final msg = ErrorHandler.getLocalizedMessage(
        context,
        authController.errorCode,
        fallbackMessage: authController.errorMessage ?? AppLocalizations.of(context)!.googleSignInFailed,
      );
      // Don't show a SnackBar when the user just dismissed the Google dialog
      if (msg.isNotEmpty) {
        SnackBarUtils.showError(context, msg);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        actions: [
          Consumer<ThemeService>(
            builder: (context, themeService, _) {
              return IconButton(
                icon: Icon(
                  themeService.isDarkMode 
                      ? Icons.light_mode 
                      : Icons.dark_mode,
                ),
                onPressed: () {
                  themeService.toggleTheme();
                },
              );
            },
          ),
          Consumer<LocalizationService>(
            builder: (context, localizationService, _) {
              return PopupMenuButton<Locale>(
                icon: const Icon(Icons.language),
                onSelected: (Locale locale) {
                  localizationService.setLocale(locale);
                },
                itemBuilder: (BuildContext context) => <PopupMenuEntry<Locale>>[
                  const PopupMenuItem<Locale>(
                    value: Locale('en'),
                    child: Text('English'),
                  ),
                  const PopupMenuItem<Locale>(
                    value: Locale('si'),
                    child: Text('සිංහල'),
                  ),
                  const PopupMenuItem<Locale>(
                    value: Locale('ta'),
                    child: Text('தமிழ்'),
                  ),
                ],
              );
            },
          ),
          const SizedBox(width: 8),
        ],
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
                  SizedBox(height: MediaQuery.of(context).size.height * 0.08),
                  AuthScreenHeader(
                    icon: Icons.lock_outline_rounded,
                    title: AppLocalizations.of(context)!.welcomeBack,
                    subtitle: AppLocalizations.of(context)!.signInToContinue,
                  ),
                  const SizedBox(height: 40),
                  Consumer<AuthController>(
                    builder: (context, authController, _) {
                      final isLoading = authController.isLoading;
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          CustomTextField(
                            controller: _emailController,
                            label: AppLocalizations.of(context)!.email,
                            hint: AppLocalizations.of(context)!.enterYourEmail,
                            prefixIcon: Icons.email_outlined,
                            keyboardType: TextInputType.emailAddress,
                            enabled: !isLoading,
                            validator: (value) {
                              final trimmedValue = value?.trim() ?? '';
                              if (trimmedValue.isEmpty) {
                                return AppLocalizations.of(context)!.emailIsRequired;
                              }
                              if (!RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$')
                                  .hasMatch(trimmedValue)) {
                                return AppLocalizations.of(context)!.enterValidEmail;
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 18),
                          CustomTextField(
                            controller: _passwordController,
                            label: AppLocalizations.of(context)!.password,
                            hint: AppLocalizations.of(context)!.enterYourPassword,
                            prefixIcon: Icons.lock_outline,
                            isPassword: true,
                            enabled: !isLoading,
                            validator: (value) {
                              if (value?.isEmpty ?? true) {
                                return AppLocalizations.of(context)!.passwordIsRequired;
                              }
                              if (value!.length < 6) {
                                return AppLocalizations.of(context)!.passwordMinLength;
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 12),
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton(
                              onPressed: isLoading ? null : () {
                                context.push('/forgot-password');
                              },
                              child: Text(
                                AppLocalizations.of(context)!.forgotPasswordQuestion,
                                style: TextStyle(
                                  color: isLoading ? Colors.grey : AppColors.primary,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          CustomButton(
                            label: isLoading ? AppLocalizations.of(context)!.loggingIn : AppLocalizations.of(context)!.login,
                            onPressed: isLoading ? null : _login,
                          ),
                          const SizedBox(height: 24),
                          const OrDivider(),
                          const SizedBox(height: 24),
                          GoogleSignInButton(
                            onPressed: isLoading ? () {} : _googleSignIn, // we can pass _googleSignIn but the button handles isLoading by checking the param
                            isLoading: isLoading,
                          ),
                          const SizedBox(height: 32),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                AppLocalizations.of(context)!.dontHaveAccount,
                                style: const TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 14,
                                ),
                              ),
                              GestureDetector(
                                onTap: isLoading ? null : () {
                                  context.push('/signup');
                                },
                                child: Text(
                                  AppLocalizations.of(context)!.signUp,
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
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
