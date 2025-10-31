import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class WithdrawalHistoryScreen extends StatelessWidget {
  const WithdrawalHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: Padding(
          padding: const EdgeInsets.only(left: 10.0),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 2,
                  offset: Offset(0,2),
                ),
              ],
            ),
            child: IconButton(
              icon: Icon(Icons.arrow_back_rounded, color: Colors.black),
              onPressed: () => Navigator.of(context).maybePop(),
              splashRadius: 12,
            ),
          ),
        ),
        title: const Text(
          'Withdrawal Dashboard',
          style: TextStyle(
              color: Color(0xFF22732D),
              fontWeight: FontWeight.w700,
              fontSize: 18),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              // Total Withdrawal Panel
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 20),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Color(0xFFE9FDE9),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Color(0xFF92DC92)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          "Total Withdrawal",
                          style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF22732D),
                              fontSize: 16),
                        ),
                        Spacer(),
                        Text(
                          '₹ 100100',
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w700,
                            fontSize: 18,
                            color: Color(0xFF22732D),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 4),
                    Text(
                      "Total Withdrawal Till Date For FY 2025–2026",
                      style: TextStyle(
                        color: Color(0xFF69CA6D),
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              // TDS Paid Panel
              Container(
                width: 390,
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Color(0xFFE8FFED),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Color(0xFF69CA6D)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("TDS Paid", style: TextStyle(
                        color: Color(0xFF22732D),
                        fontWeight: FontWeight.bold, fontSize: 15
                    )),
                    SizedBox(height: 2),
                    Text("0.00", style: TextStyle(
                        color: Color(0xFF42C968),
                        fontWeight: FontWeight.w700,
                        fontSize: 22
                    )),
                  ],
                ),
              ),
              // Form row (dummy fields and button)
              Container(
                height: 140,
                margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                decoration: BoxDecoration(
                  color: Color(0xFFEFFEED),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Color(0xFF69CA6D)),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            height: 48,
                            decoration: BoxDecoration(
                              color: Color(0xFFE9FDE9),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Color(0xFF69CA6D)),
                            ),
                          ),
                        ),
                        SizedBox(width: 10),
                        Expanded(
                          child: Container(
                            height: 48,
                            decoration: BoxDecoration(
                              color: Color(0xFFE9FDE9),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Color(0xFF69CA6D)),
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 15),
                    SizedBox(
                      width: 350,
                      height: 48,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Color(0xFF7DC87D),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          elevation: 3,
                        ),
                        onPressed: () {},
                        child: Text(
                          'GET DETAILS',
                          style: GoogleFonts.poppins(color: Colors.white,fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              // Withdrawal + TDS History header
              Padding(
                padding: EdgeInsets.fromLTRB(14,20,0,10),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    "Withdrawal And TDS History",
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                        color: Color(0xFF22732D)),
                  ),
                ),
              ),
              // History gradient background
              Container(
                margin: EdgeInsets.symmetric(horizontal: 0, vertical: 0),
                padding: EdgeInsets.only(top: 10, bottom: 18),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(0),
                  gradient: LinearGradient(
                    colors: [Color(0xFFAEEF9D), Color(0xFF54C649)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(left: 14,top: 8, bottom: 8),
                      child: Text(
                        "October 2025",
                        style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontWeight: FontWeight.w500,
                            fontSize: 16),
                      ),
                    ),
                    SizedBox(height: 8),
                    ...[
                      {"amount": 100},
                      {"amount": 10},
                      {"amount": 100},
                      {"amount": 10},
                      {"amount": 100},
                    ].map((item) {
                      // highlight every 3rd item
                      bool highlight = item["amount"] == 100;
                      return Container(
                        margin: EdgeInsets.symmetric(vertical: 0, horizontal: 0),
                        decoration: BoxDecoration(
                          gradient: highlight
                              ? LinearGradient(
                            colors: [Color(0xFF049C42),Color(0xFF85E279)],
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                          )
                              : LinearGradient(
                            colors: [Colors.transparent, Colors.transparent],
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                          ),
                          borderRadius: BorderRadius.circular(0),
                        ),
                        child: ListTile(
                          leading: Container(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              color: Color(0xFFE8FFED),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(Icons.schedule, color: Color(0xFF249047)),
                          ),
                          title: Text(
                            "Withdrawal In Process",
                            style: TextStyle(
                                color: Color(0xFF249047),
                                fontWeight: FontWeight.bold,
                                fontSize: 15),
                          ),
                          subtitle: Text("16 October 2025",
                              style: TextStyle(fontSize: 12, color: Colors.white)),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                "₹${item["amount"]}",
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                  fontSize: 17,
                                ),
                              ),
                              SizedBox(width: 5),
                              Icon(Icons.chevron_right_rounded, color: Color(0xFF049C42)),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ],
                ),
              ),

            ],
          ),
        ),
      ),
    );
  }
}
