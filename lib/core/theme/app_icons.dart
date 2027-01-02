import 'package:flutter/widgets.dart';

/// The icon size scale of StayNest. Every icon in the app uses one of these
/// sizes (the default is [md]). A test (`test/design_scale_test.dart`) fails
/// when another size is written in `lib/`.
class AppIconSize {
  AppIconSize._();

  /// Inside text, chips and small meta rows.
  static const double xs = 16;

  /// Buttons, list rows and inputs.
  static const double sm = 20;

  /// Default: app bars, cards and navigation.
  static const double md = 24;

  /// Feature tiles and avatars.
  static const double lg = 32;

  /// Empty states and big illustrations.
  static const double xl = 48;

  static const List<double> scale = [xs, sm, md, lg, xl];
}

/// Every icon used in StayNest, from the Phosphor icon set (MIT licensed, see
/// `assets/fonts/LICENSE-phosphor-icons.txt`).
///
/// The three Phosphor fonts are bundled in `assets/fonts/` and declared in
/// pubspec.yaml, so no extra package is needed. Names follow the Material icon
/// they replaced. Outlined icons use the Regular weight, solid icons use Fill,
/// and arrows and close/check marks use Bold. The trailing comment on each line
/// is the Phosphor icon name. To restyle an icon, change it here and it
/// updates everywhere.
class AppIcons {
  AppIcons._();

