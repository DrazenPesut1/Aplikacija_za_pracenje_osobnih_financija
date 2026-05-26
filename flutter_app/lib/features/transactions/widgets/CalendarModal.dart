import 'package:app/core/app_font.dart';
import 'package:app/core/app_formatters.dart';
import 'package:app/core/widgets/my_button.dart';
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

    if (_selectedRange.length > 1 && _selectedRange[0] != _selectedRange[1]) {
      String end = AppFormatters.date(_selectedRange[1]);
      return "$start - $end";
    }

    return start;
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
    final colors = Theme.of(context).colorScheme;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        //* Top Date
        Text(
          _getFormattedRange(),
          style: TextStyle(
            fontFamily: AppFont.font,
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: colors.onSurface,
          ),
        ),
        const SizedBox(height: 20),

        //* Horizontal Preset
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

        //* Calendar Picker
        CalendarDatePicker2(
          config: CalendarDatePicker2Config(
            calendarType: CalendarDatePicker2Type.range,
            lastDate: DateTime.now(),
            selectedDayHighlightColor: colors.primary,
            selectedDayTextStyle: TextStyle(
              fontSize: 14.0,
              fontWeight: FontWeight.bold,
              fontFamily: AppFont.font,
              color: colors.onSurface,
            ),
            dayTextStyle: TextStyle(
              fontSize: 14.0,
              fontWeight: FontWeight.bold,
              fontFamily: AppFont.font,
              color: colors.onSurfaceVariant,
            ),
            weekdayLabelTextStyle: TextStyle(
              fontSize: 14.0,
              fontWeight: FontWeight.bold,
              fontFamily: AppFont.font,
            ),
            controlsTextStyle: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14.0,
              fontFamily: AppFont.font,
              color: colors.onSurface,
            ),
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

        //* Action Button
        MyButton(
          text: "Apply",
          onTap: () async {
            List<DateTime> finalRange = List.from(_selectedRange);

            if (finalRange.length == 1) {
              finalRange.add(finalRange[0]);
            }

            Navigator.pop(context, {
              'period': _selectedPeriod,
              'range': finalRange,
            });

            debugPrint("{'period': $_selectedPeriod,'range': $finalRange,}");
          },
        ),
      ],
    );
  }

  Widget _buildPresetChip(String label, TransactionPeriod period) {
    final colors = Theme.of(context).colorScheme;
    final bool isSelected = _selectedPeriod == period;
    return Padding(
      padding: const EdgeInsets.only(right: 8.0),
      child: ChoiceChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (bool selected) {
          if (selected) _updateRangeFromPreset(period);
        },

        // 1. Force the individual side property to be transparent/none
        side: BorderSide.none,

        // 2. Apply the border radius to the overall shape parameter
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.0),
        ),

        selectedColor: colors.primary,
        backgroundColor: colors.surfaceContainerHigh,
        checkmarkColor: colors.onSurface,
        labelStyle: TextStyle(
          color: isSelected ? colors.onSurface : colors.onSurfaceVariant,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          fontFamily: AppFont.font,
          fontSize: 14.0,
        ),
      ),
    );
  }
}
