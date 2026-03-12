import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/base/base_controller.dart';
import '../../../core/services/gemini_service.dart';

enum ChatSender { assistant, user }

class ChatMessage {
  final ChatSender sender;
  final String text;
  final String time;

  ChatMessage({required this.sender, required this.text, required this.time});
}

class AiChatController extends BaseController {
  final GeminiService _geminiService = GeminiServiceImpl();
  final RxString contextText = ''.obs;

  final RxList<ChatMessage> messages = <ChatMessage>[].obs;

  final TextEditingController inputController = TextEditingController();
  final ScrollController scrollController = ScrollController();

  final RxBool isLoading = false.obs;

  void setInitialContext(String originalText, String summaryText) {
    contextText.value = originalText;
    messages.clear();
    messages.add(
      ChatMessage(
        sender: ChatSender.user,
        text: originalText,
        time: _formatTime(TimeOfDay.now()),
      ),
    );
    messages.add(
      ChatMessage(
        sender: ChatSender.assistant,
        text: summaryText,
        time: _formatTime(TimeOfDay.now()),
      ),
    );
    _scrollToEnd();
  }

  Future<void> sendMessage() async {
    final String trimmed = inputController.text.trim();
    if (trimmed.isEmpty || isLoading.value) return;

    final ChatMessage userMessage = ChatMessage(
      sender: ChatSender.user,
      text: trimmed,
      time: _formatTime(TimeOfDay.now()),
    );

    messages.add(userMessage);
    inputController.clear();
    _scrollToEnd();

    isLoading.value = true;
    try {
      final response = await _geminiService.chat(trimmed, contextText.value);
      final ChatMessage assistantMessage = ChatMessage(
        sender: ChatSender.assistant,
        text: response,
        time: _formatTime(TimeOfDay.now()),
      );
      messages.add(assistantMessage);
    } catch (e) {
      Get.snackbar('Error', 'Failed to get response: $e');
    } finally {
      isLoading.value = false;
      _scrollToEnd();
    }
  }

  Future<void> summarizeText() async {
    final String trimmed = inputController.text.trim();
    if (trimmed.isEmpty || isLoading.value) return;

    final ChatMessage userMessage = ChatMessage(
      sender: ChatSender.user,
      text: trimmed,
      time: _formatTime(TimeOfDay.now()),
    );

    messages.add(userMessage);
    inputController.clear();
    _scrollToEnd();

    isLoading.value = true;
    try {
      final response = await _geminiService.summarize(trimmed);
      contextText.value = trimmed; // Update context for subsequent chat
      final ChatMessage assistantMessage = ChatMessage(
        sender: ChatSender.assistant,
        text: response,
        time: _formatTime(TimeOfDay.now()),
      );
      messages.add(assistantMessage);
    } catch (e) {
      Get.snackbar('Error', 'Failed to summarize: $e');
    } finally {
      isLoading.value = false;
      _scrollToEnd();
    }
  }

  String _formatTime(TimeOfDay timeOfDay) {
    final int hour = timeOfDay.hourOfPeriod == 0 ? 12 : timeOfDay.hourOfPeriod;
    final String minute = timeOfDay.minute.toString().padLeft(2, '0');
    final String period = timeOfDay.period == DayPeriod.am ? 'AM' : 'PM';
    return '$hour:$minute $period';
  }

  void _scrollToEnd() {
    if (!scrollController.hasClients) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      scrollController.animateTo(
        scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  void onReady() {
    super.onReady();
    _scrollToEnd();
  }

  @override
  void onClose() {
    inputController.dispose();
    scrollController.dispose();
    super.onClose();
  }
}
