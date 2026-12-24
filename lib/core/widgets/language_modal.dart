import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../features/auth/domain/bloc/auth_bloc.dart';
import '../utils/app_colors.dart';
import '../utils/app_constants.dart';

/// Modale de sélection de langue (Français / English) avec drapeaux,
/// inspirée de Crone Particulier et adaptée à la palette La File Agent.
class LanguageModal {
  LanguageModal._();

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      isDismissible: true,
      enableDrag: true,
      backgroundColor: AppColors.transparent,
      builder: (_) => _LanguageModalContent(parentContext: context),
    );
  }
}

/// Bouton compact avec drapeau actif : bascule directement FR <-> EN en un tap (sans modale).
class LanguageFlagButton extends StatelessWidget {
  const LanguageFlagButton({super.key});

  @override
  Widget build(BuildContext context) {
    final isEn = context.locale.languageCode == 'en';
    final flagPath = isEn ? AppConstants.flagEnPng : AppConstants.flagFrPng;
    final code = isEn ? 'EN' : 'FR';

    return Material(
      color: AppColors.card,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: () {
          final nextCode = isEn ? 'fr' : 'en';
          context.setLocale(Locale(nextCode));
          context.read<AuthBloc>().add(AuthLanguageChanged(nextCode));
        },
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.sep),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(flagPath, width: 18, height: 18),
              const SizedBox(width: 6),
              Text(
                code,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.navy,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LanguageModalContent extends StatefulWidget {
  final BuildContext parentContext;

  const _LanguageModalContent({required this.parentContext});

  @override
  State<_LanguageModalContent> createState() => _LanguageModalContentState();
}

class _LanguageModalContentState extends State<_LanguageModalContent> {
  late String _selected;

  @override
  void initState() {
    super.initState();
    _selected = widget.parentContext.locale.languageCode;
  }

  Future<void> _select(String code) async {
    setState(() => _selected = code);
    context.read<AuthBloc>().add(AuthLanguageChanged(code));
    await context.setLocale(Locale(code));
    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppConstants.radiusSheet),
        ),
      ),
      padding: EdgeInsets.fromLTRB(20, 12, 20, bottomPadding + 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.sep2,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'common.language_modal_title'.tr(),
                style: const TextStyle(
                  color: AppColors.text,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              GestureDetector(
                onTap: () => Navigator.of(context).pop(),
                child: const Icon(
                  Icons.close,
                  color: AppColors.text2,
                  size: 22,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _LanguageCard(
            flagPath: AppConstants.flagFrPng,
            label: 'common.language_french'.tr(),
            isSelected: _selected == 'fr',
            onTap: () => _select('fr'),
          ),
          const SizedBox(height: 12),
          _LanguageCard(
            flagPath: AppConstants.flagEnPng,
            label: 'common.language_english'.tr(),
            isSelected: _selected == 'en',
            onTap: () => _select('en'),
          ),
        ],
      ),
    );
  }
}

class _LanguageCard extends StatelessWidget {
  final String flagPath;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _LanguageCard({
    required this.flagPath,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.navy3 : AppColors.grouped,
          borderRadius: BorderRadius.circular(AppConstants.radiusGroup),
          border: Border.all(
            color: isSelected ? AppColors.navy : AppColors.transparent,
            width: 1.8,
          ),
        ),
        child: Row(
          children: [
            Image.asset(flagPath, width: 28, height: 28),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  color: AppColors.text,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected ? AppColors.navy : AppColors.card,
                border: isSelected
                    ? null
                    : Border.all(color: AppColors.sep2, width: 2),
              ),
              child: isSelected
                  ? const Icon(Icons.check, color: AppColors.white, size: 14)
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
