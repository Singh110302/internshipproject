import 'package:flutter/material.dart';

class EventCompleteScreen extends StatelessWidget {
  const EventCompleteScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7FDF7),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 3,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: IconButton(
              icon: const Icon(Icons.arrow_back_rounded, color: Colors.black),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ),
        ),
        title: const Text('Events Details', style: TextStyle(
          color: Color(0xFF22732D),
          fontWeight: FontWeight.w600,
          fontSize: 19,
        )),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              // Event Summary Card
              Container(
                margin: const EdgeInsets.all(12),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFE3FFE3),
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 3,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text('AUS Vs IND', style: TextStyle(
                          color: Color(0xFF22732D),
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        )),
                        Spacer(),
                        Icon(Icons.trending_up, color: Color(0xFF42C968), size: 18), // Replace with your asset
                        Text('2102 Trades', style: TextStyle(
                          color: Color(0xFF42C968),
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        )),
                      ],
                    ),
                    SizedBox(height: 7),
                    Text(
                      'AUS To Score 200 Or More Runs At The End Of 50 Overs Vs IND? (Test- 01-2nd Inng)',
                      style: TextStyle(
                        color: Colors.black87,
                        fontWeight: FontWeight.w500,
                        fontSize: 14,
                      ),
                    ),
                    SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                                backgroundColor: Color(0xFF42C968),
                                padding: EdgeInsets.symmetric(vertical: 12),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                )),
                            icon: Image.asset('assets/game/g_logo_new.png', height: 20),
                            label: Text('Yes 0.5', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                            onPressed: () {},
                          ),
                        ),
                        SizedBox(width: 10),
                        Expanded(
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                                backgroundColor: Color(0xFFE05263),
                                padding: EdgeInsets.symmetric(vertical: 12),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                )),
                            icon: Image.asset('assets/game/g_logo_new.png', height: 20),
                            label: Text('No 0.5', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                            onPressed: () {},
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              // Active Investment Panel
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Color(0xFFF3FBFF),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text('Active Investment', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
                        Spacer(),
                        Icon(Icons.monetization_on, color: Color(0xFF1AA7EC), size: 20), // Asset: logo
                        Text('665.5', style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF2178D0),
                          fontSize: 15,
                        )),
                      ],
                    ),
                    SizedBox(height: 10),
                    Row(
                      children: [
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 13, vertical: 8),
                          decoration: BoxDecoration(
                            color: Color(0xFFD0F9DE),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Column(
                            children: [
                              Text('YES', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF089904))),
                              SizedBox(height: 2),
                              Row(
                                children: [
                                  Image.asset('assets/game/g_logo_new.png', height: 16),
                                  SizedBox(width: 2),
                                  Text('3.82', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF089904))),
                                ],
                              ),
                              Text('*YES* Returns', style: TextStyle(fontSize: 10, color: Color(0xFF089904))),
                            ],
                          ),
                        ),
                        Spacer(),
                        Column(
                          children: [
                            Text('-5.5', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFE05263))),
                            Text('*NO* Returns', style: TextStyle(fontSize: 10, color: Color(0xFFE05263))),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              // Tabs & Filter Row
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                child: Row(
                  children: [
                    tabItem("YES", 1, selected: true),
                    tabItem("NO", 0),
                  ],
                ),
              ),
              // Matched/Unmatched/Sold Tabs
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 1.0, vertical: 2),
                child: Row(
                  children: [
                    tabButton("Matched", true),
                    tabButton("Unmatched", false),
                    tabButton("Sold", false),
                  ],
                ),
              ),
              // Sell All Orders & See All
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: Row(
                  children: [
                    Text('Sell All Orders', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                    Spacer(),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                          backgroundColor: Color(0xFFE8F9F2),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(7),
                          )),
                      onPressed: () {},
                      child: Text('See All', style: TextStyle(color: Color(0xFF16762E), fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ),
              // Slots list
              ...List.generate(3, (i) => slotCard(i)),
            ],
          ),
        ),
      ),
    );
  }

  Widget tabItem(String label, int badge, {bool selected = false}) => Expanded(
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(label, style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16, color: selected ? Color(0xFF21732A) : Colors.grey)),
        SizedBox(width: 6),
        Container(
          padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
            color: selected ? Color(0xFF42C968) : Colors.black12,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(badge.toString(), style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
        )
      ],
    ),
  );

  Widget tabButton(String label, bool selected) => Expanded(
    child: Container(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: selected ? Colors.blue : Colors.transparent,
            width: 2,
          ),
        ),
      ),
      child: TextButton(
        onPressed: () {},
        child: Text(label,
          style: TextStyle(
            color: selected ? Colors.blue : Colors.black54,
            fontWeight: selected ? FontWeight.bold : FontWeight.w500,
            fontSize: 15,
          ),
        ),
      ),
    ),
  );

  Widget slotCard(int idx) => Container(
    margin: EdgeInsets.symmetric(horizontal: 14, vertical: 8),
    padding: EdgeInsets.symmetric(horizontal: 14, vertical: 8),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(13),
      boxShadow: [
        BoxShadow(
          color: Colors.black12,
          blurRadius: 2,
          offset: Offset(0, 2),
        ),
      ],
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('1 Slots Matched', style: TextStyle(color: Color(0xFF249047), fontWeight: FontWeight.w700, fontSize: 14)),
            SizedBox(height: 7),
            Row(
              children: [
                Image.asset('assets/game/g_logo_new.png', height: 20),
                SizedBox(width: 4),
                Text('5.5', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black54)),
              ],
            ),
            SizedBox(height: 3),
            Text('Current Returns', style: TextStyle(fontSize: 11, color: Colors.black45)),
          ],
        ),
        Spacer(),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Row(
              children: [
                Image.asset('assets/game/g_logo_new.png', height: 20),
                SizedBox(width: 4),
                Text(idx == 0 ? '5.5' : '110', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black54)),
              ],
            ),
            SizedBox(height: 3),
            Text('Investment', style: TextStyle(fontSize: 11, color: Colors.black45)),
          ],
        ),
        SizedBox(width: 20),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text('0.0', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black54)),
            SizedBox(height: 3),
            Text('Gains', style: TextStyle(fontSize: 11, color: Colors.black45)),
            SizedBox(height: 6),
            SizedBox(
              height: 35,
              width: 59,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  elevation: 1,
                  side: BorderSide(color: Color(0xFF42C968), width: 1.5),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(11),
                  ),
                ),
                onPressed: () {},
                child: Text('Sell', style: TextStyle(color: Color(0xFF42C968), fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ],
    ),
  );
}
