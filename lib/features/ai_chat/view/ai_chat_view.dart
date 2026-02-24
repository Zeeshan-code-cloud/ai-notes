import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../utils/export.dart';
import '../../../widgets/export.dart';
import '../controller/ai_chat_controller.dart';

class AiChatView extends GetView<AiChatController> {
  const AiChatView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[Color(0xFFE6DFFF), Color(0xFFF7D9F5)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: AppUtils.screenPadding(context).copyWith(top: 24),
                child: const Align(
                  alignment: Alignment.centerLeft,
                  child: CustomText(
                    'AI Chat Assistance',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: Colors.black,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: Padding(
                  padding: AppUtils.screenPadding(context)
                      .copyWith(top: 0, bottom: 16),
                  child: Obx(
                    () => Stack(
                      children: [
                        ListView.builder(
                          controller: controller.scrollController,
                          itemCount: controller.messages.length,
                          padding: const EdgeInsets.only(top: 8, bottom: 8),
                          itemBuilder: (BuildContext context, int index) {
                            final ChatMessage message =
                                controller.messages[index];
                            final bool isAssistant =
                                message.sender == ChatSender.assistant;
                            final bool showHeader = isAssistant &&
                                (index == 0 ||
                                    controller.messages[index - 1].sender !=
                                        ChatSender.assistant);

                            return _ChatBubble(
                              message: message,
                              isAssistant: isAssistant,
                              showHeader: showHeader,
                            );
                          },
                        ),
                        if (controller.isLoading.value)
                          Positioned(
                            bottom: 10,
                            left: 0,
                            right: 0,
                            child: Center(
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 8),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.9),
                                  borderRadius: BorderRadius.circular(20),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.05),
                                      blurRadius: 10,
                                    )
                                  ],
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const SizedBox(
                                      width: 12,
                                      height: 12,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        valueColor: AlwaysStoppedAnimation<Color>(
                                            Color(0xFF7B61FF)),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    const CustomText(
                                      'AI is typing...',
                                      style: TextStyle(
                                          fontSize: 12, color: Color(0xFF7B61FF)),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              _ChatInput(controller: controller),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChatBubble extends StatelessWidget {
  final ChatMessage message;
  final bool isAssistant;
  final bool showHeader;

  const _ChatBubble({
    required this.message,
    required this.isAssistant,
    required this.showHeader,
  });

  @override
  Widget build(BuildContext context) {
    final Widget bubble = Container(
      constraints: BoxConstraints(
        maxWidth: MediaQuery.of(context).size.width * 0.72,
      ),
      decoration: BoxDecoration(
        color: isAssistant ? Colors.white : const Color(0xFF7B61FF),
        borderRadius: BorderRadius.only(
          topLeft: const Radius.circular(20),
          topRight: const Radius.circular(20),
          bottomLeft:
              isAssistant ? const Radius.circular(0) : const Radius.circular(20),
          bottomRight:
              isAssistant ? const Radius.circular(20) : const Radius.circular(0),
        ),
        boxShadow: isAssistant
            ? [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ]
            : null,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        crossAxisAlignment:
            isAssistant ? CrossAxisAlignment.start : CrossAxisAlignment.end,
        mainAxisSize: MainAxisSize.min,
        children: [
          CustomText(
            message.text,
            textAlign: TextAlign.left,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w400,
              color: isAssistant ? Colors.black : Colors.white,
            ),
          ),
          const SizedBox(height: 6),
          CustomText(
            message.time,
            textAlign: TextAlign.right,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w400,
              color: isAssistant
                  ? const Color(0xFF9CA3AF)
                  : Colors.white.withValues(alpha: 0.8),
            ),
          ),
        ],
      ),
    );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment:
            isAssistant ? CrossAxisAlignment.start : CrossAxisAlignment.end,
        children: [
          if (showHeader)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  _Avatar(),
                  const SizedBox(width: 8),
                  const CustomText(
                    'Assistant',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                    ),
                  ),
                ],
              ),
            ),
          Row(
            mainAxisAlignment:
                isAssistant ? MainAxisAlignment.start : MainAxisAlignment.end,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              if (isAssistant) const SizedBox(width: 40),
              bubble,
              if (!isAssistant) const SizedBox(width: 40),
            ],
          ),
        ],
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 32,
      height: 32,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[Color(0xFF7B61FF), Color(0xFFF973D1)],
        ),
      ),
    );
  }
}

class _ChatInput extends StatelessWidget {
  final AiChatController controller;

  const _ChatInput({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.transparent,
      padding: AppUtils.screenPadding(context).copyWith(bottom: 16, top: 0),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(32),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: controller.inputController,
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  hintText: 'Ask Anything about the meeting',
                ),
                style: const TextStyle(
                  fontFamily: 'Lufga',
                  fontSize: 14,
                ),
                minLines: 1,
                maxLines: 4,
              ),
            ),
            const SizedBox(width: 12),
            GestureDetector(
              onTap: controller.sendMessage,
              child: Container(
                width: 40,
                height: 40,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: <Color>[Color(0xFF7B61FF), Color(0xFFF973D1)],
                  ),
                ),
                child: const Icon(
                  Icons.send,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

