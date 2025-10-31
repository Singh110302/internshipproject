import 'package:flutter/material.dart';

class OpinioRulesScreen extends StatelessWidget {
  const OpinioRulesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: Column(
          children: const [
            Text(
              'Opinio Rules',
              style: TextStyle(
                color: Color(0xFF217216),
                fontWeight: FontWeight.bold,
                fontSize: 21,
              ),
            ),
            Text(
              'Terms & Conditions',
              style: TextStyle(
                color: Color(0xFF217216),
                fontWeight: FontWeight.w400,
                fontSize: 14,
              ),
            ),
          ],
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: Column(
            children: [
              const SizedBox(height: 7),
              Text(
                // Paste in the full text for "Opinio Rules" here!
                '''
Settlement Rules For Opinion Trading
1. The Team Mentioned In The Question (E.g., Team A to Win Vs Team B) Must Win The Match For The Outcome. Wins Via Super Over, VJD, Or DLS Methods Are Also Considered Valid.
Simple Explanation:
For Your Yes/No Opinion To Be Correct, The Chosen Team Must Definitively Win The Match. It Doesn’t Matter How They Win—Whether It’s A Normal Victory, A Tie-Breaker Like A Super Over, Or A Shortened Match Decided By Mathematical Formulas Like DLS Or VJD. A Win Is A Win.
2. If The Match Is Washed Out, Cancelled, Or Abandoned Due To Rain Or Any Other Reason, The Event Will Be Cancelled And Your Invested Game Token Value Will Be Refunded Back.
3. In Case Of A Tie, With No Result, The Question Will Be Settled As "No."
Simple Explanation:
If The Match Ends With Scores Are Level) Or A Draw (Mostly In Test Cricket), The Result Will Be Settled As "No."
4. If Any Player Is Absent Hurt Or Retired Hurt, It Will Be Considered As A Wicket For The Bowling Team. Final Settlement Will Be Based On The Official Scorecard.
5. All Results Will Be Based On The Official Match Summary Provided By Recognized Sources (E.g., ESPN Cricinfo, ICC, Or Respective League Regulators).
Simple Explanation:
The Trading Platform Won’t Decide The Result Itself. It Will Wait For Official Summary From Trusted Sports Organizations (Like ESPN Cricinfo Or The ICC). Whatever Those Official Sources Declare And Final Score Official Outcome Is What The Platform Will Use To Settle The Trade.
Here Is A Breakdown Of The Typical Settlement Rules And Processes:
Opinion Trading Uses A Binary (Yes/No) Outcome With A Fixed Payout Value For Each Outcome.
Probability:
The Price Of A Contract Reflects The Market’s Current Probability Of The Event Occurring.
Contracts/Quantity:
These Represent A Specific "Yes" Or "No" Outcome For An Event, Similar To A Probability.
The Outcome Is The Trigger; Settlement Occurs Immediately After A Clear, Verifiable, And Pre-Defined "Source Of Truth" Confirms The Final Outcome Of The Event.
2. Payout Calculation (Profit/Loss)
(+15% Commission Will Be Applied On Net Winnings.)
Net Winnings Are Calculated Based On The Difference Between The Settlement Value And The Price At Which You Bought the Contract.
Profit/Loss = (Settlement Value – Buy Price)*Quantity Purchased – Commission
Example:
Question: Will Team A Win The Match?
Action: You Buy 100 "Yes" Contracts At A Price Of 6
Total Investment: 100 *6 = 600
Scenario 1: Team A Wins (Outcome Is YES)
Settlement Value: 10
Total Payout (Pre-commission): 100 *10 =1000
Gross Profit:1000 – 600 = 400
Net Winnings After 15%Commission = 400 – 60 = 320
Scenario 2: Team A Loses (Outcome Is NO)
Settlement Value: 0
Total Payout = 100 * 0 = 0
600 (Your Contract Investment Is Lost)
Real-Time Trading & Exit Rules
Users Are Generally Allowed To Exit At Any Point Before The Final Event Settlement. If You Bought A Contract At 6 And The Market Price Moves Higher To 7, You Can Sell Your Shares At 7, Immediately Booking A Profit Without Waiting For Settlement.
Commission Policy:
Commission Only On Net Winnings Of The Settlement Value (Profit).
Source Of Truth:
A Verifiable, External Source (E.g., Official Sports Website, Recognized League, Or ESPN Cricinfo) Is Used To Verify The Final Outcome, Which Forms The "Source Of Truth."
Trade Cancellations/Refunds:
If The Source Of Truth Is Inconclusive, The Trades Are Usually Voided, And All Invested Tokens Are Refunded To The Users.
                ''',
                style: const TextStyle(
                  color: Colors.black,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w400,
                  height: 1.24,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
