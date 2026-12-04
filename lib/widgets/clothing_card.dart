import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:shimmer/shimmer.dart';

import 'clothing_image.dart';
import '../models/clothing.dart';
import '../theme/app_theme.dart';

class ClothingCard extends StatefulWidget {
  final Clothing clothing;
  final VoidCallback onTap;
  final int index;

  const ClothingCard({
    super.key,
    required this.clothing,
    required this.onTap,
    this.index = 0,
  });

  @override
  State<ClothingCard> createState() => _ClothingCardState();
}

class _ClothingCardState extends State<ClothingCard> {
  bool _isHovered = false;

  static const Color _gold = Color(0xFF8A7860);
  static const Color _ivory = Color(0xFFEAE7DF);

  Clothing get clothing => widget.clothing;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
          cursor: SystemMouseCursors.click,

          onEnter: (_) {
            setState(() => _isHovered = true);
          },

          onExit: (_) {
            setState(() => _isHovered = false);
          },

          child: Semantics(
            button: true,
            label: 'Voir ${clothing.title}',

            child: Material(
              color: Colors.transparent,

              child: InkWell(
                onTap: widget.onTap,
                borderRadius: BorderRadius.circular(20),

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [
                    // Image immersive
                    Expanded(child: _buildImage()),

                    const SizedBox(height: 14),

                    // Marque et numéro
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            clothing.brand.toUpperCase(),

                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,

                            style: GoogleFonts.manrope(
                              fontSize: 10,
                              letterSpacing: 2,
                              fontWeight: FontWeight.w700,
                              color: _gold,
                            ),
                          ),
                        ),

                        Text(
                          (widget.index + 1).toString().padLeft(2, '0'),

                          style: GoogleFonts.manrope(
                            fontSize: 11,
                            color: _gold,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 6),

                    // Titre du vêtement
                    Text(
                      clothing.title,

                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,

                      style: GoogleFonts.playfairDisplay(
                        fontSize: 19,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textPrimary,
                      ),
                    ),

                    const SizedBox(height: 10),

                    // Taille et catégorie
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),

                          decoration: BoxDecoration(
                            border: Border.all(color: const Color(0xFFD5D3CA)),
                            borderRadius: BorderRadius.circular(6),
                          ),

                          child: Text(
                            clothing.size,

                            style: GoogleFonts.manrope(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.primary,
                            ),
                          ),
                        ),

                        const SizedBox(width: 8),

                        Expanded(
                          child: Text(
                            clothing.category,

                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,

                            style: GoogleFonts.manrope(
                              fontSize: 11,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 10),

                    const Divider(height: 1, color: Color(0xFFDAD8CF)),

                    const SizedBox(height: 10),

                    // Prix et bouton de détail
                    Row(
                      children: [
                        Expanded(
                          child: Text.rich(
                            TextSpan(
                              children: [
                                TextSpan(
                                  text: clothing.price.toStringAsFixed(2),

                                  style: GoogleFonts.manrope(
                                    fontSize: 19,
                                    fontWeight: FontWeight.w800,
                                    color: AppTheme.primary,
                                  ),
                                ),

                                TextSpan(
                                  text: ' DH',

                                  style: GoogleFonts.manrope(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                    color: _gold,
                                  ),
                                ),
                              ],
                            ),

                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),

                        const SizedBox(width: 4),

                        AnimatedContainer(
                          duration: const Duration(milliseconds: 250),

                          width: 38,
                          height: 38,

                          decoration: BoxDecoration(
                            shape: BoxShape.circle,

                            color: _isHovered
                                ? const Color(0xFFB9A481)
                                : AppTheme.primary,
                          ),

                          child: const Icon(
                            Icons.arrow_outward_rounded,
                            size: 19,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        )
        .animate()
        .fadeIn(duration: 500.ms, delay: (widget.index % 8 * 80).ms)
        .slideY(
          begin: 0.08,
          end: 0,
          duration: 500.ms,
          curve: Curves.easeOutCubic,
        );
  }

  Widget _buildImage() {
    return Hero(
      tag: 'clothing-${clothing.id}',

      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),

        child: Stack(
          fit: StackFit.expand,

          children: [
            // Zoom fluide au survol
            AnimatedScale(
              scale: _isHovered ? 1.07 : 1.0,

              duration: const Duration(milliseconds: 450),

              curve: Curves.easeOutCubic,

              child: ClothingImage(
                imageUrl: clothing.imageUrl,
                fit: BoxFit.cover,
                loadingWidget: _buildSkeleton(),
                errorWidget: _buildImagePlaceholder(),
              ),
            ),

            // Dégradé discret
            Positioned.fill(
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,

                      colors: [
                        Colors.black.withValues(alpha: 0.10),
                        Colors.transparent,
                        Colors.transparent,
                        Colors.black.withValues(alpha: 0.12),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // Signature de la collection
            Positioned(
              top: 12,
              left: 12,

              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),

                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.92),
                  borderRadius: BorderRadius.circular(30),
                ),

                child: Text(
                  'STUDIO',

                  style: GoogleFonts.manrope(
                    fontSize: 9,
                    letterSpacing: 1.5,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.primary,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSkeleton() {
    return Shimmer.fromColors(
      baseColor: _ivory,
      highlightColor: const Color(0xFFFAF9F6),

      child: Container(color: Colors.white),
    );
  }

  Widget _buildImagePlaceholder() {
    return Container(
      color: _ivory,

      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,

          children: [
            const Icon(
              Icons.checkroom_outlined,
              size: 42,
              color: AppTheme.primary,
            ),

            const SizedBox(height: 10),

            Text(
              'MARKET',

              style: GoogleFonts.manrope(
                fontSize: 11,
                letterSpacing: 3,
                fontWeight: FontWeight.w700,
                color: AppTheme.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
