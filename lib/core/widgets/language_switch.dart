import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:movie_app/colors/app_colors.dart';

class LanguageSwitch extends StatefulWidget {
  final bool initialIsEnglish;
  final ValueChanged<bool>? onChanged;

  const LanguageSwitch({
    super.key,
    this.initialIsEnglish = true,
    this.onChanged,
  });

  @override
  State<LanguageSwitch> createState() => _LanguageSwitchState();
}

class _LanguageSwitchState extends State<LanguageSwitch> {
  late bool _isEnglish;

  @override
  void initState() {
    super.initState();
    _isEnglish = widget.initialIsEnglish;
  }

  void _selectLanguage(bool isEnglish) {
    if (_isEnglish == isEnglish) return;
    setState(() {
      _isEnglish = isEnglish;
    });
    widget.onChanged?.call(isEnglish);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: AppColors.black,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(
          color: AppColors.yellow,
          width: 1.5,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _FlagItem(
            assetPath: 'assets/images/LR.svg',
            isSelected: _isEnglish,
            onTap: () => _selectLanguage(true),
          ),
          const SizedBox(width: 12),
          _FlagItem(
            assetPath: 'assets/images/EG.svg',
            isSelected: !_isEnglish,
            onTap: () => _selectLanguage(false),
          ),
        ],
      ),
    );
  }
}

class _FlagItem extends StatelessWidget {
  final String assetPath;
  final bool isSelected;
  final VoidCallback onTap;

  const _FlagItem({
    required this.assetPath,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: isSelected ? AppColors.yellow : Colors.transparent,
            width: 2.5,
          ),
        ),
        child: ClipOval(
          child: SvgPicture.asset(
            assetPath,
            width: 26,
            height: 26,
            fit: BoxFit.cover,
          ),
        ),
      ),
    );
  }
}
