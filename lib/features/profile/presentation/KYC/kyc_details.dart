import 'package:flutter/material.dart';
import '../../../../core/widgets/profile_picture_widget.dart';

class KycGeneralDetailsScreen extends StatefulWidget {
  final Function(Map<String, String>) onSubmit;

  const KycGeneralDetailsScreen({super.key, required this.onSubmit});

  @override
  State<KycGeneralDetailsScreen> createState() => _KycGeneralDetailsScreenState();
}

class _KycGeneralDetailsScreenState extends State<KycGeneralDetailsScreen> {
  final _formKey = GlobalKey<FormState>();
  String? name, email, phone, gender;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(leading: IconButton(
        icon: const Icon(Icons.arrow_back),
        onPressed: () => Navigator.of(context).maybePop(),
      )),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const SizedBox(height: 24),
            AutoRefreshProfilePicture(
              width: 90,
              height: 90,
            ),
            const SizedBox(height: 24),
            Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(
                    decoration: const InputDecoration(labelText: "Full name"),
                    onChanged: (v) => name = v,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    decoration: const InputDecoration(
                      labelText: "Email",
                      suffixIcon: Icon(Icons.email),
                    ),
                    onChanged: (v) => email = v,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    decoration: const InputDecoration(labelText: "Phone Number"),
                    onChanged: (v) => phone = v,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    decoration: const InputDecoration(labelText: "Gender"),
                    onChanged: (v) => gender = v,
                  ),
                  const SizedBox(height: 36),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        // Validate and submit:
                        if (_formKey.currentState!.validate()) {
                          widget.onSubmit({
                            'name': name ?? '',
                            'email': email ?? '',
                            'phone': phone ?? '',
                            'gender': gender ?? '',
                          });
                        }
                      },
                      child: const Text("Continue"),
                    ),
                  ),
                  const SizedBox(height: 24), // Extra bottom padding for better UX
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
