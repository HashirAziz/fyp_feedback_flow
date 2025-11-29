import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../theme/colors.dart';

class ChatInput extends StatefulWidget {
  final Function(String) onSendMessage;
  final bool isLoading;

  const ChatInput({
    super.key,
    required this.onSendMessage,
    required this.isLoading,
  });

  @override
  State<ChatInput> createState() => _ChatInputState();
}

class _ChatInputState extends State<ChatInput> {
  final TextEditingController _textController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  final ValueNotifier<bool> _hasText = ValueNotifier<bool>(false);

  @override
  void initState() {
    super.initState();
    _textController.addListener(() {
      _hasText.value = _textController.text.trim().isNotEmpty;
    });
  }

  void _sendMessage() {
    final text = _textController.text.trim();
    if (text.isNotEmpty && !widget.isLoading) {
      widget.onSendMessage(text);
      _textController.clear();
      _hasText.value = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(
            color: AppColors.greyColor.withValues(alpha: 0.08),
            width: 1,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // Text Field
          Expanded(
            child: Container(
              constraints: const BoxConstraints(minHeight: 48, maxHeight: 120),
              decoration: BoxDecoration(
                color: AppColors.backgroundColor,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppColors.secondaryColor, width: 1.5),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: TextField(
                      controller: _textController,
                      focusNode: _focusNode,
                      maxLines: null,
                      textInputAction: TextInputAction.send,

                      decoration: InputDecoration(
                        fillColor: AppColors.backgroundColor,
                        hintText: "Type a message...",
                        hintStyle: TextStyle(
                          color: AppColors.greyColor.withValues(alpha: 0.6),
                          fontSize: 16,
                          fontWeight: FontWeight.w400,
                        ),
                        border: OutlineInputBorder(
                          borderSide: BorderSide(
                            color: AppColors.primaryColor.withValues(
                              alpha: 0.5,
                            ),
                            width: 1.5,
                          ),
                          borderRadius: BorderRadius.circular(24),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderSide: BorderSide(
                            color: AppColors.primaryColor,
                            width: 1.5,
                          ),
                          borderRadius: BorderRadius.circular(24),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderSide: BorderSide(
                            color: AppColors.primaryColor.withValues(
                              alpha: 0.5,
                            ),
                            width: 1.5,
                          ),
                          borderRadius: BorderRadius.circular(24),
                        ),

                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 14,
                        ),
                      ),
                      onSubmitted: (_) => _sendMessage(),
                      enabled: !widget.isLoading,
                      style: TextStyle(
                        fontSize: 16,
                        color: AppColors.textColor,
                        fontWeight: FontWeight.w400,
                      ),
                      cursorColor: AppColors.primaryColor,
                    ),
                  ),
                  SizedBox(width: 8),
                  // Send Button
                  Padding(
                    padding: const EdgeInsets.only(right: 8, bottom: 6),
                    child: ValueListenableBuilder<bool>(
                      valueListenable: _hasText,
                      builder: (context, hasText, child) {
                        return InkWell(
                          onTap: () {
                            hasText
                                ? _sendMessage()
                                : Get.snackbar(
                                  'Empty Message',
                                  'Please type a message before sending.',
                                  snackPosition: SnackPosition.BOTTOM,
                                  backgroundColor: AppColors.greyColor
                                      .withValues(alpha: 0.1),
                                  colorText: AppColors.textColor,
                                );
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeInOut,
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  AppColors.primaryColor,
                                  AppColors.accentColor,
                                ],
                              ),
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.05),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child:
                                widget.isLoading
                                    ? SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        valueColor:
                                            AlwaysStoppedAnimation<Color>(
                                              AppColors.primaryColor.withValues(
                                                alpha: 0.8,
                                              ),
                                            ),
                                      ),
                                    )
                                    : Icon(
                                      Icons.send_rounded,
                                      size: 18,
                                      color: AppColors.secondaryColor
                                          .withValues(alpha: hasText ? 1 : 0.8),
                                    ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _textController.dispose();
    _focusNode.dispose();
    _hasText.dispose();
    super.dispose();
  }
}
