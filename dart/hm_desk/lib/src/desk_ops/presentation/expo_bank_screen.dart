import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';

import '../../home/presentation/desk_ui.dart';

/// `GET /v1/desk/expo/questions` for one set (null = every set).
final expoBankProvider = FutureProvider.autoDispose
    .family<Map<String, dynamic>, String?>(
      (ref, setName) =>
          ref.watch(hmApiProvider).listExpoQuestions(setName: setName),
    );

/// Saves one question (`POST /v1/desk/expo/questions`); tests replace it.
final expoQuestionSaverProvider =
    Provider<Future<Map<String, dynamic>> Function(Map<String, Object?>)>(
      (ref) => ref.watch(hmApiProvider).saveExpoQuestion,
    );

const _general = 'expo-challenge-1';
const _letters = ['A', 'B', 'C', 'D'];

/// Expo Challenge question bank (release 2.1, CLAUDE.md 10a item 5). Every question lives in the database and is
/// edited here: text, picture with its description, options, the right answer, the explanation and whether it is
/// drawn. A set named `expo-challenge-<exam code>` is drawn for learners of that exam once it has 10 active questions.
class ExpoBankScreen extends ConsumerStatefulWidget {
  const ExpoBankScreen({super.key});

  @override
  ConsumerState<ExpoBankScreen> createState() => _ExpoBankScreenState();
}

class _ExpoBankScreenState extends ConsumerState<ExpoBankScreen> {
  String? _selected;

  Future<void> _edit([Map<String, dynamic>? q]) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => ExpoQuestionEditor(question: q),
      ),
    );
    if (saved == true) ref.invalidate(expoBankProvider);
  }

  @override
  Widget build(BuildContext context) {
    final selected = _selected;
    final bank = ref.watch(expoBankProvider(selected));
    final data = bank.value ?? const <String, dynamic>{};
    final sets = [
      for (final s in (data['sets'] as List? ?? const []))
        if (s is Map)
          (name: '${s['setName']}', active: s['active'] as int? ?? 0),
    ];
    final items = [
      for (final i in (data['items'] as List? ?? const []))
        if (i is Map<String, dynamic>) i,
    ];
    return DeskPage(
      title: 'Challenge questions',
      subtitle:
          'The Expo Challenge draws 10 active questions. A set for one exam is used once it has 10 active '
          'questions; otherwise the general set is used.',
      pic: HmPic.expoStall,
      onRefresh: () async => ref.invalidate(expoBankProvider),
      actions: [
        DeskButton(
          key: const Key('expo-bank-add'),
          label: 'Add a question',
          icon: Icons.add_rounded,
          onPressed: _edit,
        ),
      ],
      stats: [
        for (final s in sets)
          DeskStat(
            label: s.name,
            value: '${s.active}',
            icon: Icons.quiz_outlined,
            sub: s.active >= 10
                ? 'Active, ready'
                : 'Needs ${10 - s.active} more',
            subColor: s.active >= 10 ? DeskColors.success : null,
          ),
      ],
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ChoiceChip(
              label: const Text('All sets'),
              selected: selected == null,
              onSelected: (_) => setState(() => _selected = null),
            ),
            for (final s in sets)
              ChoiceChip(
                label: Text(s.name),
                selected: selected == s.name,
                onSelected: (_) => setState(() => _selected = s.name),
              ),
          ],
        ),
        const SizedBox(height: 16),
        ...bank.when(
          loading: () => [const HmLoadingView(label: 'Loading questions')],
          error: (e, _) => [
            HmErrorView(
              message: e is HmApiException
                  ? e.message
                  : 'Could not load the questions.',
              onRetry: () => ref.invalidate(expoBankProvider),
            ),
          ],
          data: (_) => items.isEmpty
              ? [
                  const DeskCard(
                    child: Text(
                      'No questions in this set yet. Add the first one.',
                    ),
                  ),
                ]
              : [
                  for (final q in items) ...[
                    DeskCard(
                      key: Key('expo-bank-${q['id']}'),
                      title: '${q['stem']}',
                      subtitle:
                          '${q['setName']} · answer ${q['correctOptionId']}'
                          '${q['imageUrl'] != null ? ' · has a picture' : ''}',
                      trailing: Chip(
                        label: Text(q['active'] == true ? 'Active' : 'Off'),
                      ),
                      onTap: () => _edit(q),
                      child: const SizedBox.shrink(),
                    ),
                    const SizedBox(height: 8),
                  ],
                ],
        ),
      ],
    );
  }
}

/// Create or edit one question. Saving publishes it when active (staff are the reviewers for this stall set).
class ExpoQuestionEditor extends ConsumerStatefulWidget {
  const ExpoQuestionEditor({super.key, this.question});

  final Map<String, dynamic>? question;

  @override
  ConsumerState<ExpoQuestionEditor> createState() => _ExpoQuestionEditorState();
}

