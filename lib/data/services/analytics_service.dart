/// Immutable zero-PII product analytics event record.
class AnalyticsEvent {
  const AnalyticsEvent({
    required this.name,
    required this.timestamp,
    this.properties = const <String, Object>{},
  });

  final String name;
  final DateTime timestamp;
  final Map<String, Object> properties;
}

/// Privacy-first analytics contract. Implementations must never transmit bank
/// credentials, item names, or free-text descriptions.
abstract interface class AnalyticsService {
  void track(String eventName, [Map<String, Object> properties = const {}]);
}

/// In-memory local analytics recorder used in MVP builds and automated tests.
class LocalAnalyticsService implements AnalyticsService {
  final List<AnalyticsEvent> _events = <AnalyticsEvent>[];

  List<AnalyticsEvent> get events => List<AnalyticsEvent>.unmodifiable(_events);

  @override
  void track(
    String eventName, [
    Map<String, Object> properties = const <String, Object>{},
  ]) {
    _events.add(
      AnalyticsEvent(
        name: eventName,
        timestamp: DateTime.now(),
        properties: Map<String, Object>.unmodifiable(properties),
      ),
    );
  }

  void clear() => _events.clear();
}
