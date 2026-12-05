// lib/features/notes/ui/capitalize_new_line_formatter.dart

import 'package:flutter/services.dart';

/// TextInputFormatter для автоматической капитализации первой буквы в новой строке
class CapitalizeNewLineFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    // Если текст не изменился, возвращаем как есть
    if (oldValue.text == newValue.text) {
      return newValue;
    }

    // Получаем позицию курсора
    final cursorPosition = newValue.selection.baseOffset;
    
    // Если текст стал длиннее (добавлен символ) и курсор не в начале
    if (newValue.text.length > oldValue.text.length && cursorPosition > 0) {
      // Получаем только что введенный символ (он находится на позиции cursorPosition - 1)
      final insertedCharIndex = cursorPosition - 1;
      
      if (insertedCharIndex < newValue.text.length) {
        final insertedChar = newValue.text[insertedCharIndex];
        
        // Проверяем, является ли введенный символ первой буквой в строке
        // (т.е. перед ним только пробелы и символ новой строки)
        bool isFirstCharInLine = true;
        for (int i = insertedCharIndex - 1; i >= 0; i--) {
          final char = newValue.text[i];
          if (char == '\n') {
            break; // Нашли начало строки
          } else if (char != ' ' && char != '\t') {
            isFirstCharInLine = false;
            break;
          }
        }
        
        // Если это первая буква в строке и она в нижнем регистре, делаем её заглавной
        if (isFirstCharInLine && _isLetter(insertedChar) && !_isUpperCase(insertedChar)) {
          final newText = newValue.text.substring(0, insertedCharIndex) +
              insertedChar.toUpperCase() +
              newValue.text.substring(insertedCharIndex + 1);
          
          return TextEditingValue(
            text: newText,
            selection: TextSelection.collapsed(offset: cursorPosition),
          );
        }
      }
    } else if (cursorPosition == 1 && newValue.text.isNotEmpty) {
      // Если курсор на позиции 1 (только что введен первый символ)
      final firstChar = newValue.text[0];
      if (_isLetter(firstChar) && !_isUpperCase(firstChar)) {
        final newText = firstChar.toUpperCase() + newValue.text.substring(1);
        return TextEditingValue(
          text: newText,
          selection: TextSelection.collapsed(offset: 1),
        );
      }
    }

    return newValue;
  }

  bool _isLetter(String char) {
    return char.toLowerCase() != char.toUpperCase();
  }

  bool _isUpperCase(String char) {
    return char == char.toUpperCase() && char != char.toLowerCase();
  }
}