class _ExpoQuestionEditorState extends ConsumerState<ExpoQuestionEditor> {
  late final TextEditingController _set;
  late final TextEditingController _stem;
  late final TextEditingController _image;
  late final TextEditingController _alt;
  late final TextEditingController _explanation;
  late final List<TextEditingController> _optText;
  late final List<TextEditingController> _optImage;
  late final List<TextEditingController> _optAlt;
  late String _correct;
  late bool _active;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final q = widget.question ?? const <String, dynamic>{};
    final opts = [
      for (final o in (q['options'] as List? ?? const []))
        if (o is Map) o,
    ];
    Map<dynamic, dynamic> opt(int i) =>
        i < opts.length ? opts[i] : const <String, dynamic>{};
    TextEditingController c(Object? v) =>
        TextEditingController(text: v == null ? '' : '$v');
    _set = c(q['setName'] ?? _general);
    _stem = c(q['stem']);
    _image = c(q['imageUrl']);
    _alt = c(q['imageAlt']);
    _explanation = c(q['explanation']);
    _optText = [for (var i = 0; i < 4; i++) c(opt(i)['text'])];
    _optImage = [for (var i = 0; i < 4; i++) c(opt(i)['imageUrl'])];
    _optAlt = [for (var i = 0; i < 4; i++) c(opt(i)['imageAlt'])];
    _correct = '${q['correctOptionId'] ?? 'A'}';
    _active = q['active'] != false;
  }

  @override
  void dispose() {
    for (final c in [
      _set,
      _stem,
      _image,
      _alt,
      _explanation,
      ..._optText,
      ..._optImage,
      ..._optAlt,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Map<String, Object?> _body() {
    String? v(TextEditingController c) =>
        c.text.trim().isEmpty ? null : c.text.trim();
    return {
      'id': ?widget.question?['id'],
      'setName': _set.text.trim(),
      'stem': _stem.text.trim(),
      'imageUrl': ?v(_image),
      'imageAlt': ?v(_alt),
      'options': [
        for (var i = 0; i < 4; i++)
          if (v(_optText[i]) != null || v(_optImage[i]) != null)
            {
              'id': _letters[i],
              'text': _optText[i].text.trim(),
              'imageUrl': ?v(_optImage[i]),
              'imageAlt': ?v(_optAlt[i]),
            },
      ],
      'correctOptionId': _correct,
      'explanation': _explanation.text.trim(),
      'active': _active,
    };
  }

  Future<void> _save() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(expoQuestionSaverProvider)(_body());
      if (mounted) Navigator.of(context).pop(true);
    } on HmApiException catch (e) {
      setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _field(
    String key,
    TextEditingController c,
    String label, {
    String? helper,
    int lines = 1,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: TextField(
      key: Key(key),
      controller: c,
      minLines: lines,
      maxLines: lines == 1 ? 1 : lines + 3,
      decoration: InputDecoration(
        labelText: label,
        helperText: helper,
        border: const OutlineInputBorder(),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.question == null ? 'New question' : 'Edit question'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(HmSpace.xl),
        children: [
          _field(
            'expo-q-set',
            _set,
            'Set',
            helper:
                '$_general is the general set; expo-challenge-<exam code> (for example expo-challenge-ssc-cgl) is for one exam.',
          ),
          _field('expo-q-stem', _stem, 'Question', lines: 2),
          _field(
            'expo-q-image',
            _image,
            'Picture link (optional)',
            helper: 'An https link to the uploaded picture or diagram.',
          ),
          _field(
            'expo-q-alt',
            _alt,
            'What the picture shows',
            helper:
                'Needed with a picture: read aloud and shown when it cannot load.',
          ),
          Text('Options', style: text.titleMedium),
          const SizedBox(height: 8),
          for (var i = 0; i < 4; i++) ...[
            _field('expo-q-opt-$i', _optText[i], 'Option ${_letters[i]}'),
            _field(
              'expo-q-opt-img-$i',
              _optImage[i],
              'Option ${_letters[i]} picture link (optional)',
            ),
            if (_optImage[i].text.isNotEmpty)
              _field(
                'expo-q-opt-alt-$i',
                _optAlt[i],
                'What option ${_letters[i]} picture shows',
              ),
          ],
          Text('Right answer', style: text.titleMedium),
          const SizedBox(height: 8),
          SegmentedButton<String>(
            key: const Key('expo-q-correct'),
            segments: [
              for (final l in _letters) ButtonSegment(value: l, label: Text(l)),
            ],
            selected: {_correct},
            onSelectionChanged: (v) => setState(() => _correct = v.first),
          ),
          const SizedBox(height: 16),
          _field(
            'expo-q-explanation',
            _explanation,
            'Explanation shown after the challenge',
            lines: 2,
          ),
          SwitchListTile(
            key: const Key('expo-q-active'),
            contentPadding: EdgeInsets.zero,
            title: const Text('Active'),
            subtitle: const Text('Only active questions are drawn.'),
            value: _active,
            onChanged: (v) => setState(() => _active = v),
          ),
          if (_error != null) ...[
            const SizedBox(height: 8),
            Text(
              _error!,
              key: const Key('expo-q-error'),
              style: text.bodyLarge?.copyWith(
                color: Theme.of(context).colorScheme.error,
              ),
            ),
          ],
          const SizedBox(height: 16),
          DeskButton(
            key: const Key('expo-q-save'),
            label: 'Save',
            busy: _busy,
            onPressed: _busy ? null : _save,
          ),
        ],
      ),
    );
  }
}
