import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/providers/data_providers.dart';

class ProductCard extends ConsumerWidget {
  final String id;
  final String imageUrl;
  final String name;
  final double price;
  final double? originalPrice;
  final String currency;
  final double rating;
  final List<Color> colors;
  final VoidCallback? onTap;
  final bool isNew;

  const ProductCard({
    super.key,
    required this.id,
    required this.imageUrl,
    required this.name,
    required this.price,
    this.originalPrice,
    this.currency = 'EGP',
    this.rating = 4.5,
    this.colors = const [],
    this.onTap,
    this.isNew = false,
  });

  static final TextStyle _nameStyle = GoogleFonts.inter(
    fontSize: 12.5,
    fontWeight: FontWeight.w500,
    color: const Color(0xFF1C1C1C),
    height: 1.35,
  );

  static final TextStyle _priceStyle = GoogleFonts.inter(
    fontSize: 13,
    fontWeight: FontWeight.w700,
    color: const Color(0xFF1C1C1C),
  );

  static final TextStyle _oldPriceStyle = GoogleFonts.inter(
    fontSize: 11,
    color: const Color(0xFF999999),
    decoration: TextDecoration.lineThrough,
  );

  static final TextStyle _ratingTextStyle = GoogleFonts.inter(
    fontSize: 10,
    color: const Color(0xFF888888),
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isWishlisted = ref.watch(
      wishlistProvider.select((w) => w.contains(id)),
    );

    final discountPct =
        (originalPrice != null && originalPrice! > 0 && originalPrice! > price)
            ? (((originalPrice! - price) / originalPrice!) * 100).round()
            : 0;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints.expand(),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFF2F2F2), width: 1),
        ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Hero(
                        tag: 'product_image_$id',
                        child: Image.asset(
                          imageUrl.isEmpty ? 'assets/logo.png' : imageUrl,
                          fit: BoxFit.cover,
                          cacheWidth: 400,
                          cacheHeight: 500,
                          filterQuality: FilterQuality.low,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              color: const Color(0xFFF2F2F2),
                              child: const Center(
                                child: Icon(
                                  Icons.image_not_supported_outlined,
                                  color: Color(0xFFBBBBBB),
                                  size: 30,
                                ),
                              ),
                            );
                          },
                        ),
                      ),

                      Positioned.fill(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              stops: const [0.55, 1.0],
                              colors: [
                                Colors.transparent,
                                Colors.black.withOpacity(0.08),
                              ],
                            ),
                          ),
                        ),
                      ),

                      Positioned(
                        top: 10,
                        left: 10,
                        right: 10,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (discountPct > 0)
                              _Badge(
                                text: '-$discountPct%',
                                color: const Color(0xFFE11D48),
                              )
                            else if (isNew)
                              const _Badge(
                                text: 'NEW',
                                color: Colors.black87,
                              )
                            else
                              const SizedBox.shrink(),
                            _WishlistButton(
                              isWishlisted: isWishlisted,
                              onTap: () => ref
                                  .read(wishlistProvider.notifier)
                                  .toggleWishlist(id),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: _nameStyle,
                      ),
                      const SizedBox(height: 5),
                      _StarRating(rating: rating),
                      const SizedBox(height: 5),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Flexible(
                            child: Text(
                              '$currency ${price.toStringAsFixed(0)}',
                              overflow: TextOverflow.ellipsis,
                              style: _priceStyle,
                            ),
                          ),
                          if (originalPrice != null) ...[
                            const SizedBox(width: 5),
                            Flexible(
                              child: Text(
                                originalPrice!.toStringAsFixed(0),
                                overflow: TextOverflow.ellipsis,
                                style: _oldPriceStyle,
                              ),
                            ),
                          ],
                        ],
                      ),
                      if (colors.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            for (final c in colors.take(5)) ...[
                              Container(
                                width: 12,
                                height: 12,
                                margin: const EdgeInsets.only(right: 5),
                                decoration: BoxDecoration(
                                  color: c,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: const Color(0xFFDDDDDD),
                                    width: 1,
                                  ),
                                ),
                              ),
                            ],
                            if (colors.length > 5)
                              Text(
                                '+${colors.length - 5}',
                                style: const TextStyle(
                                  fontSize: 10,
                                  color: Color(0xFF999999),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final String text;
  final Color color;

  const _Badge({
    required this.text,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: Colors.white,
          letterSpacing: 0.3,
        ),
      ),
    );
  }
}

class _WishlistButton extends StatelessWidget {
  final bool isWishlisted;
  final VoidCallback onTap;

  const _WishlistButton({
    required this.isWishlisted,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: isWishlisted ? const Color(0xFFFF4D6A) : Colors.white,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.10),
              blurRadius: 4,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Center(
          child: Icon(
            isWishlisted
                ? Icons.favorite_rounded
                : Icons.favorite_border_rounded,
            size: 16,
            color: isWishlisted ? Colors.white : const Color(0xFF555555),
          ),
        ),
      ),
    );
  }
}

class _StarRating extends StatelessWidget {
  final double rating;

  const _StarRating({required this.rating});

  @override
  Widget build(BuildContext context) {
    final fullStars = rating.floor();
    final hasHalfStar = rating - fullStars >= 0.5;

    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (int i = 0; i < 5; i++)
            if (i < fullStars)
              const Icon(
                Icons.star_rounded,
                size: 11,
                color: Color(0xFFF59E0B),
              )
            else if (i == fullStars && hasHalfStar)
              const Icon(
                Icons.star_half_rounded,
                size: 11,
                color: Color(0xFFF59E0B),
              )
            else
              const Icon(
                Icons.star_outline_rounded,
                size: 11,
                color: Color(0xFFCCCCCC),
              ),
          const SizedBox(width: 3),
          Text(
            rating.toStringAsFixed(1),
            style: _ProductCardTextStyles.ratingTextStyle,
          ),
        ],
      ),
    );
  }
}

class _ProductCardTextStyles {
  static final TextStyle ratingTextStyle = GoogleFonts.inter(
    fontSize: 10,
    color: const Color(0xFF888888),
  );
}