  static const IconData accountBalanceOutlined = IconData(0xe0b4, fontFamily: 'PhosphorRegular'); // bank
  static const IconData accountBalanceWallet = IconData(0xe68a, fontFamily: 'PhosphorFill'); // wallet
  static const IconData accountBalanceWalletOutlined = IconData(0xe68a, fontFamily: 'PhosphorRegular'); // wallet
  static const IconData accountCircleOutlined = IconData(0xe4c4, fontFamily: 'PhosphorRegular'); // userCircle
  static const IconData addBusinessRounded = IconData(0xe470, fontFamily: 'PhosphorFill'); // storefront
  static const IconData addHomeWorkRounded = IconData(0xe102, fontFamily: 'PhosphorFill'); // buildings
  static const IconData addPhotoAlternateOutlined = IconData(0xe2cc, fontFamily: 'PhosphorRegular'); // imageSquare
  static const IconData addRounded = IconData(0xe3d4, fontFamily: 'PhosphorBold'); // plus
  static const IconData analyticsOutlined = IconData(0xe150, fontFamily: 'PhosphorRegular'); // chartBar
  static const IconData apartmentRounded = IconData(0xe102, fontFamily: 'PhosphorFill'); // buildings
  static const IconData arrowBackRounded = IconData(0xe058, fontFamily: 'PhosphorBold'); // arrowLeft
  static const IconData arrowForwardIos = IconData(0xe13a, fontFamily: 'PhosphorBold'); // caretRight
  static const IconData arrowForwardIosRounded = IconData(0xe13a, fontFamily: 'PhosphorBold'); // caretRight
  static const IconData arrowForwardRounded = IconData(0xe06c, fontFamily: 'PhosphorBold'); // arrowRight
  static const IconData autoAwesome = IconData(0xe6a2, fontFamily: 'PhosphorFill'); // sparkle
  static const IconData autoAwesomeRounded = IconData(0xe6a2, fontFamily: 'PhosphorFill'); // sparkle
  static const IconData bedOutlined = IconData(0xe0cc, fontFamily: 'PhosphorRegular'); // bed
  static const IconData bedroomParentOutlined = IconData(0xe0cc, fontFamily: 'PhosphorRegular'); // bed
  static const IconData brokenImageOutlined = IconData(0xe7a8, fontFamily: 'PhosphorRegular'); // imageBroken
  static const IconData calendarMonth = IconData(0xe108, fontFamily: 'PhosphorFill'); // calendar
  static const IconData calendarMonthOutlined = IconData(0xe108, fontFamily: 'PhosphorRegular'); // calendar
  static const IconData calendarTodayOutlined = IconData(0xe10a, fontFamily: 'PhosphorRegular'); // calendarBlank
  static const IconData chatBubbleOutlineRounded = IconData(0xe168, fontFamily: 'PhosphorRegular'); // chatCircle
  static const IconData checkCircle = IconData(0xe184, fontFamily: 'PhosphorFill'); // checkCircle
  static const IconData checkCircleOutline = IconData(0xe184, fontFamily: 'PhosphorRegular'); // checkCircle
  static const IconData checkCircleRounded = IconData(0xe184, fontFamily: 'PhosphorFill'); // checkCircle
  static const IconData checkRounded = IconData(0xe182, fontFamily: 'PhosphorBold'); // check
  static const IconData circle = IconData(0xe18a, fontFamily: 'PhosphorFill'); // circle
  static const IconData close = IconData(0xe4f6, fontFamily: 'PhosphorBold'); // x
  static const IconData closeRounded = IconData(0xe4f6, fontFamily: 'PhosphorBold'); // x
  static const IconData compareArrowsRounded = IconData(0xe0a0, fontFamily: 'PhosphorBold'); // arrowsLeftRight
  static const IconData copyRounded = IconData(0xe1ca, fontFamily: 'PhosphorRegular'); // copy
  static const IconData creditCardOutlined = IconData(0xe1d2, fontFamily: 'PhosphorRegular'); // creditCard
  static const IconData currencyRupee = IconData(0xe558, fontFamily: 'PhosphorRegular'); // currencyInr
  static const IconData doorSlidingRounded = IconData(0xe61c, fontFamily: 'PhosphorFill'); // door
  static const IconData dropdown = IconData(0xe136, fontFamily: 'PhosphorBold'); // caretDown
  static const IconData emailOutlined = IconData(0xe218, fontFamily: 'PhosphorRegular'); // envelopeSimple
  static const IconData eventAvailableRounded = IconData(0xe712, fontFamily: 'PhosphorFill'); // calendarCheck
  static const IconData eventNoteRounded = IconData(0xe7b4, fontFamily: 'PhosphorFill'); // calendarDots
  static const IconData exploreOutlined = IconData(0xe1c8, fontFamily: 'PhosphorRegular'); // compass
  static const IconData favorite = IconData(0xe2a8, fontFamily: 'PhosphorFill'); // heart
  static const IconData favoriteBorder = IconData(0xe2a8, fontFamily: 'PhosphorRegular'); // heart
  static const IconData favoriteRounded = IconData(0xe2a8, fontFamily: 'PhosphorFill'); // heart
  static const IconData fiberNewRounded = IconData(0xe6a2, fontFamily: 'PhosphorFill'); // sparkle
  static const IconData gridViewRounded = IconData(0xe464, fontFamily: 'PhosphorFill'); // squaresFour
  static const IconData groups2Outlined = IconData(0xe4d6, fontFamily: 'PhosphorRegular'); // users
  static const IconData homeRounded = IconData(0xe2c2, fontFamily: 'PhosphorFill'); // house
  static const IconData homeWorkRounded = IconData(0xe2c4, fontFamily: 'PhosphorFill'); // houseLine
  static const IconData infoOutline = IconData(0xe2ce, fontFamily: 'PhosphorRegular'); // info
  static const IconData infoOutlineRounded = IconData(0xe2ce, fontFamily: 'PhosphorRegular'); // info
  static const IconData locationCityRounded = IconData(0xea6a, fontFamily: 'PhosphorFill'); // city
  static const IconData locationOn = IconData(0xe316, fontFamily: 'PhosphorFill'); // mapPin
  static const IconData locationOnOutlined = IconData(0xe316, fontFamily: 'PhosphorRegular'); // mapPin
  static const IconData locationOnRounded = IconData(0xe316, fontFamily: 'PhosphorFill'); // mapPin
  static const IconData lockOutline = IconData(0xe2fa, fontFamily: 'PhosphorRegular'); // lock
  static const IconData lockOutlineRounded = IconData(0xe2fa, fontFamily: 'PhosphorRegular'); // lock
  static const IconData lockResetRounded = IconData(0xe2fe, fontFamily: 'PhosphorRegular'); // lockKey
  static const IconData logoutRounded = IconData(0xe42a, fontFamily: 'PhosphorRegular'); // signOut
  static const IconData mailOutlineRounded = IconData(0xe218, fontFamily: 'PhosphorRegular'); // envelopeSimple
  static const IconData manageAccountsRounded = IconData(0xe4cc, fontFamily: 'PhosphorFill'); // userGear
  static const IconData mapOutlined = IconData(0xe31a, fontFamily: 'PhosphorRegular'); // mapTrifold
  static const IconData mapRounded = IconData(0xe31a, fontFamily: 'PhosphorFill'); // mapTrifold
  static const IconData meetingRoomOutlined = IconData(0xe61c, fontFamily: 'PhosphorRegular'); // door
  static const IconData meetingRoomRounded = IconData(0xe61c, fontFamily: 'PhosphorFill'); // door
  static const IconData moreVertical = IconData(0xe208, fontFamily: 'PhosphorBold'); // dotsThreeVertical
  static const IconData myLocationRounded = IconData(0xe1d6, fontFamily: 'PhosphorRegular'); // crosshair
  static const IconData nearMeOutlined = IconData(0xeade, fontFamily: 'PhosphorRegular'); // navigationArrow
  static const IconData nearMeRounded = IconData(0xeade, fontFamily: 'PhosphorFill'); // navigationArrow
  static const IconData notificationsActiveRounded = IconData(0xe5e8, fontFamily: 'PhosphorFill'); // bellRinging
  static const IconData notificationsNoneRounded = IconData(0xe0ce, fontFamily: 'PhosphorRegular'); // bell
  static const IconData notificationsOffOutlined = IconData(0xe0d4, fontFamily: 'PhosphorRegular'); // bellSlash
  static const IconData openInNewRounded = IconData(0xe5de, fontFamily: 'PhosphorRegular'); // arrowSquareOut
  static const IconData paymentOutlined = IconData(0xe1d2, fontFamily: 'PhosphorRegular'); // creditCard
  static const IconData paymentsOutlined = IconData(0xe588, fontFamily: 'PhosphorRegular'); // money
  static const IconData peopleAltRounded = IconData(0xe4d6, fontFamily: 'PhosphorFill'); // users
  static const IconData peopleOutlineRounded = IconData(0xe4d6, fontFamily: 'PhosphorRegular'); // users
  static const IconData person = IconData(0xe4c2, fontFamily: 'PhosphorFill'); // user
  static const IconData personAddAlt1Rounded = IconData(0xe4d0, fontFamily: 'PhosphorFill'); // userPlus
  static const IconData personOutline = IconData(0xe4c2, fontFamily: 'PhosphorRegular'); // user
  static const IconData personOutlineRounded = IconData(0xe4c2, fontFamily: 'PhosphorRegular'); // user
  static const IconData personRounded = IconData(0xe4c2, fontFamily: 'PhosphorFill'); // user
  static const IconData phoneAndroid = IconData(0xe1e0, fontFamily: 'PhosphorRegular'); // deviceMobile
  static const IconData phoneOutlined = IconData(0xe3b8, fontFamily: 'PhosphorRegular'); // phone
  static const IconData photoLibraryOutlined = IconData(0xe836, fontFamily: 'PhosphorRegular'); // images
  static const IconData radarRounded = IconData(0xe0f2, fontFamily: 'PhosphorRegular'); // broadcast
  static const IconData radioButtonChecked = IconData(0xeb08, fontFamily: 'PhosphorFill'); // radioButton
  static const IconData radioButtonUnchecked = IconData(0xe18a, fontFamily: 'PhosphorRegular'); // circle
  static const IconData rateReviewOutlined = IconData(0xe166, fontFamily: 'PhosphorRegular'); // chatCenteredText
  static const IconData refreshRounded = IconData(0xe036, fontFamily: 'PhosphorBold'); // arrowClockwise
  static const IconData saveOutlined = IconData(0xe248, fontFamily: 'PhosphorRegular'); // floppyDisk
  static const IconData schoolOutlined = IconData(0xe62c, fontFamily: 'PhosphorRegular'); // graduationCap
  static const IconData schoolRounded = IconData(0xe62c, fontFamily: 'PhosphorFill'); // graduationCap
  static const IconData search = IconData(0xe30c, fontFamily: 'PhosphorRegular'); // magnifyingGlass
  static const IconData searchOffRounded = IconData(0xe30e, fontFamily: 'PhosphorRegular'); // magnifyingGlassMinus
  static const IconData searchRounded = IconData(0xe30c, fontFamily: 'PhosphorBold'); // magnifyingGlass
  static const IconData sendRounded = IconData(0xe398, fontFamily: 'PhosphorFill'); // paperPlaneTilt
  static const IconData settingsOutlined = IconData(0xe270, fontFamily: 'PhosphorRegular'); // gear
  static const IconData shieldOutlined = IconData(0xe40a, fontFamily: 'PhosphorRegular'); // shield
  static const IconData starOutlineRounded = IconData(0xe46a, fontFamily: 'PhosphorRegular'); // star
  static const IconData starRounded = IconData(0xe46a, fontFamily: 'PhosphorFill'); // star
  static const IconData supportAgentRounded = IconData(0xe584, fontFamily: 'PhosphorFill'); // headset
  static const IconData timelineRounded = IconData(0xe39c, fontFamily: 'PhosphorRegular'); // path
  static const IconData travelExploreRounded = IconData(0xe28a, fontFamily: 'PhosphorRegular'); // globeHemisphereEast
  static const IconData tuneRounded = IconData(0xe432, fontFamily: 'PhosphorRegular'); // sliders
  static const IconData verifiedRounded = IconData(0xe606, fontFamily: 'PhosphorFill'); // sealCheck
  static const IconData verifiedUserOutlined = IconData(0xe40c, fontFamily: 'PhosphorRegular'); // shieldCheck
  static const IconData visibilityOffOutlined = IconData(0xe224, fontFamily: 'PhosphorRegular'); // eyeSlash
  static const IconData visibilityOutlined = IconData(0xe220, fontFamily: 'PhosphorRegular'); // eye
  static const IconData walletRounded = IconData(0xe68a, fontFamily: 'PhosphorFill'); // wallet
  static const IconData wavingHandRounded = IconData(0xe580, fontFamily: 'PhosphorFill'); // handWaving
  static const IconData windowRounded = IconData(0xe0f4, fontFamily: 'PhosphorRegular'); // browser
  static const IconData workOutline = IconData(0xe0ee, fontFamily: 'PhosphorRegular'); // briefcase
}
