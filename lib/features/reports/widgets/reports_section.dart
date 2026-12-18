import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_error_view.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/app_inputs.dart';
import '../../../core/widgets/app_pickers.dart';
import '../../../data/datasources/report_picker.dart';
import '../../../data/repositories/medical_repository.dart';
import '../cubit/reports_cubit.dart';
import 'reports_skeleton.dart';

/// The medical reports of one patient: the uploaded files, an "add" button
/// that picks and uploads at once, and the reason when something fails.
///
/// A report belongs to the patient, so the list follows [dependantId] (null =
/// the account holder) and reloads when it changes.
class ReportsSection extends StatelessWidget {
  const ReportsSection({
    super.key,
    required this.dependantId,
    required this.title,
    required this.addLabel,
    this.showFormatsHint = false,
  });

  final String? dependantId;
  final String title;

  /// Label of the add button, also the title of the source sheet.
  final String addLabel;

  /// "PDF, JPG, PNG · 10MB" under the button.
  final bool showFormatsHint;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      // A new patient is a new list: the cubit is created again.
      key: ValueKey(dependantId),
      create: (c) => ReportsCubit(
        c.read<MedicalRepository>(),
        c.read<ReportPicker>(),
        dependantId: dependantId,
      ),
      child: _ReportsView(
        title: title,
        addLabel: addLabel,
        showFormatsHint: showFormatsHint,
      ),
    );
  }
}

class _ReportsView extends StatelessWidget {
  const _ReportsView({
    required this.title,
    required this.addLabel,
    required this.showFormatsHint,
  });

  final String title;
  final String addLabel;
  final bool showFormatsHint;

  static ReportSource _source(PickSource s) => switch (s) {
    PickSource.photos => ReportSource.photos,
    PickSource.files => ReportSource.files,
    PickSource.camera => ReportSource.camera,
  };

  Future<void> _add(BuildContext context) async {
    final cubit = context.read<ReportsCubit>();
    final source = await showPickSourceSheet(context, title: addLabel);
    if (source != null) await cubit.pick(_source(source));
  }

  String _problem(BuildContext context, ReportsState s) {
    final l10n = context.l10n;
    return switch (s.problem!) {
      ReportsProblem.tooLarge => l10n.reportTooLarge,
      ReportsProblem.unsupportedType => l10n.reportUnsupported,
      ReportsProblem.permissionDenied => l10n.pickerDenied,
      ReportsProblem.failed => s.failure?.message(l10n) ?? l10n.errorsUnknown,
    };
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ReportsCubit, ReportsState>(
      builder: (context, s) {
        final cubit = context.read<ReportsCubit>();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.s10,
          children: [
            Text(title, style: AppText.h2),
            switch (s.status) {
              ReportsStatus.loading => const ReportsSkeleton(),
              ReportsStatus.failure => AppErrorView(
                offline: s.offline,
                onRetry: cubit.load,
              ),
              ReportsStatus.ready => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppSpacing.s10,
                children: [
                  for (final r in s.reports)
                    AppFileChip(
                      name: r.name,
                      onRemove: s.deleting.contains(r.id)
                          ? null
                          : () => cubit.delete(r.id),
                    ),
                  if (s.isUploading) const ReportsSkeleton(),
                  AppAddButton(
                    addLabel,
                    onPressed: s.isUploading ? null : () => _add(context),
                  ),
                  if (showFormatsHint)
                    Text(
                      context.l10n.pickerFormats,
                      textAlign: TextAlign.center,
                      style: AppText.bodySoft,
                    ),
                  if (s.problem != null)
                    AppAlert(
                      icon: AppIcons.info,
                      showIcon: false,
                      danger: s.problem != ReportsProblem.permissionDenied,
                      text: _problem(context, s),
                    ),
                ],
              ),
            },
          ],
        );
      },
    );
  }
}
