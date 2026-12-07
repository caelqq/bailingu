import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:image_picker/image_picker.dart';

import '../services/audio.dart';
import '../models/word.dart';
import '../services/app_state.dart';
import '../strings.dart';
import '../theme/app_theme.dart';
import '../widgets/widgets.dart';

// ============================================================
// ADD WORD SCREEN  ("Bag-ong Pulong")
// Word + syllables, plus an optional recorded voice and photo.
// ============================================================
class AddWordScreen extends StatefulWidget {
  const AddWordScreen({super.key});

  @override
  State<AddWordScreen> createState() => _AddWordScreenState();
}

class _AddWordScreenState extends State<AddWordScreen> {
  final _text = TextEditingController();
  final _split = TextEditingController();
  String message = '';

  bool _recording = false;
  String? _audioPath; // where the recorded voice is
  String recordMessage = '';
  Uint8List? _photo; // the photo the family picked
  bool _photoLoading = false;

  bool get full => app.custom.length >= maxCustomWords;

  @override
  void dispose() {
    if (_recording) cancelRecording();
    _text.dispose();
    _split.dispose();
    super.dispose();
  }

  /// Every time the word changes, guess the syllables.
  void _onWordChanged(String value) {
    final t = value.trim().toLowerCase();
    setState(() {
      _split.text = t.isEmpty ? '' : splitWord(t).join(' · ');
      message = '';
    });
  }

  // ---------- voice ----------

  Future<void> _toggleRecord() async {
    if (_recording) {
      final path = await stopRecording();
      if (!mounted) return;
      setState(() {
        _recording = false;
        if (path != null) _audioPath = path;
        // REVIEW: medium: mixed English
        recordMessage = path == null ? 'Wala ma-save ang recording.' : '';
      });
      return;
    }
    final ok = await startRecording();
    if (!mounted) return;
    setState(() {
      _recording = ok;
      recordMessage = ok
          ? ''
          // REVIEW: medium: mixed English
          : 'Dili ma-access ang mikropono. I-allow ang mic sa browser.';
    });
  }

  // ---------- photo ----------

  Future<void> _pickPhoto() async {
    setState(() => _photoLoading = true);
    try {
      final file = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 900,
        maxHeight: 900,
        imageQuality: 85,
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      if (bytes.length > 3000000) {
        setState(() => message = 'Pilia ang litrato nga ubos sa 3 MB.');
        return;
      }
      setState(() {
        _photo = bytes;
        message = '';
      });
    } catch (_) {
      // REVIEW: medium
      if (mounted) setState(() => message = 'Dili ma-abli ang litrato.');
    } finally {
      if (mounted) setState(() => _photoLoading = false);
    }
  }

  // ---------- saving ----------

  /// Returns a message if something is wrong, or null if the word is fine.
  String? _check(String word, List<String> parts) {
    if (full) {
      // REVIEW: medium: 'papasa'
      return 'Puno na ang $maxCustomWords ka bag-ong pulong. Papasa una ang usa.';
    }
    if (_recording) {
      return 'Hunonga una ang recording.';
    }
    if (word.isEmpty || parts.isEmpty) {
      return 'Isulat una ang pulong ug ang mga silaba.';
    }
    if (parts.join() != word) {
      // REVIEW: medium
      return 'Ihiusa ang mga silaba aron mahimong imong pulong.';
    }
    if (parts.length < 2 || parts.length > 4) {
      return 'Kinahanglan 2 hangtod 4 ka silaba.';
    }
    if (kWords.any((w) => w.text == word) ||
        app.custom.any((w) => w.text == word)) {
      return 'Naa na ni nga pulong.';
    }
    return null;
  }

  void _save() {
    final word = _text.text.trim().toLowerCase();
    final parts = _split.text
        .split(RegExp(r'[·.\-\s]+'))
        .where((p) => p.isNotEmpty)
        .map((p) => p.toLowerCase())
        .toList();

    final error = _check(word, parts);
    if (error != null) {
      setState(() => message = error);
      return;
    }
    app.addWord(
      Word(
        id: 'custom-$word',
        text: word,
        parts: parts,
        picture: 'word',
        audio: _audioPath,
        photo: _photo,
      ),
    );
    goTo(context, '/words');
  }

