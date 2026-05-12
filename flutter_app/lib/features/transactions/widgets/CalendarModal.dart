import 'package:app/core/app_font.dart';
import 'package:app/core/app_formatters.dart';
import 'package:app/features/transactions/enums/TransactionPeriod.dart';
import 'package:calendar_date_picker2/calendar_date_picker2.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class CalendarModal extends StatefulWidget {
  final TransactionPeriod initialPeriod;
  final List<DateTime> initialRange;

  const CalendarModal({
    super.key,
    required this.initialPeriod,
    required this.initialRange,
  });

  @override
  CalendarModalState createState() => CalendarModalState();
}

class CalendarModalState extends State<CalendarModal> {
  late TransactionPeriod _selectedPeriod;
  late List<DateTime> _selectedRange;

  @override
  void initState() {
    super.initState();
    _selectedPeriod = widget.initialPeriod;
    _selectedRange = widget.initialRange;
    _updateRangeFromPreset(_selectedPeriod);
  }

  //* Format Selected Range

  String _getFormattedRange() {
    String start = AppFormatters.date(_selectedRange[0]);

    if (_selectedRange.length > 1) {
      String end = AppFormatters.date(_selectedRange[1]);
      return "$start - $end";
    }

    return "$start - $start";
  }

  //* Format Selected Range From Preset
  void _updateRangeFromPreset(TransactionPeriod period) {
    final now = DateTime.now();
    setState(() {
      _selectedPeriod = period;
      switch (period) {
        case TransactionPeriod.today:
          _selectedRange = [now, now];
          break;
        case TransactionPeriod.yesterday:
          final yesterday = now.subtract(const Duration(days: 1));
          _selectedRange = [yesterday, yesterday];
          break;
        case TransactionPeriod.week:
          _selectedRange = [now.subtract(const Duration(days: 7)), now];
          break;
        case TransactionPeriod.month:
          _selectedRange = [DateTime(now.year, now.month, 1), now];
          break;
        case TransactionPeriod.year:
          _selectedRange = [DateTime(now.year, 1, 1), now];
          break;
        case TransactionPeriod.custom:
          break;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // 1. Current Selection Header
        Text(
          _getFormattedRange(),
          style: TextStyle(
            fontFamily: AppFont.font,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 20),

        // 2. Horizontal Preset List
        SizedBox(
          height: 40,
          child: ScrollConfiguration(
            behavior: ScrollConfiguration.of(context).copyWith(
              dragDevices: {
                PointerDeviceKind.mouse,
                PointerDeviceKind.trackpad,
                PointerDeviceKind.touch,
              },
            ),
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              children: [
                _buildPresetChip("Today", TransactionPeriod.today),
                _buildPresetChip("Yesterday", TransactionPeriod.yesterday),
                _buildPresetChip("This Week", TransactionPeriod.week),
                _buildPresetChip("This Month", TransactionPeriod.month),
                _buildPresetChip("This Year", TransactionPeriod.year),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),

        // 3. Calendar Picker
        CalendarDatePicker2(
          config: CalendarDatePicker2Config(
            calendarType: CalendarDatePicker2Type.range,
            lastDate: DateTime.now(),
            selectedDayHighlightColor: Theme.of(context).colorScheme.primary,
            weekdayLabelTextStyle: const TextStyle(fontWeight: FontWeight.bold),
            controlsTextStyle: const TextStyle(fontWeight: FontWeight.bold),
          ),
          value: _selectedRange,
          onValueChanged: (dates) {
            debugPrint(dates.toString());
            setState(() {
              _selectedRange = dates;
              _selectedPeriod = TransactionPeriod.custom;
            });
          },
        ),

        const SizedBox(height: 20),

        // 4. Action Button
        SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton(
            onPressed: () {
              List<DateTime> finalRange = List.from(_selectedRange);

              if (finalRange.length == 1){
                finalRange.add(finalRange[0]);
              }


              Navigator.pop(context, {
                'period': _selectedPeriod,
                'range': finalRange,
              });

              debugPrint(
                "{'period': $_selectedPeriod,'range': $finalRange,}",
              );
            },
            child: const Text(
              "Apply Filter",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPresetChip(String label, TransactionPeriod period) {
    final bool isSelected = _selectedPeriod == period;
    return Padding(
      padding: const EdgeInsets.only(right: 8.0),
      child: ChoiceChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (bool selected) {
          if (selected) _updateRangeFromPreset(period);
        },
        selectedColor: Theme.of(context).colorScheme.secondary,
        backgroundColor: Theme.of(context).colorScheme.surface,
        labelStyle: TextStyle(
          color: isSelected ? Colors.black : Colors.grey,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
    );
  }
}
