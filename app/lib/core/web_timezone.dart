import 'dart:js_interop';

@JS('Intl.DateTimeFormat')
extension type _DateTimeFormat._(JSObject _) implements JSObject {
  external _DateTimeFormat();

  external _ResolvedOptions resolvedOptions();
}

extension type _ResolvedOptions._(JSObject _) implements JSObject {
  external String get timeZone;
}

@JS('Intl.supportedValuesOf')
external JSArray<JSString> _supportedValuesOf(String key);

/// The browser's IANA timezone, e.g. "Europe/Berlin".
String detectTimezone() {
  try {
    return _DateTimeFormat().resolvedOptions().timeZone;
  } catch (_) {
    return 'UTC';
  }
}

/// All IANA timezones the browser knows about.
List<String> supportedTimezones() {
  try {
    final browserZones = _supportedValuesOf('timeZone').toDart;
    final zones = browserZones.map((zone) => zone.toDart).toList();

    if (!zones.contains('UTC')) {
      zones.insert(0, 'UTC');
    }

    return zones;
  } catch (_) {
    return const ['UTC'];
  }
}
