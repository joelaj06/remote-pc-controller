enum RemoteKeyboardKey {
  enter('ENTER'),
  esc('ESC'),
  tab('TAB'),
  space('SPACE'),
  backspace('BACKSPACE'),
  up('UP'),
  down('DOWN'),
  left('LEFT'),
  right('RIGHT'),
  ctrl('CTRL'),
  shift('SHIFT'),
  alt('ALT'),
  win('WIN'),
  f1('F1'),
  f2('F2'),
  f3('F3'),
  f4('F4'),
  f5('F5'),
  f6('F6'),
  f7('F7'),
  f8('F8'),
  f9('F9'),
  f10('F10'),
  f11('F11'),
  f12('F12');

  final String value;
  const RemoteKeyboardKey(this.value);
}
