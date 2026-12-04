// lib/app/route_observer.dart
import 'package:flutter/widgets.dart';

/// Сообщает экранам, когда поверх них открывается или закрывается другой
/// экран, меню или диалог.
final RouteObserver<ModalRoute<void>> routeObserver =
    RouteObserver<ModalRoute<void>>();
