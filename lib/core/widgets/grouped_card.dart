import 'package:flutter/material.dart';
import '../utils/app_colors.dart';
import '../utils/app_constants.dart';
import '../utils/app_text_styles.dart';

class GroupTitle extends StatelessWidget {
  final String text;
  final EdgeInsetsGeometry margin;

  const GroupTitle(
    this.text, {
    super.key,
    this.margin = const EdgeInsets.fromLTRB(4, 18, 4, 6),
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: margin,
      child: Text(
        text.toUpperCase(),
        style: AppTextStyles.groupTitle,
      ),
    );
  }
}

class GroupFooter extends StatelessWidget {
  final String text;
  final TextAlign textAlign;

  const GroupFooter(
    this.text, {
    super.key,
    this.textAlign = TextAlign.left,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 6, 4, 0),
      child: Text(
        text,
        textAlign: textAlign,
        style: AppTextStyles.groupFoot,
      ),
    );
  }
}

/// Carte groupée iOS (`.group`) avec séparateurs de 1px indentés à 14px.
class GroupedCard extends StatelessWidget {
  final List<Widget> children;
  final EdgeInsetsGeometry margin;

  const GroupedCard({
    super.key,
    required this.children,
    this.margin = const EdgeInsets.symmetric(vertical: 10),
  });

  @override
  Widget build(BuildContext context) {
    final separated = <Widget>[];
    for (var i = 0; i < children.length; i++) {
      if (i > 0) {
        separated.add(
          const Padding(
            padding: EdgeInsets.only(left: 14),
            child: Divider(height: 1, thickness: 1, color: AppColors.sep),
          ),
        );
      }
      separated.add(children[i]);
    }
    return Container(
      margin: margin,
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppConstants.radiusGroup),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: separated,
      ),
    );
  }
}
