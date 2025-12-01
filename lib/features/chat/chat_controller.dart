import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:health_coach/core/services/ai_service.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:health_coach/core/utils/constants.dart';

class ChatController extends GetxController {
  final String category;
  final messages = <Map<String, dynamic>>[].obs;
  final isLoading = false.obs;
  final messageController = TextEditingController();

  final _aiService = AIService();

  ChatController({required this.category});

  @override
  void onInit() {
    super.onInit();
    loadMessages();
  }

  @override
  void onClose() {
    messageController.dispose();
    super.onClose();
  }

  Future<void> loadMessages() async {
    try {
      final box = Hive.box(AppConstants.boxChatHistory);
      messages.value = box.values
          .map((e) => Map<String, dynamic>.from(e))
          .where((m) => m['category'] == category)
          .toList();
    } catch (e) {
      Get.snackbar('Error', 'Failed to load messages: $e');
    }
  }

  Future<void> sendMessage() async {
    final text = messageController.text.trim();
    if (text.isEmpty) return;

    try {
      messageController.clear();
      await _addMessage('user', text);
      await loadMessages();

      isLoading.value = true;
      final response = await _aiService.chat(text, category);
      await _addMessage('assistant', response);
      await loadMessages();
    } catch (e) {
      Get.snackbar('Error', 'Failed to send message: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _addMessage(String role, String content) async {
    final box = Hive.box(AppConstants.boxChatHistory);
    final id = DateTime.now().millisecondsSinceEpoch.toString();
    await box.put(id, {
      'id': id,
      'category': category,
      'role': role,
      'content': content,
      'timestamp': DateTime.now().toIso8601String(),
    });
  }
}
