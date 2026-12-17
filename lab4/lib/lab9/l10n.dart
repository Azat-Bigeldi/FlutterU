import 'package:flutter/widgets.dart';

/// Язык интерфейса. Виджеты, вызвавшие [TrContext.tr], перестраиваются сами.
class LanguageScope extends InheritedWidget {
  final bool isEnglish;

  const LanguageScope({
    super.key,
    required this.isEnglish,
    required super.child,
  });

  @override
  bool updateShouldNotify(LanguageScope old) => old.isEnglish != isEnglish;
}

extension TrContext on BuildContext {
  String tr(String ru, String en) {
    final scope = dependOnInheritedWidgetOfExactType<LanguageScope>();
    return scope?.isEnglish ?? false ? en : ru;
  }
}
