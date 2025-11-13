import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:prontow_flutter_app/features/profile/presentation/KYC/kyc_details.dart';

class KycStepperScreen extends StatelessWidget {
  final Function(String) onStepContinue;

  const KycStepperScreen({super.key, required this.onStepContinue});

  @override
  Widget build(BuildContext context) {
    // You can adjust the selectedIndex based on progress
    int selectedIndex = 0; // 0 = MOBILE, 1 = EMAIL, ...

    List<Map<String, dynamic>> steps = [
      {'label': 'MOBILE', 'iconAsset': 'assets/profile/mobile.png'},
      {'label': 'EMAIL','iconAsset': 'assets/profile/email.png'},
      {'label': 'PAN', 'iconAsset': 'assets/profile/pan.png'},
      {'label': 'BANK', 'iconAsset': 'assets/profile/bankl.png'},
    ];

    return Scaffold(
      appBar: AppBar(
        title: Center(child: Text('KYC')),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.only(top: 10.0),
        child: Column(
          children: [
            Center(
              child: Text(
                '*Complete KYC to withdraw your winnings.',
                style: GoogleFonts.poppins(fontWeight: FontWeight.w500, fontSize: 20),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 28),
            Card(
              elevation: 4,
              margin: const EdgeInsets.symmetric(horizontal: 20),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 0),
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(14.0,0,14,0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: List.generate(steps.length, (index) {
                          final step = steps[index];
                          bool isDone = index < selectedIndex;
                          bool isCurrent = index == selectedIndex;
                          return Column(
                            children: [
                              CircleAvatar(
                                radius: 28,
                                backgroundColor: isDone || isCurrent
                                    ? Colors.green
                                    : Colors.grey[300],
                                child: Image.asset(
                                  step['iconAsset'],
                                  width: 26,
                                  height: 26,
                                  color: Colors.black, // If you want to tint the icon
                                ),
                              ),
                              Text(step['label'],
                                style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                    color: isCurrent
                                        ? Colors.black
                                        : Colors.grey),
                              ),
                            ],
                          );
                        }),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Divider(height: 2,color: Colors.black),
                    const SizedBox(height: 4),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(14,0,14,0),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                             "Verify your account",
                              style: GoogleFonts.poppins(fontSize: 16,fontWeight: FontWeight.w400),
                            ),
                          ),
                          const SizedBox(width: 12),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Color(0xFF09580C),
                            ),
                            onPressed: () {
                              print("KYC Clicked");
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => KycGeneralDetailsScreen(
                                    onSubmit: (map) {
                                    print(map);
                                  },),
                                ),
                              );
                            },
                            child:  Text('VERIFY',style: TextStyle(color: Colors.white),),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
