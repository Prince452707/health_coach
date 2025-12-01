import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:health_coach/features/chat/chat_controller.dart';

class AIChatScreen extends StatelessWidget {
  final String category;

  const AIChatScreen({required this.category, Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(
      ChatController(category: category),
      tag: category,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text('${category.toUpperCase()} Coach'),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(20.0),
          child: Text(
            'AI has full access to your data',
            style: TextStyle(fontSize: 12.0, color: Colors.white70),
          ),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: Obx(
              () => ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: controller.messages.length,
                itemBuilder: (_, i) {
                  final m = controller.messages[i];
                  final isUser = m['role'] == 'user';
                  return Align(
                    alignment: isUser
                        ? Alignment.centerRight
                        : Alignment.centerLeft,
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(12),
                      constraints: BoxConstraints(
                        maxWidth: MediaQuery.of(context).size.width * 0.7,
                      ),
                      decoration: BoxDecoration(
                        color: isUser
                            ? Colors.orange.shade100
                            : Colors.grey.shade200,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(m['content'] ?? ''),
                    ),
                  );
                },
              ),
            ),
          ),
          Obx(
            () => controller.isLoading.value
                ? const LinearProgressIndicator()
                : const SizedBox(),
          ),
          Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: controller.messageController,
                    decoration: const InputDecoration(
                      hintText: 'Ask your coach...',
                    ),
                    onSubmitted: (_) => controller.sendMessage(),
                  ),
                ),
                Obx(
                  () => IconButton(
                    onPressed: controller.isLoading.value
                        ? null
                        : controller.sendMessage,
                    icon: const Icon(Icons.send),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
