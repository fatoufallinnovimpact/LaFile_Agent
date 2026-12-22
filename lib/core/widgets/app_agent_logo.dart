import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../utils/app_constants.dart';

/// Logo SVG officiel de l'application La File Agent (`assets/images/lafile_agent_logo.svg`).
class AppAgentLogo extends StatelessWidget {
  final double size;

  const AppAgentLogo({
    super.key,
    this.size = AppConstants.logoSizePin,
  });

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      AppConstants.agentLogoSvg,
      width: size,
      height: size,
    );
  }
}
