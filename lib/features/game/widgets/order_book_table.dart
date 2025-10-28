import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/models/game_event.dart';
import '../../../core/state/app_state.dart';

const Color _titleBarColor = Color(0xFFE9FBE3);
const Color _titleBorderColor = Color(0xFFD7E4D9);
const Color _titleTextColor = Color(0xFF0B5B29);
const Color _yesBackground = Color(0xFF2F8CFF);
const Color _yesAccent = Color(0xFF1174F2);
const Color _noBackground = Color(0xFFD0466E);
const Color _noAccent = Color(0xFFCB3157);

class GameOrderBookTable extends StatelessWidget {
  const GameOrderBookTable({
    super.key,
    required this.yesEntries,
    required this.noEntries,
    this.title = 'Order Book',
  });

  final List<GameOrderBookEntry> yesEntries;
  final List<GameOrderBookEntry> noEntries;
  final String title;

  @override
  Widget build(BuildContext context) {
    final headerStyle = GoogleFonts.poppins(
      fontSize: 12,
      fontWeight: FontWeight.w600,
      color: _titleTextColor,
    );

    final cellStyle = GoogleFonts.poppins(
      fontSize: 12,
      fontWeight: FontWeight.w500,
    );

    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
          decoration: BoxDecoration(
            color: _titleBarColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: _titleBorderColor),
          ),
          child: Text(
            title,
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.w600,
              color: _titleTextColor,
            ),
          ),
        ),
        const SizedBox(height: 12),
        ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  vertical: 12,
                  horizontal: 18,
                ),
                color: _titleBarColor,
                child: Row(
                  children: [
                    Expanded(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Price', style: headerStyle),
                          RichText(
                            text: TextSpan(
                              text: 'Qty At ',
                              style: headerStyle,
                              children: [
                                TextSpan(
                                  text: '  YES',
                                  style: headerStyle.copyWith(
                                    color: _yesAccent,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Price', style: headerStyle),
                          RichText(
                            text: TextSpan(
                              text: 'Qty At ',
                              style: headerStyle,
                              children: [
                                TextSpan(
                                  text: '  NO',
                                  style: headerStyle.copyWith(color: _noAccent),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: _OrderBookColumn(
                        entries: yesEntries,
                        cellStyle: cellStyle,
                        backgroundColor: _yesBackground,
                        borderRadius: const BorderRadius.only(
                          bottomLeft: Radius.circular(18),
                        ),
                      ),
                    ),
                    Container(width: 2, color: const Color(0xFF1986FF)),
                    Expanded(
                      child: _OrderBookColumn(
                        entries: noEntries,
                        cellStyle: cellStyle,
                        backgroundColor: _noBackground,
                        borderRadius: const BorderRadius.only(
                          bottomRight: Radius.circular(18),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _OrderBookColumn extends StatelessWidget {
  const _OrderBookColumn({
    required this.entries,
    required this.cellStyle,
    required this.backgroundColor,
    required this.borderRadius,
  });

  final List<GameOrderBookEntry> entries;
  final TextStyle cellStyle;
  final Color backgroundColor;
  final BorderRadius borderRadius;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: borderRadius,
      ),
      child: Column(
        children: List.generate(entries.length, (index) {
          final entry = entries[index];
          final isLast = index == entries.length - 1;
          return Container(
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: isLast
                      ? backgroundColor
                      : Colors.white.withOpacity(0.5),
                  width: 1,
                ),
              ),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  entry.price.toStringAsFixed(1),
                  style: cellStyle.copyWith(color: Colors.white),
                ),
                Text(
                  entry.quantity.toStringAsFixed(0),
                  style: cellStyle.copyWith(color: Colors.white),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}
