/// Single source of truth for all spacing, widths, heights, font sizes (`sp`),
/// icon sizes, and corner radii across the application.
abstract final class AppDimens {
  // Spacing scale (8pt grid + compact 4/6/12/20)
  static const double s2 = 2;
  static const double s3 = 3;
  static const double s4 = 4;
  static const double s6 = 6;
  static const double s8 = 8;
  static const double s10 = 10;
  static const double s12 = 12;
  static const double s16 = 16;
  static const double s20 = 20;
  static const double s24 = 24;
  static const double s32 = 32;

  // Font sizes (sp)
  static const double sp12 = 12;
  static const double sp15 = 15;
  static const double sp18 = 18;
  static const double sp32 = 32;

  // Corner radii
  static const double r6 = 6;
  static const double r12 = 12;
  static const double r16 = 16;
  static const double r20 = 20;
  static const double r24 = 24;
  static const double r28 = 28;

  // Icon sizes
  static const double iconXs = 14;
  static const double iconSm = 16;
  static const double iconAccount = 18;
  static const double iconMd = 22;
  static const double iconLg = 28;
  static const double iconXl = 32;
  static const double iconEmpty = 38;

  // Component dimensions (heights / widths / strokes / blurs)
  static const double categoryTileWidth = 86;
  static const double categoryTileHeight = 98;
  static const double categoryTileRadius = 12;
  static const double categoryIconContainerSize = 58;
  static const double categoryIconSize = 20;
  static const double categoryIconRadius = 12;
  static const double categoryTilePadding = 8;
  static const double categoryGridSpacing = 10;
  static const double dotSm = 7;
  static const double dotMd = 10;
  static const double dotLg = 14;
  static const double chipHeight = 40;
  static const double chipRowHeight = 42;
  static const double categoryChipRowHeight = 44;
  static const double pillTabHeight = 44;
  static const double keypadKeyHeight = 48;
  static const double keypadEqualsMinWidth = 44;
  static const double keypadEqualsHeight = 36;
  static const double avatarSm = 24;
  static const double avatarMd = 32;
  static const double avatarLg = 42;
  static const double budgetRingSize = 46;
  static const double buttonHeight = 52;
  static const double quickActionSize = 52;
  static const double successBadgeSize = 56;
  static const double centerFabSize = 56;
  static const double centerFabOffsetY = -10;
  static const double bottomBarHeight = 68;
  static const double emptyBadgeSize = 80;
  static const double bottomBarClearance = 96;
  static const double budgetCardWidth = 124;
  static const double budgetCarouselHeight = 120;
  static const double accountCarouselHeight = 152;
  static const double shimmerHeroHeight = 156;
  static const double chartHeight = 220;
  static const double pieChartHeight = 210;
  static const double pieCenterRadius = 38;
  static const double pieSectionRadius = 64;
  static const double chartBarWidth = 14;
  static const double progressBarHeight = 8;
  static const double progressStroke = 5;
  static const double stickyHeaderHeight = 40;
  static const double hideBlurSigma = 7;
  static const double shadowBlur = 20;
  static const double shadowOffsetY = 8;
}
