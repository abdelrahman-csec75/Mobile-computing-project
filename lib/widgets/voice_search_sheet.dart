import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart';

import '../utils/app_theme.dart';

Future<String?> showVoiceSearchSheet(BuildContext context) {
  return showModalBottomSheet<String>(
    context: context,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (_) => const _VoiceSheet(),
  );
}

class _VoiceSheet extends StatefulWidget {
  const _VoiceSheet();

  @override
  State<_VoiceSheet> createState() => _VoiceSheetState();
}

class _VoiceSheetState extends State<_VoiceSheet>
    with SingleTickerProviderStateMixin {
  final SpeechToText _speech = SpeechToText();
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );
  String _recognizedText = '';
  String _statusText = 'Starting...';
  bool _finished = false;

  @override
  void initState() {
    super.initState();
    _pulse.repeat(reverse: true);
    _initializeSpeech();
  }

  @override
  void dispose() {
    _speech.stop();
    _pulse.dispose();
    super.dispose();
  }

  Future<void> _initializeSpeech() async {
    final available = await _speech.initialize(
      onError: (error) {
        if (!mounted) return;
        setState(() {
          _statusText = error.errorMsg.isNotEmpty
              ? error.errorMsg
              : 'Speech recognition is unavailable';
        });
      },
      onStatus: (status) {
        if (!mounted || _finished) return;
        if (status == 'done' || status == 'notListening') {
          if (_recognizedText.trim().isNotEmpty) {
            _returnResult(_recognizedText);
          } else {
            setState(() {
              _statusText = 'No speech detected';
            });
          }
        }
      },
    );

    if (!mounted) return;
    if (!available) {
      setState(() {
        _statusText = 'Speech recognition is unavailable';
      });
      return;
    }

    setState(() {
      _statusText = 'Listening...';
    });
    await _speech.listen(
      onResult: (result) {
        if (!mounted) return;
        setState(() {
          _recognizedText = result.recognizedWords;
          _statusText = result.finalResult ? 'Processing...' : 'Listening...';
        });
        if (result.finalResult && result.recognizedWords.trim().isNotEmpty) {
          _returnResult(result.recognizedWords);
        }
      },
      listenOptions: SpeechListenOptions(
        listenMode: ListenMode.confirmation,
        cancelOnError: true,
        partialResults: true,
      ),
    );
  }

  void _returnResult(String text) {
    if (_finished) return;
    _finished = true;
    _speech.stop();
    Navigator.pop(context, text.trim());
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ScaleTransition(
              scale: Tween<double>(begin: 0.9, end: 1.15).animate(
                CurvedAnimation(parent: _pulse, curve: Curves.easeInOut),
              ),
              child: Container(
                width: 84,
                height: 84,
                decoration: const BoxDecoration(
                  color: AppTheme.ball,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.mic, size: 40, color: AppTheme.navy),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              _statusText,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppTheme.navy,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              _recognizedText.isEmpty
                  ? 'Say the name of the equipment'
                  : _recognizedText,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppTheme.muted),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
          ],
        ),
      ),
    );
  }
}
