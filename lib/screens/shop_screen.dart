import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:shimmer/shimmer.dart';

import '../models/clothing.dart';
import '../services/clothing_service.dart';
import '../theme/app_theme.dart';
import '../widgets/clothing_card.dart';
import 'clothing_detail_screen.dart';

class ShopScreen extends StatefulWidget {
  const ShopScreen({super.key});

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> {
  final ClothingService _clothingService = ClothingService();

  final TextEditingController _searchController = TextEditingController();

  late final Stream<List<Clothing>> _clothesStream;

  String _searchQuery = '';
  String _selectedCategory = 'Tout';

  static const Color _ivory = Color(0xFFF5F3EE);
  static const Color _gold = Color(0xFF8A7860);
  static const Color _champagne = Color(0xFFD4C4A5);

  @override
  void initState() {
    super.initState();
    _clothesStream = _clothingService.getClothes();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Clothing> _filterClothes(List<Clothing> clothes) {
    final query = _searchQuery.trim().toLowerCase();

    return clothes.where((clothing) {
      final matchesCategory =
          _selectedCategory == 'Tout' || clothing.category == _selectedCategory;

      final matchesSearch =
          clothing.title.toLowerCase().contains(query) ||
          clothing.brand.toLowerCase().contains(query) ||
          clothing.category.toLowerCase().contains(query) ||
          clothing.size.toLowerCase().contains(query);

      return matchesCategory && matchesSearch;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: _ivory,

      child: SafeArea(
        child: StreamBuilder<List<Clothing>>(
          stream: _clothesStream,

          builder: (context, snapshot) {
            final clothes = snapshot.data ?? [];

            final filteredClothes = _filterClothes(clothes);

            final categories = [
              'Tout',
              ...clothes
                  .map((clothing) => clothing.category)
                  .where((category) => category != 'Tout')
                  .toSet(),
            ];

            return LayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.maxWidth;

                final columns = width >= 1200
                    ? 4
                    : width >= 750
                    ? 3
                    : width >= 340
                    ? 2
                    : 1;

                return Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1400),

                    child: CustomScrollView(
                      slivers: [
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),

                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,

                              children: [
                                _buildHeader(),

                                const SizedBox(height: 28),

                                _buildHeroBanner(),

                                const SizedBox(height: 28),

                                _buildSearchBar(),

                                const SizedBox(height: 20),

                                _buildCategories(categories),

                                const SizedBox(height: 32),

                                _buildSectionTitle(filteredClothes.length),

                                const SizedBox(height: 24),
                              ],
                            ),
                          ),
                        ),

                        if (snapshot.hasError)
                          SliverToBoxAdapter(
                            child: _buildMessage(
                              Icons.cloud_off_outlined,
                              'Une erreur est survenue',
                              snapshot.error.toString(),
                            ),
                          )
                        else if (snapshot.connectionState ==
                                ConnectionState.waiting &&
                            !snapshot.hasData)
                          SliverPadding(
                            padding: const EdgeInsets.symmetric(horizontal: 24),

                            sliver: SliverGrid(
                              gridDelegate:
                                  SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: columns,
                                    crossAxisSpacing: 20,
                                    mainAxisSpacing: 28,
                                    mainAxisExtent: 360,
                                  ),

                              delegate: SliverChildBuilderDelegate(
                                (context, index) => _buildSkeleton(),
                                childCount: 4,
                              ),
                            ),
                          )
                        else if (filteredClothes.isEmpty)
                          SliverToBoxAdapter(
                            child: _buildMessage(
                              Icons.search_off_rounded,
                              'Aucun article trouvé',
                              'Essayez une autre recherche.',
                            ),
                          )
                        else
                          SliverPadding(
                            padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),

                            sliver: SliverGrid(
                              gridDelegate:
                                  SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: columns,
                                    crossAxisSpacing: 20,
                                    mainAxisSpacing: 32,
                                    mainAxisExtent: width >= 750 ? 430 : 350,
                                  ),

                              delegate: SliverChildBuilderDelegate((
                                context,
                                index,
                              ) {
                                final clothing = filteredClothes[index];

                                return ClothingCard(
                                  key: ValueKey(clothing.id),
                                  clothing: clothing,
                                  index: index,

                                  onTap: () {
                                    _openClothing(clothing);
                                  },
                                );
                              }, childCount: filteredClothes.length),
                            ),
                          ),

                        SliverToBoxAdapter(child: _buildFooter()),
                      ],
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
  Widget _buildHeader() {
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
                      color: AppTheme.primary,
                    ),
                  ),
                ),

                Container(
                  width: 46,
                  height: 46,

                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: const Color(0xFFD5D3CA)),
                  ),

                  child: const Icon(
                    Icons.shopping_bag_outlined,
                    color: AppTheme.primary,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            const Divider(color: Color(0xFFDAD8CF)),

            const SizedBox(height: 20),

            Text(
              'THE WINTER EDIT / 2026',

              style: GoogleFonts.manrope(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 3,
                color: _gold,
              ),
            ),

            const SizedBox(height: 12),

            Text(
              'Beyond the ordinary.',

              style: GoogleFonts.playfairDisplay(
                fontSize: 36,
                height: 1.15,
                fontWeight: FontWeight.w600,
                color: AppTheme.primary,
              ),
            ),

            const SizedBox(height: 12),

            Text(
              'Des pièces choisies. Un style affirmé.',

              style: GoogleFonts.manrope(
                fontSize: 14,
                color: AppTheme.textSecondary,
              ),
            ),
          ],
        )
        .animate()
        .fadeIn(duration: 600.ms)
        .slideY(begin: 0.05, end: 0, duration: 600.ms);
  }

  // Bannière premium
  Widget _buildHeroBanner() {
    return Container(
      height: 260,
      width: double.infinity,
      clipBehavior: Clip.antiAlias,

      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        color: AppTheme.primary,
      ),

      child: Stack(
        fit: StackFit.expand,

        children: [
          Image.network(
            'https://images.unsplash.com/'
            'photo-1483985988355-763728e1935b?w=1200',

            fit: BoxFit.cover,

            errorBuilder: (context, error, stackTrace) {
              return const ColoredBox(color: AppTheme.primary);
            },
          ),

          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,

                colors: [
                  Colors.transparent,
                  Color(0xD9183C32),
                  Color(0xFF183C32),
                ],
              ),
            ),
          ),

          Positioned(
            top: 20,
            right: 20,

            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),

              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(30),
                border: Border.all(color: _champagne),
              ),

              child: Text(
                'STUDIO 01',

                style: GoogleFonts.manrope(
                  fontSize: 10,
                  letterSpacing: 2,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          ),

          Positioned(
            left: 24,
            right: 24,
            bottom: 26,

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                Text(
                  'COLLECTION EXCLUSIVE',

                  style: GoogleFonts.manrope(
                    fontSize: 10,
                    letterSpacing: 3,
                    fontWeight: FontWeight.w700,
                    color: _champagne,
                  ),
                ),

                const SizedBox(height: 10),

                Text(
                  "L'art du style.",

                  style: GoogleFonts.playfairDisplay(
                    fontSize: 36,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),

                const SizedBox(height: 10),

                Text(
                  'Découvrez notre sélection exclusive.',

                  style: GoogleFonts.manrope(
                    fontSize: 12,
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 700.ms, delay: 150.ms);
  }

  // Recherche dynamique
  Widget _buildSearchBar() {
    return TextField(
      controller: _searchController,

      onChanged: (value) {
        setState(() {
          _searchQuery = value;
        });
      },

      style: GoogleFonts.manrope(fontSize: 14),

      decoration: InputDecoration(
        hintText: 'Rechercher une pièce...',

        hintStyle: GoogleFonts.manrope(
          fontSize: 13,
          color: AppTheme.textSecondary,
        ),

        prefixIcon: const Icon(Icons.search_rounded, color: AppTheme.primary),

        suffixIcon: _searchQuery.isNotEmpty
            ? IconButton(
                icon: const Icon(Icons.close_rounded),

                onPressed: () {
                  _searchController.clear();

                  setState(() {
                    _searchQuery = '';
                  });
                },
              )
            : null,

        filled: true,
        fillColor: Colors.white,

        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(40),
          borderSide: const BorderSide(color: Color(0xFFDAD8CF)),
        ),

        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(40),
          borderSide: const BorderSide(color: AppTheme.primary, width: 1.5),
        ),
      ),
    );
  }

  // Filtres par catégorie
  Widget _buildCategories(List<String> categories) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,

      child: Row(
        children: categories.map((category) {
          final selected = _selectedCategory == category;

          return Padding(
            padding: const EdgeInsets.only(right: 10),

            child: GestureDetector(
              onTap: () {
                setState(() {
                  _selectedCategory = category;
                });
              },

              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),

                padding: const EdgeInsets.symmetric(
                  horizontal: 22,
                  vertical: 13,
                ),

                decoration: BoxDecoration(
                  color: selected ? AppTheme.primary : const Color(0xFFEAE7DF),

                  borderRadius: BorderRadius.circular(40),
                ),

                child: Text(
                  category,

                  style: GoogleFonts.manrope(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,

                    color: selected ? Colors.white : AppTheme.primary,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  // Titre de la section produits
  Widget _buildSectionTitle(int count) {
    return Row(
      children: [
        Expanded(
          child: Text(
            'La sélection.',

            style: GoogleFonts.playfairDisplay(
              fontSize: 30,
              fontWeight: FontWeight.w600,
              color: AppTheme.primary,
            ),
          ),
        ),

        Text(
          '${count.toString().padLeft(2, '0')} ARTICLES',

          style: GoogleFonts.manrope(
            fontSize: 10,
            letterSpacing: 1.5,
            fontWeight: FontWeight.w700,
            color: _gold,
          ),
        ),
      ],
    );
  }

  // Chargement moderne
  Widget _buildSkeleton() {
    return Shimmer.fromColors(
      baseColor: const Color(0xFFE2DFD7),
      highlightColor: Colors.white,

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
              ),
            ),
          ),

          const SizedBox(height: 16),

          Container(width: 65, height: 12, color: Colors.white),

          const SizedBox(height: 12),

          Container(width: 140, height: 18, color: Colors.white),

          const SizedBox(height: 12),

          Container(width: 90, height: 14, color: Colors.white),
        ],
      ),
    );
  }

  // Message d'erreur ou catalogue vide
  Widget _buildMessage(IconData icon, String title, String description) {
    return Padding(
      padding: const EdgeInsets.all(40),

      child: Column(
        children: [
          Icon(icon, size: 60, color: AppTheme.primary),

          const SizedBox(height: 20),

          Text(
            title,
            textAlign: TextAlign.center,

            style: GoogleFonts.playfairDisplay(
              fontSize: 24,
              fontWeight: FontWeight.w600,
              color: AppTheme.primary,
            ),
          ),

          const SizedBox(height: 10),

          Text(
            description,
            textAlign: TextAlign.center,

            style: GoogleFonts.manrope(color: AppTheme.textSecondary),
          ),
        ],
      ),
    );
  }

  // Navigation vers le détail du vêtement
  void _openClothing(Clothing clothing) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => ClothingDetailScreen(clothing: clothing),
      ),
    );
  }

  // Signature de la marque
  Widget _buildFooter() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 30, 24, 40),

      child: Column(
        children: [
          const Divider(color: Color(0xFFDAD8CF)),

          const SizedBox(height: 24),

          Text(
            'MARKET STUDIO',

            style: GoogleFonts.manrope(
              fontSize: 16,
              letterSpacing: 5,
              fontWeight: FontWeight.w800,
              color: AppTheme.primary,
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
        ],
      ),
    );
  }
}
