import 'package:flutter/material.dart';
import 'package:movie_app/core/constants/app_colors.dart';

/// Horizontally scrollable pill bar for selecting a movie genre.
class GenreTabBar extends StatefulWidget {
  final List<String> genres;
  final String selectedGenre;
  final ValueChanged<String> onSelect;

  const GenreTabBar({
    super.key,
    required this.genres,
    required this.selectedGenre,
    required this.onSelect,
  });

  @override
  State<GenreTabBar> createState() => _GenreTabBarState();
}

class _GenreTabBarState extends State<GenreTabBar> {
  final Map<String, GlobalKey> _itemKeys = {};

  @override
  void initState() {
    super.initState();
    _scheduleEnsureSelectedVisible();
  }

  @override
  void didUpdateWidget(covariant GenreTabBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedGenre != widget.selectedGenre ||
        oldWidget.genres != widget.genres) {
      _scheduleEnsureSelectedVisible();
    }
  }

  void _scheduleEnsureSelectedVisible() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final key = _itemKeys[widget.selectedGenre];
      final targetContext = key?.currentContext;
      if (targetContext == null) return;
      Scrollable.ensureVisible(
        targetContext,
        alignment: 0.35,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: widget.genres.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final genre = widget.genres[index];
          final isSelected = genre == widget.selectedGenre;
          final key = _itemKeys.putIfAbsent(genre, GlobalKey.new);

          return GestureDetector(
            key: key,
            onTap: () => widget.onSelect(genre),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: const EdgeInsets.symmetric(horizontal: 20),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isSelected ? AppColors.yellow : Colors.transparent,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: AppColors.yellow,
                  width: 2,
                ),
              ),
              child: Text(
                genre,
                style: TextStyle(
                  color: isSelected ? AppColors.black : AppColors.yellow,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
