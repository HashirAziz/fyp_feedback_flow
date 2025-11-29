import 'package:get/get.dart';
import '../models/chat_message.dart';
import '../repository/chat_repository.dart';

class ChatController extends GetxController {
  final ChatRepository _chatRepository = ChatRepository();

  final RxList<ChatMessage> messages = <ChatMessage>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool isTyping = false.obs;

  @override
  void onInit() {
    super.onInit();
    _addWelcomeMessage();
  }

  void _addWelcomeMessage() {
    messages.add(
      ChatMessage(
        sender: 'bot',
        text: "Hello! I'm here to help with any transport-related questions.",
        timestamp: DateTime.now(),
      ),
    );
  }

  Future<void> sendMessage(String text) async {
    if (text.trim().isEmpty) return;

    // Add user message
    final userMessage = ChatMessage(
      sender: 'user',
      text: text.trim(),
      timestamp: DateTime.now(),
    );
    messages.add(userMessage);

    // Show typing indicator
    isTyping.value = true;
    isLoading.value = true;

    try {
      // Simulate minimum typing time for better UX
      await Future.delayed(const Duration(milliseconds: 1500));

      final response = await _chatRepository.sendMessage(text.trim());

      // Add bot response
      final botMessage = ChatMessage(
        sender: 'bot',
        text: response,
        timestamp: DateTime.now(),
      );
      messages.add(botMessage);
    } catch (e) {
      // Add error message
      final errorMessage = ChatMessage(
        sender: 'bot',
        text: "Sorry, I'm having trouble connecting. Try again.",
        timestamp: DateTime.now(),
        isError: true,
      );
      messages.add(errorMessage);
    } finally {
      isLoading.value = false;
      isTyping.value = false;
    }
  }

  void clearChat() {
    messages.clear();
    _addWelcomeMessage();
  }
}
