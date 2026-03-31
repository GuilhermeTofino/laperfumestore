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
        return 'L P S Dev';
      case Flavor.homolog:
        return 'L P S Hml';
      case Flavor.prod:
        return 'L P S';
    }
  }

}
