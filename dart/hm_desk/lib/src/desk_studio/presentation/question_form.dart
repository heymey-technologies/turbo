// The question form (r22): searchable track, subject and topic pickers, a question with an optional picture, two to six
// options (each may carry a picture), the source facts every question needs, validation that mirrors the server, and a live
// preview of what a learner will see. Pictures go straight to Cloudinary with a short-lived signature from the API; the
// API secret never reaches the browser. Saves as a draft or sends for review. Nothing here publishes.
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hm_design/hm_design.dart';

import '../../common/desk_exams.dart';
import '../../common/desk_kit.dart';
import '../../home/presentation/desk_ui.dart';
import 'studio_screens.dart' show studioSavedText, studioTopicsProvider;

/// A picture stored on Cloudinary.
@immutable
class UploadedImage {
  const UploadedImage(this.url);
  final String url;
}

/// Picks a picture and uploads it. Replaced in tests.
abstract interface class DeskImageUploader {
  /// The stored picture, or null when staff cancel. Throws a [DeskUploadProblem] with a plain reason.
  Future<UploadedImage?> pickAndUpload(String purpose);
}

class DeskUploadProblem implements Exception {
  const DeskUploadProblem(this.message);
  final String message;
  @override
  String toString() => message;
}

class CloudinaryUploader implements DeskImageUploader {
  CloudinaryUploader(this._api, [ImagePicker? picker])
    : _picker = picker ?? ImagePicker();
  final HmApi _api;
  final ImagePicker _picker;

  @override
  Future<UploadedImage?> pickAndUpload(String purpose) async {
    final file = await _picker.pickImage(
      source: ImageSource.gallery,
      requestFullMetadata: false,
    );
    if (file == null) return null;
    final bytes = await file.readAsBytes();
    if (bytes.length > 5 * 1024 * 1024) {
      throw const DeskUploadProblem(
        'That picture is over 5 MB. Choose a smaller one.',
      );
    }
    final sig = await _api.signDeskMedia(purpose);
    final req = http.MultipartRequest('POST', Uri.parse('${sig['uploadUrl']}'))
      ..fields.addAll({
        'api_key': '${sig['apiKey']}',
        'timestamp': '${sig['timestamp']}',
        'signature': '${sig['signature']}',
        'folder': '${sig['folder']}',
        'format': '${sig['format']}',
        'transformation': '${sig['transformation']}',
        'allowed_formats': '${sig['allowedFormats']}',
      })
      ..files.add(
        http.MultipartFile.fromBytes('file', bytes, filename: file.name),
      );
    final res = await http.Response.fromStream(
      await req.send().timeout(const Duration(seconds: 60)),
    );
    if (res.statusCode != 200) {
      throw const DeskUploadProblem(
        'The picture could not be uploaded. Use a JPG, PNG or WebP picture and try again.',
      );
    }
    final url = (jsonDecode(res.body) as Map)['secure_url'];
    if (url is! String) {
      throw const DeskUploadProblem(
        'The picture host sent no link. Try again.',
      );
    }
    return UploadedImage(url);
  }
}

final deskImageUploaderProvider = Provider<DeskImageUploader>(
  (ref) => CloudinaryUploader(ref.watch(hmApiProvider)),
);

const _letters = ['a', 'b', 'c', 'd', 'e', 'f'];

const _sourceKinds = {
  'pyq': 'Official past paper',
  'textbook': 'Textbook',
  'official': 'Government page',
  'original': 'Original question',
};

class _Opt {
  final text = TextEditingController();
  final alt = TextEditingController();
  String? image;
  void dispose() {
    text.dispose();
    alt.dispose();
  }
}

class QuestionEditor extends ConsumerStatefulWidget {
  const QuestionEditor({super.key, this.id, required this.onDone});
  final String? id;
  final VoidCallback onDone;

  @override
  ConsumerState<QuestionEditor> createState() => _QuestionEditorState();
}

