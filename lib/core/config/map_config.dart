class MapConfig {
  static const apiKey = 'cb1_5re5_1_f7de577decc6f3055332bdca';

  static String tileUrl({String style = 'voyager'}) =>
      'https://basemaps.cartocdn.com/rastertiles/$style/{z}/{x}/{y}.png'
      '?key=${Uri.encodeQueryComponent(apiKey)}';
}
