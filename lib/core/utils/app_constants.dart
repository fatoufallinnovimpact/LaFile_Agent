import 'dart:ui';

/// Constantes globales de l'application La File Agent (assets, dimensions, règles).
class AppConstants {
  AppConstants._();

  // Localisation
  static const String translationsPath = 'assets/translations';
  static const List<Locale> supportedLocales = [Locale('fr'), Locale('en')];
  static const Locale fallbackLocale = Locale('fr');
  static const String flagFrPng = 'assets/images/la-france.png';
  static const String flagEnPng = 'assets/images/royaume-uni.png';

  // Identité
  static const String appName = 'La File Agent';
  static const String organizationName = 'Port autonome de Dakar';

  // Assets Images & Logo
  static const String agentLogoSvg = 'assets/images/lafile_agent_logo.svg';
  static const String wordmarkLightSvg = 'assets/images/lafile_wordmark_light.svg';
  static const String agentIconPng = 'assets/images/lafile_agent_icon.png';
  static const String logoDarkPng = 'assets/images/La-File-logo-dark.png';
  static const String logoLightPng = 'assets/images/La-File-logo-light.png';
  static const String logoDarkBgMarinePng =
      'assets/images/La-File-logo-dark-fond-marine.png';
  static const String logoLightBgWhitePng =
      'assets/images/La-File-logo-light-fond-blanc.png';

  // Timings Splash & Onboarding
  static const Duration splashAnimDuration = Duration(milliseconds: 2200);
  static const Duration splashHoldDuration = Duration(milliseconds: 3600);
  static const Duration onboardingPageDuration = Duration(milliseconds: 420);

  // Dimensions Splash & Onboarding
  static const double splashLogoWidth = 250.0;
  static const double onboardingHeaderLogoHeight = 24.0;
  static const double onboardingHeroHeight = 236.0;
  static const double onboardingDotHeight = 5.0;
  static const double onboardingDotActiveWidth = 22.0;
  static const double onboardingDotInactiveWidth = 6.0;

  // Assets Icônes SVG
  static const String icBox = 'assets/icons/ic_box.svg';
  static const String icScan = 'assets/icons/ic_scan.svg';
  static const String icTruck = 'assets/icons/ic_truck.svg';
  static const String icShield = 'assets/icons/ic_shield.svg';
  static const String icBack = 'assets/icons/ic_back.svg';
  static const String icChev = 'assets/icons/ic_chev.svg';
  static const String icCheck = 'assets/icons/ic_check.svg';
  static const String icClose = 'assets/icons/ic_close.svg';
  static const String icLock = 'assets/icons/ic_lock.svg';
  static const String icWifiOff = 'assets/icons/ic_wifi_off.svg';
  static const String icCamera = 'assets/icons/ic_camera.svg';
  static const String icPin = 'assets/icons/ic_pin.svg';
  static const String icInfo = 'assets/icons/ic_info.svg';

  // Règles d'authentification
  static const int agentPinLength = 6;
  static const int maxPinTries = 5;
  static const int defaultStartMinutes = 460; // 07:40

  // Rayons
  static const double radiusSmall = 7.0;
  static const double radiusMedium = 9.0;
  static const double radiusChip = 11.0;
  static const double radiusGroup = 12.0;
  static const double radiusInput = 12.0;
  static const double radiusButton = 14.0;
  static const double radiusHero = 16.0;
  static const double radiusSheet = 22.0;
  static const double radiusViewfinderFrame = 22.0;

  // Dimensions UI
  static const double bigButtonHeight = 50.0;
  static const double smallButtonHeight = 28.0;
  static const double inputHeight = 46.0;
  static const double chipHeight = 22.0;
  static const double cellMinHeight = 44.0;
  static const double avatarSizeSm = 30.0;
  static const double avatarSizeLg = 48.0;
  static const double logoSizeLogin = 72.0;
  static const double logoSizePin = 56.0;
  static const double pinKeySize = 74.0;
  static const double pinDotSize = 14.0;
  static const double viewfinderHeight = 260.0;
  static const double viewfinderFrameSize = 170.0;
  static const double photoPreviewHeight = 120.0;
  static const double occupancyWarnThreshold = 0.85;

  // Espacements
  static const double spacingXs = 4.0;
  static const double spacingSm = 8.0;
  static const double spacingMd = 12.0;
  static const double spacingLg = 16.0;
  static const double spacingXl = 24.0;
}
