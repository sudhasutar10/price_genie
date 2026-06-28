import 'package:flutter/material.dart';

class HelpPage extends StatelessWidget {
  const HelpPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),

      appBar: AppBar(
        backgroundColor: const Color(0xFF6C63FF),
        title: const Text("Help Center"),
      ),

      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [

          /// HEADER
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFF6C63FF),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Column(
              children: [
                Icon(
                  Icons.support_agent,
                  color: Colors.white,
                  size: 60,
                ),

                SizedBox(height: 10),

                Text(
                  "How can we help you?",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                SizedBox(height: 5),

                Text(
                  "Get support, report issues and learn more about Price Genie.",
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),

          const SizedBox(height: 25),

          _helpTile(
            icon: Icons.question_answer,
            title: "FAQs",
            subtitle: "Frequently asked questions",
          ),

          _helpTile(
            icon: Icons.report_problem,
            title: "Report an Issue",
            subtitle: "Tell us about bugs or problems",
          ),

          _helpTile(
            icon: Icons.contact_support,
            title: "Contact Support",
            subtitle: "Email or chat with support",
          ),

          _helpTile(
            icon: Icons.privacy_tip,
            title: "Privacy Policy",
            subtitle: "Read our privacy terms",
          ),

          _helpTile(
            icon: Icons.description,
            title: "Terms & Conditions",
            subtitle: "View terms and conditions",
          ),

          _helpTile(
            icon: Icons.info,
            title: "About Price Genie",
            subtitle: "Version 1.0.0",
          ),
        ],
      ),
    );
  }

  Widget _helpTile({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 5,
          ),
        ],
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: const Color(0xFF6C63FF).withOpacity(0.1),
          child: Icon(
            icon,
            color: const Color(0xFF6C63FF),
          ),
        ),

        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),

        subtitle: Text(subtitle),

        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      ),
    );
  }
}