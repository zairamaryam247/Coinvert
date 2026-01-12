import 'package:flutter/material.dart';

class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Help & Support'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'FAQ'),
              Tab(text: 'Contact & Feedback'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            _FAQTab(),
            _ContactTab(),
          ],
        ),
      ),
    );
  }
}

class _FAQTab extends StatelessWidget {
  const _FAQTab();

  final List<Map<String, String>> faqs = const [
    {
      'question': 'How often are rates updated?',
      'answer': 'Exchange rates are updated in real-time every time you open the app or change currencies, provided you have an internet connection.'
    },
    {
      'question': 'Can I use the app offline?',
      'answer': 'You can view the last fetched rates and your transaction history offline, but you need an internet connection to get the latest market rates.'
    },
    {
      'question': 'How do I set a rate alert?',
      'answer': 'Tap the bell icon in the top right corner, then tap the "+" button. Select your currency pair and target rate to get notified.'
    },
    {
      'question': 'Where does the data come from?',
      'answer': 'We use reliable financial data providers to ensure you get accurate and up-to-date exchange rates.'
    },
    {
      'question': 'Is my data secure?',
      'answer': 'Yes, your transaction history and preferences are stored locally on your device. We do not collect personal data.'
    },
  ];

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: faqs.length,
      itemBuilder: (context, index) {
        return Card(
          margin: const EdgeInsets.only(bottom: 10),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          child: ExpansionTile(
            title: Text(
              faqs[index]['question']!,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  faqs[index]['answer']!,
                  style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.8)),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ContactTab extends StatefulWidget {
  const _ContactTab();

  @override
  State<_ContactTab> createState() => _ContactTabState();
}

class _ContactTabState extends State<_ContactTab> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _messageController = TextEditingController();
  String _feedbackType = 'General Inquiry';
  bool _isSubmitting = false;

  final List<String> _feedbackTypes = [
    'General Inquiry',
    'Report a Bug',
    'Feature Request',
    'Other',
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _submitForm() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isSubmitting = true;
      });

      // Simulate network request
      await Future.delayed(const Duration(seconds: 2));

      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
        
        String message = 'Message sent successfully!';
        if (_feedbackType == 'Report a Bug') {
          message = 'Bug report submitted! Thank you for helping us improve.';
        } else if (_feedbackType == 'Feature Request') {
          message = 'Feature request sent! We appreciate your ideas.';
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(message),
            backgroundColor: Theme.of(context).primaryColor,
          ),
        );
        _nameController.clear();
        _emailController.clear();
        _messageController.clear();
        setState(() {
          _feedbackType = 'General Inquiry';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'We are here to help!',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            DropdownButtonFormField<String>(
              value: _feedbackType,
              decoration: const InputDecoration(
                labelText: 'Feedback Type',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.category),
              ),
              items: _feedbackTypes.map((type) {
                return DropdownMenuItem(
                  value: type,
                  child: Text(type),
                );
              }).toList(),
              onChanged: (val) {
                if (val != null) {
                  setState(() {
                    _feedbackType = val;
                  });
                }
              },
            ),
            const SizedBox(height: 15),
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Name',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.person),
              ),
              validator: (value) => value == null || value.isEmpty ? 'Please enter your name' : null,
            ),
            const SizedBox(height: 15),
            TextFormField(
              controller: _emailController,
              decoration: const InputDecoration(
                labelText: 'Email',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.email),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) return 'Please enter your email';
                if (!value.contains('@')) return 'Please enter a valid email';
                return null;
              },
            ),
            const SizedBox(height: 15),
            TextFormField(
              controller: _messageController,
              decoration: const InputDecoration(
                labelText: 'Message',
                border: OutlineInputBorder(),
                hintText: 'Enter your message here',
                prefixIcon: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Padding(
                      padding: EdgeInsets.only(top: 12.0, left: 12.0, right: 12.0),
                      child: Icon(Icons.message),
                    ),
                  ],
                ),
                alignLabelWithHint: true,
              ),
              maxLines: 5,
              validator: (value) => value == null || value.isEmpty ? 'Please enter your message' : null,
            ),
            const SizedBox(height: 25),
            ElevatedButton(
              onPressed: _isSubmitting ? null : _submitForm,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: _isSubmitting
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Submit', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }
}
