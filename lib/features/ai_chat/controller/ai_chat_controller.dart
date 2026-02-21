import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/base/base_controller.dart';

enum ChatSender {
  assistant,
  user,
}

class ChatMessage {
  final ChatSender sender;
  final String text;
  final String time;

  ChatMessage({
    required this.sender,
    required this.text,
    required this.time,
  });
}

class AiChatController extends BaseController {
  final RxList<ChatMessage> messages = <ChatMessage>[
    ChatMessage(
      sender: ChatSender.assistant,
      text:
          'Hello! I have processed the notes from today\'s product sync. I can help you summarize the main goals or list assigned tasks. What would you like to know?',
      time: '10:2 AM',
    ),
    ChatMessage(
      sender: ChatSender.user,
      text:
          'Hello! I\'ve processed the notes from today\'s product sync, I can help?',
      time: '10:2 AM',
    ),
    ChatMessage(
      sender: ChatSender.assistant,
      text:
          'Hello! I have processed the notes from today\'s product sync. I can help you summarize the main goals or list assigned tasks. What would you like to know?',
      time: '10:2 AM',
    ),
    ChatMessage(
      sender: ChatSender.user,
      text:
          'Hello! I\'ve processed the notes from today\'s product sync, I can help?',
      time: '10:2 AM',
    ),
  ].obs;

  final TextEditingController inputController = TextEditingController();
  final ScrollController scrollController = ScrollController();

  void sendMessage() {
    final String trimmed = inputController.text.trim();
    if (trimmed.isEmpty) return;

    final ChatMessage message = ChatMessage(
      sender: ChatSender.user,
      text: trimmed,
      time: _formatTime(TimeOfDay.now()),
    );

    messages.add(message);
    inputController.clear();
    _scrollToEnd();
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

