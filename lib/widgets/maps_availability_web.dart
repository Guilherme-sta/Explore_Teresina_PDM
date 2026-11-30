import 'dart:js_interop';

@JS('exploreTeresinaMapsReady')
external JSBoolean? get _mapsReady;

bool get mapsAvailable => _mapsReady?.toDart ?? false;
