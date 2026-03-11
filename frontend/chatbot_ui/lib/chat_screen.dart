import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

class ChatScreen extends StatefulWidget {
  final String token;

  const ChatScreen({super.key, required this.token});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> with TickerProviderStateMixin {
  final TextEditingController controller = TextEditingController();
  final ScrollController scrollController = ScrollController();
  final ImagePicker picker = ImagePicker();

  List<Map<String, dynamic>> messages = [];

  bool isTyping = false;
  File? selectedImage;
  String? conversationId;

  static const String baseUrl = "http://13.53.130.152:3000";

  /// THINKING TEXT
  List<String> thinkingTexts = [];
  int thinkingIndex = 0;
  Timer? thinkingTimer;

  /// GENERATE THINKING TEXT BASED ON USER MESSAGE
  List<String> generateThinkingSteps(String text, bool hasImage) {
    text = text.toLowerCase();

    if (hasImage) {
      return [
        "Scanning uploaded image...",
        "Detecting body posture...",
        "Analyzing joint alignment...",
        "Checking orthopedic indicators...",
      ];
    }

    if (text.contains("pain") || text.contains("hurt")) {
      return [
        "Understanding pain symptoms...",
        "Checking orthopedic causes...",
        "Analyzing joint stress...",
        "Preparing medical guidance...",
      ];
    }

    if (text.contains("exercise") || text.contains("stretch")) {
      return [
        "Identifying muscle groups...",
        "Checking safe movements...",
        "Generating exercise suggestions...",
      ];
    }

    return [
      "Understanding your concern...",
      "Analyzing orthopedic context...",
      "Preparing helpful response...",
    ];
  }

  void startThinkingAnimation() {
    thinkingTimer = Timer.periodic(const Duration(seconds: 2), (timer) {
      setState(() {
        thinkingIndex = (thinkingIndex + 1) % thinkingTexts.length;
      });
    });
  }

  void stopThinkingAnimation() {
    thinkingTimer?.cancel();
  }

  /// PICK IMAGE
  Future<void> pickImage(ImageSource source) async {
    final picked = await picker.pickImage(source: source);

    if (picked != null) {
      setState(() {
        selectedImage = File(picked.path);
      });
    }
  }

  /// SEND MESSAGE
  Future<void> sendMessage() async {
    final text = controller.text.trim();

    if (text.isEmpty && selectedImage == null) return;

    thinkingTexts = generateThinkingSteps(text, selectedImage != null);
    thinkingIndex = 0;
    startThinkingAnimation();

    setState(() {
      messages.add({'role': 'user', 'text': text, 'image': selectedImage});

      isTyping = true;
    });

    scrollToBottom();

    try {
      String? base64Image;

      if (selectedImage != null) {
        final bytes = await selectedImage!.readAsBytes();
        base64Image = "data:image/jpeg;base64,${base64Encode(bytes)}";
      }

      Map<String, dynamic> body = {"message": text, "image": base64Image};

      if (conversationId != null) {
        body["conversation_id"] = conversationId;
      }

      final response = await http.post(
        Uri.parse("$baseUrl/chat"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(body),
      );

      stopThinkingAnimation();

      if (response.statusCode == 200 || response.statusCode == 201) {
        controller.clear();

        setState(() {
          selectedImage = null;
        });

        final data = jsonDecode(response.body);

        conversationId = data["conversation_id"].toString();

        setState(() {
          messages.add({"role": "bot", "text": data["reply"]});

          isTyping = false;
        });
      } else {
        setState(() {
          messages.add({
            "role": "bot",
            "text": "Server error. Please try again.",
          });

          isTyping = false;
        });
      }
    } catch (e) {
      stopThinkingAnimation();

      setState(() {
        messages.add({
          "role": "bot",
          "text": "Connection issue. Check internet.",
        });

        isTyping = false;
      });
    }

    scrollToBottom();
  }

  /// AUTO SCROLL
  void scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 300), () {
      if (scrollController.hasClients) {
        scrollController.animateTo(
          scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeOut,
        );
      }
    });
  }

  /// CHAT MESSAGE
  Widget buildMessage(Map<String, dynamic> message) {
    final isUser = message["role"] == "user";

    return TweenAnimationBuilder(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 300),

      builder: (context, value, child) {
        return Transform.translate(
          offset: Offset(0, 20 * (1 - value)),
          child: Opacity(opacity: value, child: child),
        );
      },

      child: Row(
        mainAxisAlignment: isUser
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,

        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          if (!isUser)
            const Padding(
              padding: EdgeInsets.only(right: 8),
              child: CircleAvatar(
                backgroundColor: Color(0xFF1565C0),
                child: Icon(Icons.smart_toy, color: Colors.white),
              ),
            ),

          Flexible(
            child: Container(
              padding: const EdgeInsets.all(14),
              margin: const EdgeInsets.symmetric(vertical: 6),

              decoration: BoxDecoration(
                color: isUser ? const Color(0xFF1565C0) : Colors.grey.shade100,

                borderRadius: BorderRadius.circular(16),

                boxShadow: const [
                  BoxShadow(blurRadius: 6, color: Colors.black12),
                ],
              ),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (message["image"] != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.file(message["image"], height: 140),
                      ),
                    ),

                  Text(
                    message["text"],
                    style: TextStyle(
                      color: isUser ? Colors.white : Colors.black87,
                      fontSize: 15,
                    ),
                  ),
                ],
              ),
            ),
          ),

          if (isUser)
            const Padding(
              padding: EdgeInsets.only(left: 8),
              child: CircleAvatar(
                backgroundColor: Colors.black87,
                child: Icon(Icons.person, color: Colors.white),
              ),
            ),
        ],
      ),
    );
  }

  /// THINKING WIDGET
  Widget buildThinkingWidget() {
    return Row(
      children: [
        const CircleAvatar(
          backgroundColor: Color(0xFF1565C0),
          child: Icon(Icons.smart_toy, color: Colors.white),
        ),

        const SizedBox(width: 10),

        const SizedBox(
          width: 16,
          height: 16,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),

        const SizedBox(width: 10),

        AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),

          child: Text(
            thinkingTexts.isNotEmpty
                ? thinkingTexts[thinkingIndex]
                : "Thinking...",
            key: ValueKey(thinkingIndex),
            style: const TextStyle(color: Colors.black54),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,

        leading: const Icon(
          Icons.health_and_safety,
          color: Color.fromARGB(255, 0, 0, 0),
        ),

        centerTitle: true,

        title: const Text(
          "Vazhi AI",
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),

        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 12),
            child: Icon(Icons.psychology, color: Color.fromARGB(255, 0, 0, 0)),
          ),
        ],
      ),

      body: Stack(
        children: [
          /// WATERMARK LOGO CENTER
          Center(
            child: Opacity(
              opacity: 0.3,
              child: Image.asset("assets/logo.jpg", width: 320),
            ),
          ),

          /// CHAT CONTENT
          Column(
            children: [
              Expanded(
                child: ListView.builder(
                  controller: scrollController,
                  padding: const EdgeInsets.all(16),
                  itemCount: messages.length + (isTyping ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (index < messages.length) {
                      return buildMessage(messages[index]);
                    }

                    return buildThinkingWidget();
                  },
                ),
              ),

              /// IMAGE PREVIEW
              if (selectedImage != null)
                Padding(
                  padding: const EdgeInsets.all(8),
                  child: Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.file(selectedImage!, height: 90),
                      ),

                      Positioned(
                        right: 0,
                        child: IconButton(
                          icon: const Icon(Icons.close, color: Colors.red),
                          onPressed: () {
                            setState(() {
                              selectedImage = null;
                            });
                          },
                        ),
                      ),
                    ],
                  ),
                ),

              /// INPUT BAR
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),

                decoration: const BoxDecoration(
                  color: Colors.white,
                  boxShadow: [BoxShadow(blurRadius: 6, color: Colors.black12)],
                ),

                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.photo),
                      onPressed: () => pickImage(ImageSource.gallery),
                    ),

                    IconButton(
                      icon: const Icon(Icons.camera_alt),
                      onPressed: () => pickImage(ImageSource.camera),
                    ),

                    Expanded(
                      child: TextField(
                        controller: controller,
                        textInputAction: TextInputAction.send,
                        onSubmitted: (value) {
                          sendMessage();
                        },
                        decoration: const InputDecoration(
                          hintText: "Describe your orthopedic concern...",
                          border: InputBorder.none,
                        ),
                      ),
                    ),

                    IconButton(
                      icon: const Icon(Icons.send, color: Color(0xFF1565C0)),
                      onPressed: sendMessage,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
