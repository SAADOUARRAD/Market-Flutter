import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../models/cart_item.dart';
import '../services/cart_service.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final CartService _cartService = CartService();

  late final Stream<List<CartItem>> _cartStream;

  bool _isUpdating = false;

  static const Color _green = Color(0xFF183C32);
  static const Color _ivory = Color(0xFFF5F3EE);
  static const Color _gold = Color(0xFF8A7860);
  static const Color _champagne = Color(0xFFD4C4A5);

  @override
  void initState() {
    super.initState();
    _cartStream = _cartService.getCartItems();
  }

  // Exécuter une opération sur le panier
  Future<void> _performAction(
    Future<void> Function() action, {
    String? successMessage,
  }) async {
    if (_isUpdating) return;

    setState(() => _isUpdating = true);

    try {
      await action();

      if (!mounted) return;

      if (successMessage != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(successMessage),
            backgroundColor: _green,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;

      debugPrint('Erreur panier : $e');

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Une erreur est survenue. Veuillez réessayer.'),
          backgroundColor: Colors.redAccent,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isUpdating = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: _ivory,
      child: SafeArea(
        child: StreamBuilder<List<CartItem>>(
          stream: _cartStream,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Center(
                child: Text(
                  'Impossible de charger votre panier.',
                  style: GoogleFonts.manrope(color: _green),
                ),
              );
            }

            if (snapshot.connectionState == ConnectionState.waiting &&
                !snapshot.hasData) {
              return const Center(
                child: CircularProgressIndicator(color: _green),
              );
            }

            final items = snapshot.data ?? [];

            final total = _cartService.calculateTotal(items);

            final count = _cartService.calculateItemCount(items);

            return LayoutBuilder(
              builder: (context, constraints) {
                final isDesktop = constraints.maxWidth >= 950;

                return SingleChildScrollView(
                  padding: EdgeInsets.symmetric(
                    horizontal: isDesktop ? 40 : 20,
                    vertical: 24,
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1250),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildHeader(count),

                          const SizedBox(height: 30),

                          if (_isUpdating)
                            const LinearProgressIndicator(
                              color: _green,
                              backgroundColor: _champagne,
                            ),

                          if (items.isEmpty)
                            Column(
                              children: [
                                _buildEmptyCart(),
                                const SizedBox(height: 24),
                                _buildSummary(total, count),
                              ],
                            )
                          else if (isDesktop)
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(flex: 7, child: _buildItems(items)),
                                const SizedBox(width: 32),
                                Expanded(
                                  flex: 4,
                                  child: _buildSummary(total, count),
                                ),
                              ],
                            )
                          else
                            Column(
                              children: [
                                _buildItems(items),
                                const SizedBox(height: 24),
                                _buildSummary(total, count),
                              ],
                            ),

                          const SizedBox(height: 35),

                          _buildFooter(),
                        ],
                      ),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  // En-tête éditorial
  Widget _buildHeader(int count) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'MARKET.',
                style: GoogleFonts.manrope(
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 5,
                  color: _green,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: _gold.withValues(alpha: 0.3)),
              ),
              child: const Icon(Icons.shopping_bag_outlined, color: _green),
            ),
          ],
        ),

        const SizedBox(height: 16),

        const Divider(color: Color(0xFFDAD8CF)),

        const SizedBox(height: 24),

        Text(
          'YOUR PERSONAL SELECTION',
          style: GoogleFonts.manrope(
            fontSize: 10,
            fontWeight: FontWeight.w800,
            letterSpacing: 3,
            color: _gold,
          ),
        ),

        const SizedBox(height: 12),

        Text(
          'Votre sélection.',
          style: GoogleFonts.playfairDisplay(
            fontSize: 40,
            height: 1.1,
            fontWeight: FontWeight.w600,
            color: _green,
          ),
        ),

        const SizedBox(height: 12),

        Text(
          '$count article(s) dans votre panier',
          style: GoogleFonts.manrope(fontSize: 14, color: _gold),
        ),
      ],
    ).animate().fadeIn(duration: 500.ms).slideY(begin: 0.04, end: 0);
  }

  // Liste des articles
  Widget _buildItems(List<CartItem> items) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'VOS ARTICLES',
                style: GoogleFonts.manrope(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 2,
                  color: _gold,
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),

        ...items.map(
          (item) => Padding(
            key: ValueKey(item.id),
            padding: const EdgeInsets.only(bottom: 16),
            child: _buildCartItem(item),
          ),
        ),
      ],
    );
  }

  // Carte Premium d'un article
  Widget _buildCartItem(CartItem item) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: _gold.withValues(alpha: 0.12)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(15),
            child: Image.network(
              item.imageUrl,
              width: 90,
              height: 145,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return const SizedBox(
                  width: 90,
                  height: 145,
                  child: ColoredBox(
                    color: Color(0xFFEAE7DF),
                    child: Center(
                      child: Icon(
                        Icons.checkroom_outlined,
                        size: 40,
                        color: _gold,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          const SizedBox(width: 14),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        item.brand.toUpperCase(),
                        style: GoogleFonts.manrope(
                          fontSize: 10,
                          letterSpacing: 1.5,
                          fontWeight: FontWeight.w800,
                          color: _gold,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Supprimer cet article',
                      onPressed: _isUpdating
                          ? null
                          : () => _performAction(
                              () => _cartService.removeFromCart(item.id),
                              successMessage: 'Article supprimé.',
                            ),
                      icon: const Icon(
                        Icons.close_rounded,
                        size: 19,
                        color: _gold,
                      ),
                    ),
                  ],
                ),

                Text(
                  item.title,
                  style: GoogleFonts.playfairDisplay(
                    fontSize: 21,
                    fontWeight: FontWeight.w600,
                    color: _green,
                  ),
                ),

                const SizedBox(height: 7),

                Text(
                  'Taille ${item.size} • ${item.category}',
                  style: GoogleFonts.manrope(fontSize: 11, color: _gold),
                ),

                const SizedBox(height: 8),

                Text(
                  '${item.price.toStringAsFixed(2)} DH / unité',
                  style: GoogleFonts.manrope(fontSize: 11, color: _gold),
                ),

                const SizedBox(height: 14),

                Wrap(
                  spacing: 12,
                  runSpacing: 10,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      'Quantité : ${item.quantity}',
                      style: GoogleFonts.manrope(
                        fontSize: 12,
                        color: _gold,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      '${item.totalPrice.toStringAsFixed(2)} DH',
                      style: GoogleFonts.manrope(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: _green,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Résumé du panier
  Widget _buildSummary(double total, int count) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(26),
      decoration: BoxDecoration(
        color: _green,
        borderRadius: BorderRadius.circular(26),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'MARKET / STUDIO',
            style: GoogleFonts.manrope(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 3,
              color: _champagne,
            ),
          ),

          const SizedBox(height: 18),

          Text(
            'Votre récapitulatif.',
            style: GoogleFonts.playfairDisplay(
              fontSize: 30,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),

          const SizedBox(height: 25),

          _buildSummaryRow('Nombre d’articles', '$count'),

          const SizedBox(height: 16),

          _buildSummaryRow('Sous-total', '${total.toStringAsFixed(2)} DH'),

          const SizedBox(height: 20),

          const Divider(color: Colors.white24),

          const SizedBox(height: 20),

          Text(
            'TOTAL DU PANIER',
            style: GoogleFonts.manrope(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 2,
              color: _champagne,
            ),
          ),

          const SizedBox(height: 10),

          Text(
            '${total.toStringAsFixed(2)} DH',
            style: GoogleFonts.playfairDisplay(
              fontSize: 36,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),

          const SizedBox(height: 18),

          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.lock_outline, color: _champagne, size: 16),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  'Votre panier personnel et sécurisé.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.manrope(fontSize: 10, color: _champagne),
                ),
              ),
            ],
          ),
        ],
      ),
    ).animate().fadeIn(duration: 500.ms);
  }

  Widget _buildSummaryRow(String label, String value) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: GoogleFonts.manrope(fontSize: 13, color: Colors.white70),
          ),
        ),
        Text(
          value,
          style: GoogleFonts.manrope(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
      ],
    );
  }

  // Panier vide
  Widget _buildEmptyCart() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 60),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(26),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(30),
            decoration: const BoxDecoration(
              color: _ivory,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.shopping_bag_outlined,
              size: 65,
              color: _green,
            ),
          ),

          const SizedBox(height: 26),

          Text(
            'Une sélection à créer.',
            textAlign: TextAlign.center,
            style: GoogleFonts.playfairDisplay(
              fontSize: 30,
              fontWeight: FontWeight.w600,
              color: _green,
            ),
          ),

          const SizedBox(height: 14),

          Text(
            'Votre panier est encore vide.\n'
            'Découvrez les pièces qui vous ressemblent.',
            textAlign: TextAlign.center,
            style: GoogleFonts.manrope(fontSize: 13, height: 1.7, color: _gold),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 500.ms);
  }

  // Signature Market Studio
  Widget _buildFooter() {
    return Column(
      children: [
        const Divider(color: Color(0xFFDAD8CF)),

        const SizedBox(height: 24),

        Text(
          'MARKET STUDIO',
          style: GoogleFonts.manrope(
            fontSize: 15,
            fontWeight: FontWeight.w800,
            letterSpacing: 5,
            color: _green,
          ),
        ),

        const SizedBox(height: 10),

        Text(
          'Designed for the extraordinary.',
          style: GoogleFonts.playfairDisplay(
            fontSize: 15,
            fontStyle: FontStyle.italic,
            color: _gold,
          ),
        ),

        const SizedBox(height: 20),
      ],
    );
  }
}
