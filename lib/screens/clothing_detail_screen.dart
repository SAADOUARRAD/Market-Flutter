import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../models/clothing.dart';
import '../services/cart_service.dart';
import '../widgets/clothing_image.dart';

class ClothingDetailScreen extends StatefulWidget {
  final Clothing clothing;

  const ClothingDetailScreen({super.key, required this.clothing});

  @override
  State<ClothingDetailScreen> createState() => _ClothingDetailScreenState();
}

class _ClothingDetailScreenState extends State<ClothingDetailScreen> {
  final CartService _cartService = CartService();

  bool _isLoading = false;
  bool _isAdded = false;

  static const Color _green = Color(0xFF183C32);
  static const Color _ivory = Color(0xFFF5F3EE);
  static const Color _gold = Color(0xFF8A7860);
  static const Color _champagne = Color(0xFFD4C4A5);

  Clothing get clothing => widget.clothing;

  // Ajouter le vêtement au panier
  Future<void> _addToCart() async {
    if (_isLoading || _isAdded) return;

    setState(() {
      _isLoading = true;
    });

    try {
      await _cartService.addToCart(clothing);

      if (!mounted) return;

      setState(() {
        _isAdded = true;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: _green,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          content: Row(
            children: [
              const Icon(Icons.check_circle_outline, color: Colors.white),
              const SizedBox(width: 12),
              Expanded(child: Text('${clothing.title} ajouté au panier.')),
            ],
          ),
        ),
      );

      await Future.delayed(const Duration(seconds: 2));

      if (!mounted) return;

      setState(() {
        _isAdded = false;
      });
    } catch (e) {
      if (!mounted) return;

      debugPrint('Erreur panier : $e');

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Impossible d’ajouter le vêtement au panier.'),
          backgroundColor: Colors.redAccent,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _ivory,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final isDesktop = constraints.maxWidth >= 850;

                  return SingleChildScrollView(
                    padding: EdgeInsets.symmetric(
                      horizontal: isDesktop ? 48 : 20,
                      vertical: 24,
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1200),
                        child: isDesktop
                            ? Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(flex: 6, child: _buildImage(600)),
                                  const SizedBox(width: 60),
                                  Expanded(flex: 5, child: _buildDetails()),
                                ],
                              )
                            : Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _buildImage(430),
                                  const SizedBox(height: 32),
                                  _buildDetails(),
                                ],
                              ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  // En-tête Premium
  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: _gold.withValues(alpha: 0.18)),
        ),
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            style: IconButton.styleFrom(
              backgroundColor: Colors.white,
              padding: const EdgeInsets.all(14),
            ),
            icon: const Icon(Icons.arrow_back_rounded, color: _green),
          ),
          Expanded(
            child: Column(
              children: [
                Text(
                  'MARKET.',
                  style: GoogleFonts.playfairDisplay(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 5,
                    color: _green,
                  ),
                ),
                Text(
                  'S T U D I O',
                  style: GoogleFonts.manrope(
                    fontSize: 9,
                    fontWeight: FontWeight.w600,
                    color: _gold,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(
            width: 48,
            child: Icon(Icons.shopping_bag_outlined, color: _green, size: 27),
          ),
        ],
      ),
    );
  }

  // Image immersive du vêtement
  Widget _buildImage(double height) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Hero(
            tag: 'clothing-${clothing.id}',
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: ClothingImage(
                imageUrl: clothing.imageUrl,
                fit: BoxFit.cover,
                loadingWidget: const ColoredBox(
                  color: Color(0xFFE8E5DE),
                  child: Center(
                    child: CircularProgressIndicator(
                      color: _green,
                      strokeWidth: 2,
                    ),
                  ),
                ),
                errorWidget: const ColoredBox(
                  color: Color(0xFFE8E5DE),
                  child: Center(
                    child: Icon(
                      Icons.checkroom_outlined,
                      size: 90,
                      color: _gold,
                    ),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            top: 20,
            left: 20,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: _ivory,
                borderRadius: BorderRadius.circular(30),
              ),
              child: Text(
                'STUDIO SELECTION',
                style: GoogleFonts.manrope(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.5,
                  color: _green,
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 20,
            right: 20,
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: const BoxDecoration(
                color: _ivory,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.auto_awesome_outlined,
                color: _gold,
                size: 23,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Informations du vêtement
  Widget _buildDetails() {
    return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(width: 28, height: 1, color: _gold),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    '${clothing.brand.toUpperCase()} / STUDIO',
                    style: GoogleFonts.manrope(
                      color: _gold,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 2.5,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 18),

            Text(
              clothing.title,
              style: GoogleFonts.playfairDisplay(
                fontSize: 46,
                height: 1.1,
                fontWeight: FontWeight.w600,
                color: _green,
              ),
            ),

            const SizedBox(height: 20),

            Text(
              '${clothing.price.toStringAsFixed(2)} DH',
              style: GoogleFonts.manrope(
                fontSize: 30,
                fontWeight: FontWeight.w800,
                color: _green,
              ),
            ),

            const SizedBox(height: 20),

            Text(
              'L’art du style, dans chaque détail.',
              style: GoogleFonts.playfairDisplay(
                fontSize: 19,
                fontStyle: FontStyle.italic,
                color: _gold,
              ),
            ),

            const SizedBox(height: 28),

            Divider(color: _gold.withValues(alpha: 0.25)),

            const SizedBox(height: 20),

            Text(
              'LES DÉTAILS',
              style: GoogleFonts.manrope(
                fontSize: 11,
                letterSpacing: 3,
                fontWeight: FontWeight.w800,
                color: _gold,
              ),
            ),

            const SizedBox(height: 18),

            Row(
              children: [
                Expanded(
                  child: _buildInfoCard(
                    icon: Icons.straighten_rounded,
                    label: 'TAILLE',
                    value: clothing.size,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildInfoCard(
                    icon: Icons.category_outlined,
                    label: 'CATÉGORIE',
                    value: clothing.category,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            _buildInfoCard(
              icon: Icons.sell_outlined,
              label: 'MARQUE',
              value: clothing.brand,
            ),

            const SizedBox(height: 32),

            _buildAddToCartButton(),

            const SizedBox(height: 16),

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.lock_outline, size: 16, color: _gold),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    'Votre sélection, dans votre panier personnel.',
                    style: GoogleFonts.manrope(fontSize: 11, color: _gold),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 35),

            Center(
              child: Text(
                'MARKET STUDIO — THE ART OF STYLE',
                textAlign: TextAlign.center,
                style: GoogleFonts.manrope(
                  fontSize: 9,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 2,
                  color: _gold,
                ),
              ),
            ),

            const SizedBox(height: 20),
          ],
        )
        .animate()
        .fadeIn(duration: 500.ms)
        .slideY(begin: 0.05, end: 0, duration: 500.ms, curve: Curves.easeOut);
  }

  // Carte d'information
  Widget _buildInfoCard({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _gold.withValues(alpha: 0.12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: _gold, size: 23),
          const SizedBox(height: 12),
          Text(
            label,
            style: GoogleFonts.manrope(
              fontSize: 10,
              letterSpacing: 1.5,
              fontWeight: FontWeight.w700,
              color: _gold,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: GoogleFonts.manrope(
              fontSize: 19,
              fontWeight: FontWeight.w800,
              color: _green,
            ),
          ),
        ],
      ),
    );
  }

  // Bouton d'ajout au panier
  Widget _buildAddToCartButton() {
    return SizedBox(
      width: double.infinity,
      height: 68,
      child: ElevatedButton(
        onPressed: _isLoading || _isAdded ? null : _addToCart,
        style: ElevatedButton.styleFrom(
          backgroundColor: _green,
          foregroundColor: Colors.white,
          disabledBackgroundColor: _green,
          disabledForegroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24),
        ),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: _isAdded
              ? Row(
                  key: const ValueKey('success'),
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.check_circle_outline),
                    const SizedBox(width: 12),
                    Text(
                      'Ajouté au panier',
                      style: GoogleFonts.manrope(fontWeight: FontWeight.w700),
                    ),
                  ],
                )
              : _isLoading
              ? const SizedBox(
                  key: ValueKey('loading'),
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2,
                  ),
                )
              : Row(
                  key: const ValueKey('default'),
                  children: [
                    const Icon(Icons.shopping_bag_outlined),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Ajouter au panier',
                        style: GoogleFonts.manrope(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const Icon(Icons.arrow_outward_rounded, color: _champagne),
                  ],
                ),
        ),
      ),
    );
  }
}