  // ---------- screen ----------

  @override
  Widget build(BuildContext context) {
    final left = maxCustomWords - app.custom.length;
    final parts = _split.text
        .split(RegExp(r'[·.\-\s]+'))
        .where((p) => p.isNotEmpty)
        .toList();
    return ScreenScaffold(
      gap: AppSpace.lg,
      children: [
        const ScreenHeader(title: 'Bag-ong Pulong', backRoute: '/words'),
        Text(
          full
              ? 'Puno na: $maxCustomWords sa $maxCustomWords'
              : 'Nahabilin: $left sa $maxCustomWords',
          style: body(AppText.small, color: AppColors.muted),
        ),
        _step(
          1,
          'Atong pulong',
          ToyInput(
            controller: _text,
            hint: 'Pananglitan: iring',
            onChanged: _onWordChanged,
            formatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[a-zA-ZñÑ]')),
              LengthLimitingTextInputFormatter(20),
            ],
          ),
        ),
        _step(
          2,
          'Mga silaba',
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // live preview: one colored block per syllable
              SizedBox(
                height: 64,
                child: parts.isEmpty
                    ? Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Makita dinhi ang mga silaba',
                          style: body(
                            AppText.small,
                            color: AppColors.muted,
                            weight: FontWeight.w700,
                          ),
                        ),
                      )
                    : ListView(
                        scrollDirection: Axis.horizontal,
                        children: [
                          for (var i = 0; i < parts.length; i++)
                            Padding(
                              padding: const EdgeInsets.only(
                                right: 8,
                                bottom: 6,
                              ),
                              child: ToySurface(
                                color: const [
                                  AppColors.yellow,
                                  AppColors.teal,
                                  AppColors.pink,
                                  AppColors.primary,
                                ][i % 4],
                                radius: AppRadius.md,
                                depth: AppShadow.tiny,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 4,
                                ),
                                child: Text(
                                  parts[i],
                                  style: display(AppText.heading),
                                ),
                              ),
                            ),
                        ],
                      ),
              ),
              const SizedBox(height: AppSpace.sm),
              ToyInput(
                controller: _split,
                hint: 'i · ring',
                fontSize: 24,
                semanticLabel: 'Usba ang mga silaba',
                onChanged: (_) => setState(() => message = ''),
              ),
              const SizedBox(height: 6),
              Text(
                'Usba kung dili husto. Gamita ang space o dash (-) sa taliwala sa silaba. 2 hangtod 4 ra.',
                style: body(
                  AppText.caption,
                  color: AppColors.muted,
                  weight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        _step(3, 'Imong tingog', _recordArea(), optional: true),
        _step(4, 'Litrato', _photoArea(), optional: true),
        if (message.isNotEmpty)
          ToySurface(
            color: AppColors.blush,
            radius: AppRadius.sm + 2,
            depth: 0,
            borderWidth: AppBorder.thin,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(
              children: [
                const Icon(
                  Icons.info_rounded,
                  size: 22,
                  color: AppColors.foreground,
                ),
                const SizedBox(width: 8),
                Expanded(child: Text(message, style: body(AppText.small))),
              ],
            ),
          ),
        Opacity(
          opacity: full ? 0.45 : 1,
          child: ToyButton(
            color: AppColors.teal,
            onTap: _save,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.check_rounded,
                  size: 30,
                  color: AppColors.foreground,
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      // REVIEW: medium: English 'save'
                      'I-save',
                      maxLines: 1,
                      softWrap: false,
                      style: display(AppText.heading, height: 1.15),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const DeviceNote(),
      ],
    );
  }

  /// A numbered card for one step of adding a word.
  Widget _step(int n, String title, Widget child, {bool optional = false}) {
    return ToyCard(
      radius: AppRadius.xl,
      padding: const EdgeInsets.all(AppSpace.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              ToySurface(
                color: AppColors.primary,
                radius: AppRadius.pill,
                depth: 0,
                borderWidth: AppBorder.thin,
                constraints: const BoxConstraints.tightFor(
                  width: 32,
                  height: 32,
                ),
                child: Center(
                  child: Text('$n', style: display(AppText.normal)),
                ),
              ),
              const SizedBox(width: AppSpace.sm),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    title,
                    maxLines: 1,
                    softWrap: false,
                    style: display(AppText.large),
                  ),
                ),
              ),
              if (optional) ...[
                const SizedBox(width: AppSpace.sm),
                Text(
                  // REVIEW: low: English, not Cebuano
                  '(optional)',
                  style: body(AppText.caption, color: AppColors.muted),
                ),
              ],
            ],
          ),
          const SizedBox(height: AppSpace.md),
          child,
        ],
      ),
    );
  }

  /// The big pink microphone button, the little sound bars, and "Paminawa".
  Widget _recordArea() {
    const bars = [15.0, 28.0, 20.0, 34.0, 24.0, 31.0, 18.0, 27.0, 16.0, 25.0];
    final active = _recording || _audioPath != null;
    final status = _recording
        // REVIEW: medium: mixed English
        ? 'Nag-record... i-tap pag-usab aron mohunong'
        : _audioPath != null
        // REVIEW: medium: mixed English
        ? 'Na-record na! I-tap ang mic aron usbon.'
        // REVIEW: medium: mixed English
        : 'I-tap ang mic aron i-record ang imong tingog';

    return Column(
      children: [
        Pulse(
          active: _recording,
          child: ToyButton(
            circle: true,
            size: 84,
            color: _recording ? AppColors.primary : AppColors.pink,
            semanticLabel: _recording ? 'Hunonga ang recording' : 'I-record',
            onTap: _toggleRecord,
            child: Icon(
              _recording ? Icons.stop_rounded : Icons.mic_rounded,
              size: 40,
              color: AppColors.foreground,
            ),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 34,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              for (var i = 0; i < bars.length; i++) ...[
                if (i > 0) const SizedBox(width: 5),
                Container(
                  width: 6,
                  height: bars[i],
                  decoration: BoxDecoration(
                    color: active ? AppColors.teal : AppColors.secondary,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(
          status,
          textAlign: TextAlign.center,
          style: body(
            AppText.small,
            color: AppColors.muted,
            weight: FontWeight.w700,
          ),
        ),
        if (recordMessage.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(
            recordMessage,
            textAlign: TextAlign.center,
            style: body(AppText.small),
          ),
        ],
        if (_audioPath != null && !_recording) ...[
          const SizedBox(height: 12),
          ToyButton(
            color: AppColors.teal,
            onTap: () => playRecording(_audioPath!),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.volume_up_rounded,
                  size: 26,
                  color: AppColors.foreground,
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      'Paminawa',
                      maxLines: 1,
                      softWrap: false,
                      style: display(AppText.large, height: 1.15),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  /// The photo preview (with an X to remove it) and the dashed "Litrato" button.
  Widget _photoArea() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_photo != null) ...[
          SizedBox(
            height: 130,
            child: Stack(
              children: [
                Center(
                  child: ToySurface(
                    radius: AppRadius.md,
                    depth: AppShadow.small,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadius.md - 3),
                      child: Image.memory(
                        _photo!,
                        height: 112,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 0,
                  right: 0,
                  child: RemoveDot(
                    onTap: () => setState(() => _photo = null),
                    label: S.removePhoto,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
        ],
        if (_photoLoading)
          const SizedBox(height: 68, child: ToyLoading())
        else
          CustomPaint(
            foregroundPainter: DashedPainter(radius: AppRadius.xl),
            child: Semantics(
              button: true,
              label: _photo == null
                  ? 'Pagdugang og litrato'
                  : 'Usba ang litrato',
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _pickPhoto,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 68),
                  child: ExcludeSemantics(
                    child: Center(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.photo_camera_rounded,
                            size: 28,
                            color: AppColors.foreground,
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                _photo == null
                                    ? 'Pagdugang og litrato'
                                    : 'Usba ang litrato',
                                maxLines: 1,
                                softWrap: false,
                                style: display(AppText.large, height: 1.15),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