class _QuestionEditorState extends ConsumerState<QuestionEditor> {
  final _stem = TextEditingController();
  final _stemAlt = TextEditingController();
  final _explanation = TextEditingController();
  final _citation = TextEditingController();
  final _url = TextEditingController();
  final _answerKey = TextEditingController();
  final _year = TextEditingController();
  final _number = TextEditingController();
  final _options = [_Opt(), _Opt(), _Opt(), _Opt()];
  String? _stemImage;
  String? _exam;
  String? _subject;
  String? _topicId;
  String _correct = 'a';
  int _difficulty = 3;
  String _language = 'en';
  String _sourceKind = 'textbook';
  bool _loading = false;
  bool _busy = false;
  bool _editable = true;
  String? _uploading;
  List<String> _problems = const [];

  @override
  void initState() {
    super.initState();
    for (final c in [_stem, _stemAlt, _explanation, _citation]) {
      c.addListener(() => setState(() {}));
    }
    for (final o in _options) {
      o.text.addListener(() => setState(() {}));
    }
    if (widget.id != null) _load(widget.id!);
  }

  @override
  void dispose() {
    for (final c in [
      _stem,
      _stemAlt,
      _explanation,
      _citation,
      _url,
      _answerKey,
      _year,
      _number,
    ]) {
      c.dispose();
    }
    for (final o in _options) {
      o.dispose();
    }
    super.dispose();
  }

