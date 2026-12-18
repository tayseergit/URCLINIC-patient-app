import 'package:flutter/material.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_field.dart';

/// "أضف التاريخ الطبي" textarea with "٠/٢٥٠" counter.
class HistoryField extends StatefulWidget {
  const HistoryField({super.key, required this.value, required this.onChanged});

  final String value;
  final ValueChanged<String> onChanged;

  @override
  State<HistoryField> createState() => _HistoryFieldState();
}

class _HistoryFieldState extends State<HistoryField> {
  late final _controller = TextEditingController(text: widget.value);

  static const _max = 250;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s10,
      children: [
        Text(context.l10n.bookingAddHistory, style: AppText.h2),
        // `.up-f textarea` is 104px tall: 3 lines + padding.
        AppTextField(
          controller: _controller,
          hint: context.l10n.bookingAddHistory,
          maxLines: 3,
          maxLength: _max,
          onChanged: widget.onChanged,
        ),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: Text(
            context.slashCounter(widget.value.length, _max),
            style: AppText.caption,
          ),
        ),
      ],
    );
  }
}
