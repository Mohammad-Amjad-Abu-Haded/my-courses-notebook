import 'package:flutter/foundation.dart';

import '../data/ai_repository.dart';
import '../data/app_exception.dart';

class AiState extends ChangeNotifier {
  AiState(this._repository);

  final AiRepository _repository;

  String? answer;
  String? error;
  bool isLoading = false;

  void clear() {
    answer = null;
    error = null;
    notifyListeners();
  }

  Future<void> ask(String question, {int? courseId}) async {
    isLoading = true;
    answer = null;
    error = null;
    notifyListeners();
    try {
      answer = await _repository.ask(question, courseId: courseId);
    } catch (e) {
      error = errorMessage(e);
    }
    isLoading = false;
    notifyListeners();
  }
}
