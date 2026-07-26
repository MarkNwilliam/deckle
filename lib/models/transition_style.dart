enum TransitionStyle {
  none('None', ''),
  fade('Fade', 'fade'),
  dissolve('Dissolve', 'dissolve'),
  wipeLeft('Wipe Left', 'wipeleft'),
  wipeRight('Wipe Right', 'wiperight'),
  slideLeft('Slide Left', 'slideleft'),
  slideRight('Slide Right', 'slideright'),
  circleOpen('Circle Open', 'circleopen'),
  circleClose('Circle Close', 'circleclose'),
  pixelize('Pixelize', 'pixelize'),
  diagtl('Diagonal TL', 'diagtl'),
  smoothRight('Smooth Right', 'smoothright');

  const TransitionStyle(this.label, this.ffmpegName);
  final String label;
  final String ffmpegName;

  bool get hasTransition => ffmpegName.isNotEmpty;
}
