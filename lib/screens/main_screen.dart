import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import 'login_screen.dart';
import 'shop_screen.dart';
import 'cart_screen.dart';
import 'profile_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  final AuthService _authService = AuthService();

  static const Color _ivory = Color(0xFFF5F3EE);
  static const Color _champagne = Color(0xFFD4C4A5);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _ivory,

      // Conservation de l'état des écrans
      body: IndexedStack(
        index: _currentIndex,
        children: [
          const ShopScreen(),
          const CartScreen(),
          ProfileScreen(onLogout: _logout),
        ],
      ),

      // Navigation flottante compacte
      bottomNavigationBar: _buildNavigationBar(),
    );
  }

  Widget _buildNavigationBar() {
    return SafeArea(
      top: false,
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 550),
          child: Container(
            margin: const EdgeInsets.fromLTRB(20, 4, 20, 8),
            padding: const EdgeInsets.all(5),

            decoration: BoxDecoration(
              color: AppTheme.primary,
              borderRadius: BorderRadius.circular(22),

              boxShadow: [
                BoxShadow(
                  color: AppTheme.primary.withValues(alpha: 0.18),
                  blurRadius: 16,
                  offset: const Offset(0, 5),
                ),
              ],
            ),

            child: Row(
              children: [
                _buildNavItem(
                  index: 0,
                  icon: Icons.shopping_bag_outlined,
                  activeIcon: Icons.shopping_bag_rounded,
                  label: 'Acheter',
                ),

                _buildNavItem(
                  index: 1,
                  icon: Icons.shopping_cart_outlined,
                  activeIcon: Icons.shopping_cart_rounded,
                  label: 'Panier',
                ),

                _buildNavItem(
                  index: 2,
                  icon: Icons.person_outline_rounded,
                  activeIcon: Icons.person_rounded,
                  label: 'Profil',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required int index,
    required IconData icon,
    required IconData activeIcon,
    required String label,
  }) {
    final isSelected = _currentIndex == index;

    return Expanded(
      child: Semantics(
        button: true,
        selected: isSelected,
        label: label,

        child: Material(
          color: Colors.transparent,

          child: InkWell(
            borderRadius: BorderRadius.circular(16),

            onTap: () {
              setState(() {
                _currentIndex = index;
              });
            },

            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOutCubic,

              constraints: const BoxConstraints(minHeight: 48),

              padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 4),

              decoration: BoxDecoration(
                color: isSelected
                    ? Colors.white.withValues(alpha: 0.12)
                    : Colors.transparent,

                borderRadius: BorderRadius.circular(16),
              ),

              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,

                children: [
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 250),

                    child: Icon(
                      isSelected ? activeIcon : icon,
                      key: ValueKey(isSelected),
                      size: 20,

                      color: isSelected ? _champagne : Colors.white60,
                    ),
                  ),

                  const SizedBox(height: 3),

                  Text(
                    label,

                    style: GoogleFonts.manrope(
                      fontSize: 10,

                      fontWeight: isSelected
                          ? FontWeight.w800
                          : FontWeight.w500,

                      color: isSelected ? Colors.white : Colors.white60,
                    ),
                  ),

                  const SizedBox(height: 3),

                  AnimatedContainer(
                    duration: const Duration(milliseconds: 300),

                    width: isSelected ? 14 : 0,
                    height: 2,

                    decoration: BoxDecoration(
                      color: _champagne,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Déconnexion Firebase
  Future<void> _logout() async {
    try {
      await _authService.logout();

      if (!mounted) return;

      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const LoginScreen()),
        (route) => false,
      );
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Impossible de se déconnecter.')),
      );
    }
  }
}
