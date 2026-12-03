enum RelaxSound {
  rain('Rain', 'Soft patter on a window', 'sounds/rain.wav'),
  ocean('Ocean', 'Slow waves in the distance', 'sounds/ocean.wav');

  const RelaxSound(this.title, this.subtitle, this.asset);

  final String title;
  final String subtitle;
  final String asset;
}
