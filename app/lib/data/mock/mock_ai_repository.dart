import '../ai_repository.dart';
import 'mock_store.dart';

class MockAiRepository implements AiRepository {
  @override
  Future<String> ask(String question, {int? courseId}) async {
    await simulateDelay();
    return 'AI assistant will be connected in a later phase.';
  }
}
