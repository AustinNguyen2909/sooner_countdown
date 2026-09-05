import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/result/result.dart';
import '../domain/join_code.dart';
import '../domain/share.dart';

/// Join by code, or by deep link.
///
/// A universal link opens the app straight into this screen with the code
/// prefilled; if the app is not installed, the web page renders the countdown
/// server-side instead (technical-design.md §12.1, §12.2).
class JoinShareView extends ConsumerStatefulWidget {
  const JoinShareView({super.key, this.prefilledCode});

  final String? prefilledCode;

  @override
  ConsumerState<JoinShareView> createState() => _JoinShareViewState();
}

class _JoinShareViewState extends ConsumerState<JoinShareView> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.prefilledCode ?? '',
  );
  bool _busy = false;
  String? _error;

  @override
  Widget build(BuildContext context) {
    final code = JoinCode.tryParse(_controller.text);

    return Scaffold(
      appBar: AppBar(title: const Text('Join a countdown')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Enter the six-character code from the invite.'),
            const SizedBox(height: 16),
            TextField(
              controller: _controller,
              autofocus: widget.prefilledCode == null,
              textCapitalization: TextCapitalization.characters,
              maxLength: JoinCode.length + 1,
              decoration: InputDecoration(
                hintText: 'ABC-123',
                errorText: _error,
                counterText: '',
              ),
              onChanged: (_) => setState(() => _error = null),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: code == null || _busy ? null : () => _join(code),
              child: _busy
                  ? const SizedBox(
                      height: 16,
                      width: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Join'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _join(JoinCode code) async {
    setState(() {
      _busy = true;
      _error = null;
    });

    final result = await ref.read(shareRepositoryProvider).join(code.raw);
    if (!mounted) return;

    switch (result) {
      case Ok<Share>():
        setState(() => _busy = false);
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Joined. The countdown is on your list.'),
          ),
        );

      case Err<Share>(:final error):
        setState(() {
          _busy = false;
          _error = _describe(error);
        });
    }
  }

  /// Rate limiting is what makes code enumeration impractical, so the message
  /// says so plainly rather than pretending the code was wrong (§12.3).
  String _describe(Object error) => switch (error) {
    JoinShareFailure.invalidCode => 'That code does not look right.',
    JoinShareFailure.notFound => 'No countdown found for that code.',
    JoinShareFailure.revoked => 'The owner has stopped sharing this countdown.',
    JoinShareFailure.alreadyMember => 'You have already joined this one.',
    JoinShareFailure.rateLimited => 'Too many attempts. Try again in an hour.',
    _ => 'Could not join right now. Check your connection.',
  };

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}
