import 'package:flutter/material.dart';
import 'package:movie_app/core/constants/app_colors.dart';
import 'package:movie_app/core/constants/assets_manager.dart';
import 'package:movie_app/core/widgets/flag_item.dart';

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
          FlagItem(
            assetPath: AssetsManager.lebanonFlag,
            isSelected: _isEnglish,
            onTap: () => _selectLanguage(true),
          ),
          const SizedBox(width: 12),
          FlagItem(
            assetPath: AssetsManager.egyptFlag,
            isSelected: !_isEnglish,
            onTap: () => _selectLanguage(false),
          ),
        ],
      ),
    );
  }
}
