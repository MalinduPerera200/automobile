import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/app_utils.dart';
import '../../../../core/services/theme_service.dart';
import '../../logic/home_controller.dart';
import '../../../../features/auth/logic/auth_controller.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    // Load home data
    Future.microtask(() {
      if (mounted) {
        context.read<HomeController>().load();
      }
    });
  }

  void _logout() async {
    final authController = context.read<AuthController>();
    await authController.logout();
    if (mounted) {
      final l10n = AppLocalizations.of(context)!;
      SnackBarUtils.showSuccess(context, l10n.loggedOutSuccessfully);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Consumer<AuthController>(
          builder: (context, authController, _) {
            final userName = authController.currentUser?.name ?? 'User';
            return Text('Welcome, $userName');
          },
        ),
        elevation: 0,
        backgroundColor: Colors.transparent,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: Consumer<ThemeService>(
              builder: (context, themeService, _) {
                return IconButton(
                  icon: Icon(
                    themeService.isDarkMode ? Icons.light_mode : Icons.dark_mode,
                    size: 24,
                  ),
                  onPressed: () => themeService.toggleTheme(),
                  tooltip: themeService.isDarkMode ? 'Light Mode' : 'Dark Mode',
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: IconButton(
              icon: const Icon(Icons.logout),
              onPressed: _logout,
              tooltip: 'Logout',
            ),
          ),
        ],
      ),
      body: Consumer<HomeController>(
        builder: (context, homeController, _) {
          if (homeController.isLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          return SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // User Info Card
                  Consumer<AuthController>(
                    builder: (context, authController, _) {
                      final userName = authController.currentUser?.name ?? 'User';
                      final userEmail = authController.currentUser?.email ?? 'N/A';
                      
                      return Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Account Information',
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                              const SizedBox(height: 16),
                              _buildInfoRow('Name', userName),
                              const SizedBox(height: 12),
                              _buildInfoRow('Email', userEmail),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 24),
                  // Items List
                  Text(
                    'Items',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 12),
                  if (homeController.items.isEmpty)
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.all(32.0),
                        child: Text(
                          'No items found',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ),
                    )
                  else
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: homeController.items.length,
                      itemBuilder: (context, index) {
                        final item = homeController.items[index];
                        return Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          child: ListTile(
                            title: Text(item.title),
                            subtitle: Text(item.description ?? ''),
                            leading: const Icon(Icons.shopping_bag),
                          ),
                        );
                      },
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontWeight: FontWeight.w500,
            color: AppColors.textSecondary,
          ),
        ),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
