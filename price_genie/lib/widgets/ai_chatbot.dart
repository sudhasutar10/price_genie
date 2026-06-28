import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class AIChatBot extends StatefulWidget {
  const AIChatBot({super.key});

  @override
  State<AIChatBot> createState() => _AIChatBotState();
}

class _AIChatBotState extends State<AIChatBot> {

  final TextEditingController controller =
  TextEditingController();

  List<Map<String, String>> messages = [

    {
      "role": "bot",
      "message":
      "Hi 👋 I am Price Genie AI.\nHow can I help you today?"
    }
  ];

  bool isLoading = false;

  // ================= SEND MESSAGE =================

  Future<void> sendMessage() async {

    String text = controller.text.trim();

    if (text.isEmpty) return;

    setState(() {

      messages.add({
        "role": "user",
        "message": text,
      });

      isLoading = true;
    });

    controller.clear();

    try {

      // 🔥 SIMPLE AI RESPONSE

      String botReply = getAIReply(text);

      await Future.delayed(
        const Duration(milliseconds: 600),
      );

      setState(() {

        messages.add({
          "role": "bot",
          "message": botReply,
        });

        isLoading = false;
      });

    } catch (e) {

      setState(() {

        messages.add({
          "role": "bot",
          "message":
          "Something went wrong.",
        });

        isLoading = false;
      });
    }
  }

  // ================= AI RESPONSES =================

  String getAIReply(String query) {

    query = query.toLowerCase();

    if (query.contains("cheap")) {
      return "You can compare prices in the Online section to find the cheapest products.";
    }

    if (query.contains("electronics")) {
      return "Electronics section contains mobiles, laptops, headphones and more.";
    }

    if (query.contains("fashion")) {
      return "Fashion category has trending clothes and accessories.";
    }

    if (query.contains("hello") ||
        query.contains("hi")) {
      return "Hello 👋 How may I assist you?";
    }

    if (query.contains("best")) {
      return "I recommend comparing ratings and prices before purchasing.";
    }

    if (query.contains("amazon")) {
      return "Amazon often provides fast delivery and good discounts.";
    }

    if (query.contains("flipkart")) {
      return "Flipkart has great offers during sales.";
    }

    return "I am still learning 🤖. Please try another query.";
  }

  @override
  Widget build(BuildContext context) {

    return Container(

      width: 380,
      height: 550,

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
      ),

      child: Column(

        children: [

          // ================= HEADER =================

          Container(

            padding: const EdgeInsets.all(18),

            decoration: const BoxDecoration(
              color: Color(0xFF6C63FF),

              borderRadius: BorderRadius.vertical(
                top: Radius.circular(22),
              ),
            ),

            child: const Row(

              children: [

                CircleAvatar(
                  backgroundColor: Colors.white,
                  child: Icon(
                    Icons.smart_toy,
                    color: Color(0xFF6C63FF),
                  ),
                ),

                SizedBox(width: 12),

                Text(
                  "Price Genie AI",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          // ================= CHAT =================

          Expanded(

            child: ListView.builder(

              padding: const EdgeInsets.all(15),

              itemCount: messages.length,

              itemBuilder: (context, index) {

                final msg = messages[index];

                bool isUser =
                    msg["role"] == "user";

                return Align(

                  alignment: isUser
                      ? Alignment.centerRight
                      : Alignment.centerLeft,

                  child: Container(

                    margin: const EdgeInsets.only(
                      bottom: 12,
                    ),

                    padding: const EdgeInsets.all(14),

                    constraints:
                    const BoxConstraints(
                      maxWidth: 260,
                    ),

                    decoration: BoxDecoration(

                      color: isUser
                          ? const Color(0xFF6C63FF)
                          : Colors.grey.shade200,

                      borderRadius:
                      BorderRadius.circular(16),
                    ),

                    child: Text(

                      msg["message"]!,

                      style: TextStyle(
                        color: isUser
                            ? Colors.white
                            : Colors.black87,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          if (isLoading)
            const Padding(
              padding: EdgeInsets.all(10),
              child: CircularProgressIndicator(),
            ),

          // ================= INPUT =================

          Padding(

            padding: const EdgeInsets.all(12),

            child: Row(

              children: [

                Expanded(

                  child: TextField(

                    controller: controller,

                    decoration: InputDecoration(

                      hintText:
                      "Ask something...",

                      border: OutlineInputBorder(
                        borderRadius:
                        BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),

                const SizedBox(width: 10),

                CircleAvatar(

                  radius: 26,

                  backgroundColor:
                  const Color(0xFF6C63FF),

                  child: IconButton(

                    onPressed: sendMessage,

                    icon: const Icon(
                      Icons.send,
                      color: Colors.white,
                    ),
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