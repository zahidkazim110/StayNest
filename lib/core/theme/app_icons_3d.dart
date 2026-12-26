import 'package:flutter/widgets.dart';

/// Realistic 3D versions of the app's object icons.
///
/// The artwork is Microsoft's Fluent Emoji (3D), MIT licensed, see
/// `assets/icons3d/LICENSE-fluent-emoji.txt`. Controls such as arrows, close,
/// search and the show/hide eye have no 3D version and stay as Phosphor icons.
///
/// Icons are matched by font and code point. Each line below is
/// `'<font>/<code point>': '<image name>'`, followed by the Phosphor icon name.
class AppIcons3D {
  AppIcons3D._();

  static const Map<String, String> _images = {
    'PhosphorRegular/57524': 'bank', // bank
    'PhosphorRegular/57680': 'bar_chart', // chartBar
    'PhosphorRegular/57548': 'bed', // bed
    'PhosphorFill/58856': 'bell', // bellRinging
    'PhosphorRegular/57550': 'bell', // bell
    'PhosphorRegular/57556': 'bell_with_slash', // bellSlash
    'PhosphorRegular/57582': 'briefcase', // briefcase
    'PhosphorFill/59154': 'calendar', // calendarCheck
    'PhosphorFill/57732': 'check_mark_button', // checkCircle
    'PhosphorFill/58886': 'check_mark_button', // sealCheck
    'PhosphorRegular/57732': 'check_mark_button', // checkCircle
    'PhosphorFill/60010': 'cityscape', // city
    'PhosphorRegular/58712': 'coin', // currencyInr
    'PhosphorFill/60126': 'compass', // navigationArrow
    'PhosphorRegular/57800': 'compass', // compass
    'PhosphorRegular/60126': 'compass', // navigationArrow
    'PhosphorFill/58480': 'convenience_store', // storefront
    'PhosphorRegular/57810': 'credit_card', // creditCard
    'PhosphorFill/58908': 'door', // door
    'PhosphorRegular/58908': 'door', // door
    'PhosphorRegular/57880': 'envelope', // envelopeSimple
    'PhosphorRegular/57928': 'floppy_disk', // floppyDisk
    'PhosphorRegular/58060': 'framed_picture', // imageSquare
    'PhosphorRegular/59446': 'framed_picture', // images
    'PhosphorFill/58572': 'gear', // userGear
    'PhosphorRegular/57968': 'gear', // gear
    'PhosphorRegular/57994': 'globe_showing_asia_australia', // globeHemisphereEast
    'PhosphorFill/58924': 'graduation_cap', // graduationCap
    'PhosphorRegular/58924': 'graduation_cap', // graduationCap
    'PhosphorFill/58756': 'headphone', // headset
    'PhosphorFill/58050': 'house', // house
    'PhosphorFill/58052': 'house_with_garden', // houseLine
    'PhosphorRegular/58062': 'information', // info
    'PhosphorRegular/58106': 'locked', // lock
    'PhosphorRegular/58110': 'locked_with_key', // lockKey
    'PhosphorRegular/58126': 'magnifying_glass_tilted_left', // magnifyingGlassMinus
    'PhosphorRegular/57824': 'mobile_phone', // deviceMobile
    'PhosphorRegular/58760': 'money_with_wings', // money
    'PhosphorFill/57602': 'office_building', // buildings
    'PhosphorFill/58562': 'person', // user
    'PhosphorFill/58576': 'person', // userPlus
    'PhosphorFill/58582': 'person', // users
    'PhosphorRegular/58562': 'person', // user
    'PhosphorRegular/58564': 'person', // userCircle
    'PhosphorRegular/58582': 'person', // users
    'PhosphorFill/59018': 'purse', // wallet
    'PhosphorRegular/59018': 'purse', // wallet
    'PhosphorFill/58024': 'red_heart', // heart
    'PhosphorFill/58134': 'round_pushpin', // mapPin
    'PhosphorRegular/58134': 'round_pushpin', // mapPin
    'PhosphorRegular/57586': 'satellite_antenna', // broadcast
    'PhosphorRegular/58378': 'shield', // shield
    'PhosphorRegular/58380': 'shield', // shieldCheck
    'PhosphorFill/59042': 'sparkles', // sparkle
    'PhosphorRegular/57702': 'speech_balloon', // chatCenteredText
    'PhosphorRegular/57704': 'speech_balloon', // chatCircle
    'PhosphorFill/59316': 'spiral_calendar', // calendarDots
    'PhosphorFill/58474': 'star', // star
    'PhosphorFill/57608': 'tear_off_calendar', // calendar
    'PhosphorRegular/57608': 'tear_off_calendar', // calendar
    'PhosphorRegular/57610': 'tear_off_calendar', // calendarBlank
    'PhosphorRegular/58296': 'telephone_receiver', // phone
    'PhosphorFill/58752': 'waving_hand', // handWaving
    'PhosphorRegular/57588': 'window', // browser
    'PhosphorFill/58138': 'world_map', // mapTrifold
    'PhosphorRegular/58138': 'world_map', // mapTrifold
  };

  /// Asset path of the 3D version of [icon], or null when it has none.
  static String? assetFor(IconData icon) {
    final image = _images['${icon.fontFamily}/${icon.codePoint}'];

    return image == null ? null : 'assets/icons3d/$image.png';
  }
}
