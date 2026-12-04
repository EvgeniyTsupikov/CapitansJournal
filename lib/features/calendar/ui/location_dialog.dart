// lib/features/calendar/ui/location_dialog.dart
//
// Диалог выбора локации дня: страна → город → место из команды
// #location или произвольный текст. Возвращает строку или null.

import 'package:flutter/material.dart';
import 'package:flutter_test_logger/features/commands/models/command.dart';

/// Показывает диалог и возвращает выбранную локацию (null — отмена).
Future<String?> showLocationDialog(
  BuildContext context, {
  required String? currentLocation,
  required Command locationCommand,
}) {
  final isEnglish = Localizations.localeOf(context).languageCode == 'en';
  return showDialog<String>(
    context: context,
    builder: (context) => LocationDialog(
      currentLocation: currentLocation,
      locationCommand: locationCommand,
      isEnglish: isEnglish,
    ),
  );
}

/// Диалог выбора локации с иерархией страна → город → место.
class LocationDialog extends StatefulWidget {
  final String? currentLocation;
  final Command locationCommand;
  final bool isEnglish;

  const LocationDialog({
    super.key,
    required this.currentLocation,
    required this.locationCommand,
    required this.isEnglish,
  });

  @override
  State<LocationDialog> createState() => _LocationDialogState();
}

class _LocationDialogState extends State<LocationDialog> {
  LocationValue? _selectedCountry;
  LocationValue? _selectedCity;
  LocationValue? _selectedLocation;
  late final TextEditingController _customController;

  @override
  void initState() {
    super.initState();
    _customController =
        TextEditingController(text: widget.currentLocation ?? '');
    if (widget.currentLocation != null) {
      _parseCurrentLocation(widget.currentLocation!);
    }
  }

  @override
  void dispose() {
    _customController.dispose();
    super.dispose();
  }

  /// Отмечает в списках страну/город/место, которые есть в текущей локации.
  void _parseCurrentLocation(String location) {
    for (final country in widget.locationCommand.values) {
      if (location.contains(country.name)) {
        _selectedCountry = country;
        for (final city in country.children) {
          if (location.contains(city.name)) {
            _selectedCity = city;
            for (final loc in city.children) {
              if (location.contains(loc.name)) {
                _selectedLocation = loc;
                break;
              }
            }
            break;
          }
        }
        break;
      }
    }
  }

  String? _getSelectedPath() {
    if (_selectedLocation != null &&
        _selectedCity != null &&
        _selectedCountry != null) {
      return '${_selectedCountry!.name} > ${_selectedCity!.name} > ${_selectedLocation!.name}';
    } else if (_selectedCity != null && _selectedCountry != null) {
      return '${_selectedCountry!.name} > ${_selectedCity!.name}';
    } else if (_selectedCountry != null) {
      return _selectedCountry!.name;
    } else if (_customController.text.trim().isNotEmpty) {
      return _customController.text.trim();
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final en = widget.isEnglish;
    return AlertDialog(
      title: Text(en ? 'Select Location' : 'Выберите локацию'),
      content: SizedBox(
        width: double.maxFinite,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                en ? 'Country:' : 'Страна:',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              ...widget.locationCommand.values.map((country) {
                return RadioListTile<LocationValue>(
                  title: Text(country.name),
                  value: country,
                  groupValue: _selectedCountry,
                  onChanged: (value) {
                    setState(() {
                      _selectedCountry = value;
                      _selectedCity = null;
                      _selectedLocation = null;
                    });
                  },
                );
              }),
              if (_selectedCountry != null &&
                  _selectedCountry!.children.isNotEmpty) ...[
                const Divider(),
                Text(
                  en ? 'City:' : 'Город:',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                ..._selectedCountry!.children.map((city) {
                  return RadioListTile<LocationValue>(
                    title: Text(city.name),
                    value: city,
                    groupValue: _selectedCity,
                    onChanged: (value) {
                      setState(() {
                        _selectedCity = value;
                        _selectedLocation = null;
                      });
                    },
                  );
                }),
              ],
              if (_selectedCity != null &&
                  _selectedCity!.children.isNotEmpty) ...[
                const Divider(),
                Text(
                  en ? 'Location:' : 'Локация:',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                ..._selectedCity!.children.map((location) {
                  return RadioListTile<LocationValue>(
                    title: Text(location.name),
                    value: location,
                    groupValue: _selectedLocation,
                    onChanged: (value) {
                      setState(() => _selectedLocation = value);
                    },
                  );
                }),
              ],
              const Divider(),
              TextField(
                controller: _customController,
                decoration: InputDecoration(
                  labelText: en ? 'Custom location' : 'Произвольная локация',
                  hintText: en ? 'Enter location' : 'Введите локацию',
                ),
                onChanged: (value) {
                  setState(() {
                    if (value.trim().isNotEmpty) {
                      _selectedCountry = null;
                      _selectedCity = null;
                      _selectedLocation = null;
                    }
                  });
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(en ? 'Cancel' : 'Отмена'),
        ),
        TextButton(
          onPressed: _getSelectedPath() != null
              ? () => Navigator.pop(context, _getSelectedPath())
              : null,
          child: Text(en ? 'Save' : 'Сохранить'),
        ),
      ],
    );
  }
}
