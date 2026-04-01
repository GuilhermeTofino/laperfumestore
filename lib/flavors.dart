enum Flavor {
  dev,
  homolog,
  prod,
}

class F {
  static late final Flavor appFlavor;

  static String get name => appFlavor.name;

  static String get title {
    switch (appFlavor) {
      case Flavor.dev:
        return 'LPStore Dev';
      case Flavor.homolog:
        return 'LPStore Hml';
      case Flavor.prod:
        return 'LPStore';
    }
  }

}
