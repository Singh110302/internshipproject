import 'package:flutter/material.dart';

class ProfileFaqScreen extends StatelessWidget {
  const ProfileFaqScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // FAQ data examples; extend/correct as needed.
    final faqs = [
      {
        'question': 'How do I place an order?',
        'answer':
        'To place an order, browse the catalog, select the item, and proceed to checkout.',
      },
      {
        'question': 'What payment methods do you accept?',
        'answer':
        'We accept credit/debit cards, UPI, netbanking, and several wallets.',
      },
      {
        'question': 'Can I cancel or modify my order after placing it?',
        'answer':
        'You can cancel or modify your order before shipping is processed.',
      },
    ];

    // Repeat for demonstration (as in your screenshot):
    final repeatedFaqs = [
      faqs[0],
      faqs[1],
      faqs[2],
      faqs[1],
      faqs[2],
      faqs[1],
      faqs[2],
    ];

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: const Text(
          'FAQs',
          style: TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.w500,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
      ),
      body: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 58),
        itemCount: repeatedFaqs.length,
        separatorBuilder: (_, __) => const SizedBox(height: 14),
        itemBuilder: (context, index) {
          final faq = repeatedFaqs[index];
          return ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: Colors.grey.shade300,
                  width: 1.2,
                ),
              ),
              child: Theme(
                data: Theme.of(context).copyWith(
                  dividerColor: Colors.transparent,
                ),
                child: ExpansionTile(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                  collapsedShape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                  title: Text(
                    faq['question']!,
                    style: const TextStyle(
                      fontWeight: FontWeight.w500,
                      fontSize: 15,
                      color: Colors.black54,
                    ),
                  ),
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 9),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          faq['answer']!,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.black87,
                          ),
                        ),
                      ),
                    )
                  ],
                  trailing: const Icon(Icons.keyboard_arrow_down_rounded, size: 28),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
