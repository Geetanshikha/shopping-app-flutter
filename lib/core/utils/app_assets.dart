class AppAssets {
  AppAssets._();

  static const String linenOvershirt = 'assets/images/products/overshirt.webp';

  static const String wirelessHeadphones = 'assets/images/products/headset.png';

  static const String ceramicLamp = 'assets/images/products/lamp.webp';

  static const String canvasSneakers = 'assets/images/products/sneaker.webp';

  static const String smartwatch = 'assets/images/products/smart_watch.jpg';

  static const String leatherWallet = 'assets/images/products/wallet.jpg';

  static const String bluetoothSpeaker =
      'assets/images/products/bluetooth_speaker.jpg';

  static const String mechanicalKeyboard =
      'assets/images/products/mechanicalkeyboard.jpg';

  static const String stainlessSteelBottle =
      'assets/images/products/stainless_bottle.jpg';

  static const String denimjacket = 'assets/images/products/danim_jacket.jpg';

  static const String gamingMouse = 'assets/images/products/gaming_mouse.jpg';

  static const String candles = 'assets/images/products/candles.jpg';

  static const String deskorganiser =
      'assets/images/products/deskorganiser.jpg';

  static const String earbuds = 'assets/images/products/earbuds.jpg';

  static const String headset = 'assets/images/products/headset.jpg';

  static const String runningShoes = 'assets/images/products/running_shoes.jpg';

  static const String backpack = 'assets/images/products/backpack.jpg';

  static String productImage(String? key) {
    return switch (key) {
      'linenOvershirt' => linenOvershirt,
      'wirelessHeadphones' => wirelessHeadphones,
      'ceramicLamp' => ceramicLamp,
      'canvasSneakers' => canvasSneakers,
      'smartwatch' => smartwatch,
      'leatherWallet' => leatherWallet,
      'bluetoothSpeaker' => bluetoothSpeaker,
      'mechanicalKeyboard' => mechanicalKeyboard,
      'stainlessSteelBottle' => stainlessSteelBottle,
      'denimjacket' => denimjacket,
      'gamingMouse' => gamingMouse,
      'candles' => candles,
      'runningShoes' => runningShoes,
      'earbuds' => earbuds,
      'backpack' => backpack,
      'deskorganiser' => deskorganiser,
      _ => backpack,
    };
  }
}
