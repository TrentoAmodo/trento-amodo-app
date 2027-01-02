import 'package:material_ui/material_ui.dart';

import '../../components/app_choice_chip.dart';
import '../../components/app_snack_bar.dart';
import '../../components/input_field.dart';
import '../../components/primary_button.dart';
import '../../components/screen_header.dart';
import '../../services/feedback_service.dart';
import '../../theme/colors.dart';
import '../../theme/spacing.dart';
import '../../theme/typography.dart';

class FeedbackScreen extends StatefulWidget {
  /// Optional, mainly for tests.
  final FeedbackService? feedbackService;

  const FeedbackScreen({super.key, this.feedbackService});

  @override
  State<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends State<FeedbackScreen> {
  static const int _maxLength = 1000;

  final _descriptionController = TextEditingController();
  late final FeedbackService _service =
      widget.feedbackService ?? FeedbackService();

  FeedbackType _type = FeedbackType.technicalProblem;
  String? _error;
  bool _sending = false;

  String get _hint => _type == FeedbackType.technicalProblem
      ? 'What went wrong, and where in the app?'
      : 'What would you like us to improve?';

  Future<void> _submit() async {
    if (_sending) return;

    final description = _descriptionController.text.trim();
    if (description.isEmpty) {
      setState(() => _error = 'Please describe the problem or suggestion.');
      return;
    }

    setState(() {
      _error = null;
      _sending = true;
    });

    try {
      await _service.submit(type: _type, description: description);
      if (!mounted) return;
      showAppMessage(context, 'Thank you! Your feedback has been sent.');
      if (Navigator.canPop(context)) Navigator.pop(context);
    } catch (_) {
      if (!mounted) return;
      showAppMessage(
        context,
        'Feedback could not be sent. Please try again.',
        type: AppMessageType.error,
      );
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    if (widget.feedbackService == null) _service.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const ScreenHeader(title: 'Reports and feedback'),
                  const SizedBox(height: AppSpacing.md),
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Found a problem or have an idea? Tell us: it helps '
                            'us improve TrentoAModo.',
                            style: AppTypography.caption.copyWith(
                              fontSize: 13,
                              height: 1.4,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          Text('TYPE', style: AppTypography.caption),
                          const SizedBox(height: AppSpacing.sm),
                          Row(
                            children: [
                              for (final type in FeedbackType.values)
                                Expanded(
                                  child: Padding(
                                    padding: EdgeInsets.only(
                                      right: type == FeedbackType.values.last
                                          ? 0
                                          : AppSpacing.sm,
                                    ),
                                    child: AppChoiceChip(
                                      label: type.label,
                                      selected: _type == type,
                                      onSelected: () =>
                                          setState(() => _type = type),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          InputField(
                            label: 'Description',
                            hint: _hint,
                            controller: _descriptionController,
                            minLines: 5,
                            maxLines: 8,
                            maxLength: _maxLength,
                            errorText: _error,
                            onChanged: (_) {
                              if (_error != null) {
                                setState(() => _error = null);
                              }
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (_sending)
                    const Padding(
                      padding: EdgeInsets.only(bottom: AppSpacing.sm),
                      child: LinearProgressIndicator(minHeight: 2),
                    ),
                  const SizedBox(height: AppSpacing.sm),
                  SizedBox(
                    width: double.infinity,
                    child: PrimaryButton(
                      text: 'Send feedback',
                      icon: Icons.send,
                      onPressed: _sending ? null : _submit,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
