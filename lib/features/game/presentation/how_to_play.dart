import 'package:flutter/material.dart';

class HowToPlayScreen extends StatelessWidget {
  const HowToPlayScreen({super.key});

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
        title: const Text(
          'How To Play',
          style: TextStyle(
            color: Color(0xFF217216),
            fontWeight: FontWeight.bold,
            fontSize: 22,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(14),
        child: Center(
          child: Column(
            children: [
              const SizedBox(height: 7),
              Text(
                // Paste in the text from your image here!
                '''
Event And Question Selection
Choose An Event And A Question Of Available Match. Platform Will Have A Specific Event And A Yes/No Question, Such As "India To Win The Match Vs Australia?" Or "Virat Kohli Will Score A Fifty In This Match?"
Make A Prediction:
Decide Whether You Think The Answer Is "Yes" Or "No" Based On Your Analysis.
Buy Contracts/Quantity:
Based On Your Prediction, Buy A "Yes" Or "No" Contract. You’ll Need To Set A Price Per Contract And Choose The Quantity You Want To Buy. For Example, You Might Buy 10 "No" Contracts At 5 Each For A Total Stake Of 50.
Keep An Eye On The Event As It Unfolds.
If Your Prediction Is Correct, The Value Of Your Contract Will Increase. You Can Then Sell The Contract To Another User For A Profit. You Can Also Sell A Contract Before The Event Ends If You Want To Lock In A Profit Or Cut Your Losses, But The Value May Have Changed Depending On Market Sentiment And New Information.
Win Or Lose:
If The Event’s Outcome Is What You Predicted, You Win Game Tokens. If The Outcome Is The Opposite, You Lose The Game Token You Staked.
Key Principles:
Prediction Markets:
These Are Platforms Where Users Trade On The Outcome Of Future Events, With Prices Determined By The Collective Market Sentiment And Demand For Each Contract.
Contracts/Quantity:
These Represent A Specific "Yes" Or "No" Outcome For An Event, Similar To A Probability.
The Price Of A Contract Reflects The Market’s Current Probability Of The Event Occurring.
Still Any Doubt ??
Watch Videos On Our YouTube Channel
Example: Cricket Match
Imagine A Question Appears On The App: "Will India Score More Than 200 Runs In Today’s Match?"
1. The Initial Price In The For A "Yes" Or "No" Contract Is Typically Between 0.5 And 10 Let's Say:
The Price For "Yes" Is 5.5
The Price For "No" Is 4.5
(The Total Is Usually 10, So If One Goes Up, The Other Goes Down).
2. You Place Your Trade:
You Are Confident India Will Score High, So You Decide To Buy 100 Shares Of "Yes" At 5.5
Your Total Investment Is 550 (100 Shares X 5.5).
3. The Market Moves:
During The Match, The Home Team Starts Playing Very Well, And The Market Sentiment Twists:
More People Start Buying "Yes," Which Causes The Price Of "Yes" To Rise To 7.0, And The "No" Price Drops To 3.0.
4. You Have Two Options:
Hold Until The End You Keep Your Shares. If India Scores More Than 200, Your Prediction Is Correct. Each "Yes" Share Is Now Worth 10. Your Total Payout Is 1000. For A Profit Of 450 Over Investment. If India Falls Short Of 200, Your Prediction Is Wrong And Your Shares Become Worthless, So You Lose Your 550 Initial Investment.
Sell Your Tokens Early You Can Sell Your 100 "Yes" Shares Before The Match Ends While The Price Is High At 7.0. You Sell Your Shares For 700, Making Immediate Profit Of 150 (700 – 550) And Avoiding The Risk Of The Final Outcome.
                ''',
                style: const TextStyle(
                  color: Colors.black,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w400,
                  height: 1.3,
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