  Future<void> _load(String id) async {
    setState(() => _loading = true);
    try {
      final q = await ref.read(hmApiProvider).studioQuestion(id);
      final opts = [
        for (final o in (q['options'] as List? ?? const []))
          if (o is Map) o,
      ];
      while (_options.length < opts.length) {
        _options.add(_Opt());
      }
      for (var i = 0; i < opts.length; i++) {
        _options[i].text.text = '${opts[i]['text']}';
        _options[i].image = opts[i]['imageUrl'] as String?;
        _options[i].alt.text = '${opts[i]['imageAlt'] ?? ''}';
      }
      final src = q['source'] is Map
          ? (q['source'] as Map).cast<String, dynamic>()
          : const <String, dynamic>{};
      final pyq = q['pyq'] is Map
          ? (q['pyq'] as Map).cast<String, dynamic>()
          : const <String, dynamic>{};
      final correct = q['correctOptionIds'] as List? ?? const [];
      setState(() {
        _stem.text = '${q['stem']}';
        _stemImage = q['imageUrl'] as String?;
        _stemAlt.text = '${q['imageAlt'] ?? ''}';
        _explanation.text = '${q['explanationMarkdown']}';
        _citation.text = '${src['citation'] ?? ''}';
        _url.text = '${src['url'] ?? ''}';
        _answerKey.text = '${src['answerKeySource'] ?? ''}';
        _sourceKind = '${src['kind'] ?? 'textbook'}';
        _topicId = '${q['topicId']}';
        _exam = pyq['examCode'] as String?;
        _year.text = pyq['year'] == null ? '' : '${pyq['year']}';
        _number.text = pyq['number'] == null ? '' : '${pyq['number']}';
        _correct = correct.isEmpty ? 'a' : '${correct.first}';
        _difficulty = q['difficulty'] is int ? q['difficulty'] as int : 3;
        _language = '${q['language']}' == 'ta' ? 'ta' : 'en';
        _editable = q['status'] == 'draft';
        _loading = false;
      });
    } on Object catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      HmToast.error(context, deskError(e));
    }
  }

  /// The same rules as the server, so mistakes show before saving.
  List<String> _check() {
    final p = <String>[];
    if (_topicId == null) p.add('Pick a topic.');
    if (_stem.text.trim().length < 10) {
      p.add('Write the question (at least 10 characters).');
    }
    if (_stemImage != null && _stemAlt.text.trim().isEmpty) {
      p.add('Describe the question picture for screen readers.');
    }
    final texts = [for (final o in _options) o.text.text.trim().toLowerCase()];
    for (var i = 0; i < _options.length; i++) {
      if (_options[i].text.text.trim().isEmpty && _options[i].image == null) {
        p.add('Option ${_letters[i].toUpperCase()} needs text or a picture.');
      }
      if (_options[i].image != null && _options[i].alt.text.trim().isEmpty) {
        p.add('Describe the picture on option ${_letters[i].toUpperCase()}.');
      }
    }
    final written = texts.where((t) => t.isNotEmpty).toList();
    if (written.toSet().length != written.length) {
      p.add('Options must be different from each other.');
    }
    if (_explanation.text.trim().length < 10) {
      p.add('Write an explanation (at least 10 characters).');
    }
    if (_citation.text.trim().length < 3) {
      p.add('Cite the source (title of the paper, textbook or page).');
    }
    bool https(String v) => v.trim().startsWith('https://');
    if (_url.text.trim().isNotEmpty && !https(_url.text)) {
      p.add('The source link must start with https://.');
    }
    if (_sourceKind == 'pyq' || _sourceKind == 'official') {
      if (_url.text.trim().isEmpty) {
        p.add('Add the link to the official page or paper.');
      }
    }
    if (_sourceKind == 'pyq') {
      if (_exam == null) p.add('Choose the exam this paper was for.');
      if (int.tryParse(_year.text) == null) {
        p.add('A past-paper question needs the year.');
      }
      if (int.tryParse(_number.text) == null) {
        p.add('A past-paper question needs its question number.');
      }
      if (_answerKey.text.trim().isEmpty) {
        p.add(
          'A past-paper question needs the official answer key it was checked against.',
        );
      } else if (!https(_answerKey.text)) {
        p.add('The answer key link must start with https://.');
      }
    }
    return p;
  }

  Map<String, Object> _draft() => {
    'topicId': _topicId!,
    'stem': _stem.text.trim(),
    'imageUrl': ?_stemImage,
    if (_stemImage != null) 'imageAlt': _stemAlt.text.trim(),
    'options': [
      for (var i = 0; i < _options.length; i++)
        {
          'id': _letters[i],
          'text': _options[i].text.text.trim(),
          if (_options[i].image != null) 'imageUrl': _options[i].image!,
          if (_options[i].image != null)
            'imageAlt': _options[i].alt.text.trim(),
        },
    ],
    'correctOptionIds': [_correct],
    'explanationMarkdown': _explanation.text.trim(),
    'difficulty': _difficulty,
    'language': _language,
    'source': {
      'citation': _citation.text.trim(),
      if (_url.text.trim().isNotEmpty) 'url': _url.text.trim(),
      'kind': _sourceKind,
      if (_answerKey.text.trim().isNotEmpty)
        'answerKeySource': _answerKey.text.trim(),
    },
    if (_sourceKind == 'pyq')
      'pyq': {
        'examCode': _exam!,
        'year': ?int.tryParse(_year.text),
        'number': ?int.tryParse(_number.text),
      },
  };

  Future<void> _save({required bool submit}) async {
    final p = _check();
    setState(() => _problems = p);
    if (p.isNotEmpty || _busy) return;
    setState(() => _busy = true);
    final messenger = HmToast.of(context);
    try {
      final saved = await ref
          .read(hmApiProvider)
          .studioSaveQuestion(_draft(), id: widget.id, submit: submit);
      messenger.success(studioSavedText(saved['status']));
      widget.onDone();
    } on Object catch (e) {
      if (e is HmApiException && e.problems.isNotEmpty) {
        setState(() => _problems = e.problems);
      }
      messenger.show(deskError(e), kind: HmToastKind.error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _imageRow(
    String label,
    String purpose,
    String? url,
    TextEditingController alt,
    ValueChanged<String?> set,
    bool enabled,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 10,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            DeskButton(
              key: Key('upload-$purpose-$label'),
              label: url == null ? 'Add picture' : 'Replace picture',
              icon: Icons.image_outlined,
              primary: false,
              busy: _uploading == '$purpose$label',
              onPressed: enabled && _uploading == null
                  ? () async {
                      setState(() => _uploading = '$purpose$label');
                      final messenger = HmToast.of(context);
                      try {
                        final img = await ref
                            .read(deskImageUploaderProvider)
                            .pickAndUpload(purpose);
                        if (img != null && mounted) {
                          setState(() => set(img.url));
                        }
                      } on Object catch (e) {
                        messenger.show(
                          e is DeskUploadProblem ? e.message : deskError(e),
                          kind: HmToastKind.error,
                        );
                      } finally {
                        if (mounted) setState(() => _uploading = null);
                      }
                    }
                  : null,
            ),
            if (url != null)
              TextButton(
                onPressed: enabled ? () => setState(() => set(null)) : null,
                child: const Text('Remove'),
              ),
          ],
        ),
        if (url != null) ...[
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(HmRadius.sm),
            child: Image.network(
              url,
              height: 110,
              fit: BoxFit.contain,
              errorBuilder: (_, _, _) =>
                  const Text('Picture saved (preview unavailable).'),
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: alt,
            enabled: enabled,
            decoration: const InputDecoration(
              labelText: 'Describe the picture (for screen readers)',
              isDense: true,
            ),
            onChanged: (_) => setState(() {}),
          ),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final exams = ref.watch(deskExamsProvider).value ?? deskExams;
    if (_loading) return const DeskLoading();
    final enabled = _editable && !_busy;
    final topics = _exam == null
        ? const AsyncData<List<Map<String, dynamic>>>([])
        : ref.watch(studioTopicsProvider(_exam!));
    final topicList = topics.value ?? const <Map<String, dynamic>>[];
    final subjects = <String, String>{
      for (final t in topicList) '${t['subjectCode']}': '${t['subject']}',
    };
    final wide = MediaQuery.sizeOf(context).width >= 1100;

    final form = DeskCard(
      title: 'Question',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!_editable)
            const Padding(
              padding: EdgeInsets.only(bottom: 12),
              child: Text(
                'This item is no longer a draft, so it cannot be edited.',
                style: TextStyle(color: DeskColors.warning),
              ),
            ),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              DeskPicker<String>(
                key: const Key('studio-track'),
                label: 'Track',
                value: _exam,
                enabled: enabled,
                choices: [
                  for (final e in exams.entries) DeskChoice(e.key, e.value),
                ],
                onChanged: (v) => setState(() {
                  _exam = v;
                  _subject = null;
                  _topicId = null;
                }),
              ),
              DeskPicker<String>(
                key: const Key('studio-subject'),
                label: 'Subject',
                value: _subject,
                enabled: enabled && _exam != null,
                loading: topics.isLoading,
                emptyText: 'This track has no subjects yet.',
                choices: [
                  for (final e in subjects.entries) DeskChoice(e.key, e.value),
                ],
                onChanged: (v) => setState(() {
                  _subject = v;
                  _topicId = null;
                }),
              ),
              DeskPicker<String>(
                key: const Key('studio-topic'),
                label: 'Topic',
                width: 340,
                value: _topicId,
                enabled: enabled && _exam != null,
                loading: topics.isLoading,
                errorText: topics.hasError ? deskError(topics.error!) : null,
                emptyText: 'This track has no topics yet.',
                choices: [
                  for (final t in topicList)
                    if (_subject == null || t['subjectCode'] == _subject)
                      DeskChoice(
                        '${t['id']}',
                        '${t['name']}',
                        hint: '${t['subject']}',
                      ),
                ],
                onChanged: (v) => setState(() => _topicId = v),
              ),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            key: const Key('studio-stem'),
            controller: _stem,
            enabled: enabled,
            minLines: 2,
            maxLines: 6,
            decoration: const InputDecoration(labelText: 'Question'),
          ),
          const SizedBox(height: 8),
          _imageRow(
            'stem',
            'question',
            _stemImage,
            _stemAlt,
            (v) => _stemImage = v,
            enabled,
          ),
          const SizedBox(height: 16),
          const Text(
            'Options (mark the correct one)',
            style: TextStyle(
              color: DeskColors.text,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          RadioGroup<String>(
            groupValue: _correct,
            onChanged: (v) {
              if (enabled) setState(() => _correct = v ?? _correct);
            },
            child: Column(
              children: [
                for (var i = 0; i < _options.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Radio<String>(
                            key: Key('studio-correct-${_letters[i]}'),
                            value: _letters[i],
                          ),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              TextField(
                                key: Key('studio-option-${_letters[i]}'),
                                controller: _options[i].text,
                                enabled: enabled,
                                decoration: InputDecoration(
                                  labelText:
                                      'Option ${_letters[i].toUpperCase()}${_correct == _letters[i] ? ' (correct)' : ''}',
                                ),
                              ),
                              _imageRow(
                                _letters[i],
                                'option',
                                _options[i].image,
                                _options[i].alt,
                                (v) => _options[i].image = v,
                                enabled,
                              ),
                            ],
                          ),
                        ),
                        if (_options.length > 2)
                          IconButton(
                            tooltip:
                                'Remove option ${_letters[i].toUpperCase()}',
                            icon: const Icon(
                              Icons.remove_circle_outline_rounded,
                            ),
                            onPressed: enabled
                                ? () => setState(() {
                                    _options.removeAt(i).dispose();
                                    if (!_letters
                                        .take(_options.length)
                                        .contains(_correct)) {
                                      _correct = 'a';
                                    }
                                  })
                                : null,
                          ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          if (_options.length < 6)
            TextButton.icon(
              key: const Key('studio-add-option'),
              onPressed: enabled
                  ? () => setState(() {
                      final o = _Opt();
                      o.text.addListener(() => setState(() {}));
                      _options.add(o);
                    })
                  : null,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Add an option'),
            ),
          const SizedBox(height: 12),
          TextField(
            key: const Key('studio-explanation'),
            controller: _explanation,
            enabled: enabled,
            minLines: 3,
            maxLines: 8,
            decoration: const InputDecoration(
              labelText: 'Explanation (your own words)',
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 16,
            runSpacing: 12,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const Text('Difficulty'),
              SegmentedButton<int>(
                segments: [
                  for (var d = 1; d <= 5; d++)
                    ButtonSegment(value: d, label: Text('$d')),
                ],
                selected: {_difficulty},
                showSelectedIcon: false,
                onSelectionChanged: enabled
                    ? (s) => setState(() => _difficulty = s.first)
                    : null,
              ),
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment(value: 'en', label: Text('English')),
                  ButtonSegment(value: 'ta', label: Text('தமிழ்')),
                ],
                selected: {_language},
                showSelectedIcon: false,
                onSelectionChanged: enabled
                    ? (s) => setState(() => _language = s.first)
                    : null,
              ),
            ],
          ),
          const SizedBox(height: 18),
          const Text(
            'Source (required)',
            style: TextStyle(
              color: DeskColors.text,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              DeskSelect<String>(
                key: const Key('studio-source-kind'),
                label: 'Kind',
                value: _sourceKind,
                options: _sourceKinds,
                allLabel: 'Choose',
                width: 240,
                onChanged: (v) =>
                    setState(() => _sourceKind = v ?? _sourceKind),
              ),
              if (_sourceKind == 'pyq') ...[
                SizedBox(
                  width: 120,
                  child: TextField(
                    key: const Key('studio-year'),
                    controller: _year,
                    enabled: enabled,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Year'),
                  ),
                ),
                SizedBox(
                  width: 150,
                  child: TextField(
                    key: const Key('studio-number'),
                    controller: _number,
                    enabled: enabled,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Question no.',
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            key: const Key('studio-citation'),
            controller: _citation,
            enabled: enabled,
            decoration: const InputDecoration(
              labelText: 'Source title',
              hintText: 'TN Class 11 History, Term 2, page 45',
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            key: const Key('studio-url'),
            controller: _url,
            enabled: enabled,
            decoration: const InputDecoration(
              labelText: 'Source link (https://)',
            ),
          ),
          if (_sourceKind == 'pyq') ...[
            const SizedBox(height: 12),
            TextField(
              key: const Key('studio-answer-key'),
              controller: _answerKey,
              enabled: enabled,
              decoration: const InputDecoration(
                labelText: 'Official answer key link (https://)',
              ),
            ),
          ],
          if (_problems.isNotEmpty) ...[
            const SizedBox(height: 14),
            Container(
              key: const Key('studio-problems'),
              width: double.infinity,
              padding: const EdgeInsets.all(HmSpace.lg),
              decoration: BoxDecoration(
                color: DeskColors.danger.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(HmRadius.md),
                border: Border.all(color: DeskColors.danger),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final p in _problems)
                    Text(
                      '• $p',
                      style: const TextStyle(color: DeskColors.danger),
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );

    final preview = DeskCard(
      title: 'Learner view',
      subtitle: 'How it looks on a phone once it is live',
      child: Center(
        child: Container(
          key: const Key('studio-preview'),
          constraints: const BoxConstraints(maxWidth: 360),
          padding: const EdgeInsets.all(HmSpace.lg),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(HmRadius.xl),
            border: Border.all(color: const Color(0xFF0E0C09), width: 7),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _stem.text.isEmpty ? 'Your question appears here.' : _stem.text,
                style: const TextStyle(
                  color: Color(0xFF2B2418),
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                ),
              ),
              if (_stemImage != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Image.network(
                    _stemImage!,
                    semanticLabel: _stemAlt.text,
                    errorBuilder: (_, _, _) => const SizedBox.shrink(),
                  ),
                ),
              const SizedBox(height: 10),
              for (var i = 0; i < _options.length; i++)
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(HmSpace.md),
                  decoration: BoxDecoration(
                    color: _correct == _letters[i]
                        ? const Color(0xFFD9F5E6)
                        : const Color(0xFFF8F1E4),
                    borderRadius: BorderRadius.circular(HmRadius.md),
                    border: Border.all(
                      color: _correct == _letters[i]
                          ? DeskColors.success
                          : const Color(0xFFE0D6C4),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${_letters[i].toUpperCase()})  ${_options[i].text.text}',
                        style: const TextStyle(color: Color(0xFF2B2418)),
                      ),
                      if (_options[i].image != null)
                        Image.network(
                          _options[i].image!,
                          height: 70,
                          semanticLabel: _options[i].alt.text,
                          errorBuilder: (_, _, _) => const SizedBox.shrink(),
                        ),
                    ],
                  ),
                ),
              if (_explanation.text.isNotEmpty)
                Text(
                  _explanation.text,
                  style: const TextStyle(color: Color(0xFF5A4F3E)),
                ),
              if (_citation.text.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    'Source: ${_citation.text}',
                    style: const TextStyle(
                      color: Color(0xFF7A6E58),
                      fontSize: 12,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: EdgeInsets.fromLTRB(
              wide ? 28 : 14,
              16,
              wide ? 28 : 14,
              24,
            ),
            children: [
              Row(
                children: [
                  TextButton.icon(
                    key: const Key('studio-back'),
                    onPressed: widget.onDone,
                    icon: const Icon(Icons.arrow_back_rounded),
                    label: const Text('Back to Studio'),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      widget.id == null ? 'New question' : 'Edit question',
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: DeskColors.text,
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (wide)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 3, child: form),
                    const SizedBox(width: 20),
                    Expanded(flex: 2, child: preview),
                  ],
                )
              else ...[
                form,
                const SizedBox(height: 16),
                preview,
              ],
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          decoration: const BoxDecoration(
            color: DeskColors.bg,
            border: Border(top: BorderSide(color: DeskColors.border)),
          ),
          child: SafeArea(
            top: false,
            child: Wrap(
              alignment: WrapAlignment.end,
              spacing: 12,
              runSpacing: 8,
              children: [
                DeskButton(
                  key: const Key('studio-save'),
                  label: 'Save draft',
                  primary: false,
                  onPressed: _editable && !_busy
                      ? () => _save(submit: false)
                      : null,
                ),
                DeskButton(
                  key: const Key('studio-submit'),
                  label: 'Publish',
                  busy: _busy,
                  onPressed: _editable ? () => _save(submit: true) : null,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
