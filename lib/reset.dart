import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'common.dart';
import 'goal_actions.dart';
import 'planner.dart';
import 'store.dart';
import 'theme.dart';

/// Reset toolkit: practical, optional tools for a fresh start. Everything is
/// saved only on this device (keys start with cq_ so they travel in the export).

const _scrollIdeas = <String, List<String>>{
  'Anxious': [
    'Breathe out slowly for two minutes',
    'Brain-dump what is on your mind onto paper',
    'Walk around the block',
    'Write tomorrow\'s top three tasks',
    'Hot shower, then dim the lights',
    'Stretch for ten minutes',
    'Name five things you can see and hear',
    'Text someone you trust',
  ],
  'Bored': [
    'Do a crossword or sudoku',
    'Learn five words in a language you want',
    'Play one album start to finish',
    'Draw or doodle something',
    'Cook something new',
    'Play a board game or cards',
    'Read ten pages of a real book',
    'Watch the lecture you saved',
  ],
  'Tired': [
    'Get into bed thirty minutes earlier',
    'Drink a full glass of water',
    'Charge your phone outside the bedroom',
    'Prep tomorrow\'s lunch',
    'Pack your bag for tomorrow',
    'Slow, easy stretching',
    'Take a short nap if it is still afternoon',
    'Write three lines about your day',
  ],
  'Lonely': [
    'Text a friend you miss',
    'Write someone a thank-you note',
    'Call a family member',
    'Ask someone to take a walk',
    'Plan a weekend meet-up',
    'Go somewhere with people around, like a cafe or library',
    'Send a kind message to someone who helped you',
    'Join a class or group on something you like',
  ],
  'Want to grow': [
    'Write down the idea you keep putting off',
    'Re-read your goals',
    'Write a letter to yourself a year from now',
    'Check this month\'s spending',
    'Cancel one subscription you do not use',
    'Plan your weekend',
    'Spend 20 focused minutes on one skill',
    'Review what you want from this year',
  ],
  'Restless': [
    'Do ten push-ups or squats',
    'Walk after dinner',
    'Tidy for ten minutes on a timer',
    'Dance to one song',
    'Water your plants',
    'Go outside and look at the sky',
    'Do a short bodyweight workout',
    'Try the one-minute Calm timer',
  ],
  'Cluttered': [
    'Clear your desk',
    'Wipe the kitchen counter',
    'Empty one drawer',
    'Delete 50 old photos',
    'Unsubscribe from five emails',
    'Take out the trash',
    'Put away what is lying around',
    'Sort one bag or box and let go of what you do not use',
  ],
};

const _lifeCheck = <(String, String)>[
  ('Digital access', 'If you lost your phone or got locked out tomorrow, could you get back in? Password manager, recovery methods, and a trusted person who knows how to reach what matters.'),
  ('Beneficiaries', 'When did you last check who is named on your retirement accounts and insurance? Update anything out of date.'),
  ('Health checklist', 'Routine check-up, dental, eye exam and screenings that fit your age. Do not wait for something to feel wrong.'),
  ('Support circle', 'If you needed a ride or a couch for a rough week, who would you call? Are you showing up for them too?'),
  ('Real monthly number', 'Look at three months of spending, including subscriptions and irregular bills. What does it really cost to run your life?'),
  ('Expensive essentials', 'Name three big things that may need fixing or replacing in the next year or two, and set a little aside.'),
  ('Close friendships', 'Which feel mutual and supportive? Who respects your boundaries? Who do you want to make more time for?'),
  ('"Temporary" things', 'Is something you said you would put up with for a few months still going? One realistic step to change it?'),
  ('Life admin', 'Could you quickly find your insurance details, key contacts, account info and bill dates? Build one simple, secure place.'),
  ('Growth check', 'Think back to this time last year. What got easier? What did you learn? What will you no longer tolerate?'),
];

const _yearQs = <String>[
  'What did I keep saying yes to that I wish I had refused?',
  'Which habit quietly cost me the most?',
  'What am I pretending not to know?',
  'Whose approval am I still living for?',
  'What would I start if nobody were watching?',
  'What does one ordinary good day look like?',
  'What must I stop doing?',
  'Who do I want to be by next year?',
  'What did I learn that I want to keep?',
];

List<String> _list(Store p, String key) {
  try {
    return (jsonDecode(p.getString(key) ?? '[]') as List).map((e) => e.toString()).toList();
  } catch (_) {
    return [];
  }
}

Future<void> _saveList(Store p, String key, List<String> v) => p.setString(key, jsonEncode(v));

class ResetPage extends StatefulWidget {
  final Store prefs;
  const ResetPage({super.key, required this.prefs});
  @override
  State<ResetPage> createState() => _ResetPageState();
}

class _ResetPageState extends State<ResetPage> {
  String need = 'Anxious';
  String? pick;
  final _rng = Random();
  final _loopC = TextEditingController();
  final _stopC = TextEditingController();
  final _actC = TextEditingController();
  final _forC = TextEditingController();

  Store get p => widget.prefs;

  Set<int> get _checked => _list(p, 'cq_lifecheck').map((e) => int.tryParse(e) ?? -1).toSet();

  Future<void> _toggle(int i) async {
    final s = _checked;
    s.contains(i) ? s.remove(i) : s.add(i);
    await _saveList(p, 'cq_lifecheck', [for (final x in s) '$x']);
    setState(() {});
  }

  Widget _card(String title, String sub, List<Widget> kids) => Card(
        elevation: 0,
        color: cardBg(context),
        margin: const EdgeInsets.only(bottom: 12),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
            if (sub.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 4, bottom: 6), child: Text(sub, style: const TextStyle(fontSize: 13))),
            ...kids,
          ]),
        ),
      );

  Widget _listEditor(String key, TextEditingController c, String hint) {
    final items = _list(p, key);
    return Column(children: [
      for (var i = 0; i < items.length; i++)
        ListTile(
          dense: true,
          contentPadding: EdgeInsets.zero,
          title: Text(items[i]),
          trailing: IconButton(
            tooltip: 'Remove',
            icon: const Icon(Icons.check),
            onPressed: () async {
              items.removeAt(i);
              await _saveList(p, key, items);
              setState(() {});
            },
          ),
        ),
      Row(children: [
        Expanded(child: TextField(controller: c, decoration: InputDecoration(hintText: hint), textCapitalization: TextCapitalization.sentences)),
        IconButton(
          tooltip: 'Add',
          icon: const Icon(Icons.add_circle_outline),
          onPressed: () async {
            final t = c.text.trim();
            if (t.isEmpty) return;
            items.add(t);
            await _saveList(p, key, items);
            c.clear();
            setState(() {});
          },
        ),
      ]),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final ideas = _scrollIdeas[need]!;
    final done = _checked;
    return Scaffold(
      appBar: AppBar(title: const Text('Reset toolkit')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        const Text('Small, practical tools for a fresh start, any day of the year. All optional. Nothing here leaves your device.'),
        const SizedBox(height: 12),
        _card('Instead of scrolling', 'Pick how you feel, then do one thing for ten minutes. Then decide if you still want the phone.', [
          Wrap(spacing: 6, children: [
            for (final n in _scrollIdeas.keys)
              ChoiceChip(label: Text(n), selected: need == n, onSelected: (_) => setState(() { need = n; pick = null; })),
          ]),
          const SizedBox(height: 8),
          for (final i in ideas)
            ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.chevron_right, size: 18),
              title: Text(i),
              trailing: IconButton(tooltip: 'Add to my goals', icon: const Icon(Icons.add_circle_outline), onPressed: () => addToGoalsSheet(context, p, i)),
            ),
          Align(
            alignment: Alignment.centerLeft,
            child: FilledButton.tonalIcon(
              icon: const Icon(Icons.shuffle),
              label: const Text('Pick one for me'),
              onPressed: () => setState(() => pick = ideas[_rng.nextInt(ideas.length)]),
            ),
          ),
          if (pick != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text('Try: $pick', style: const TextStyle(fontWeight: FontWeight.w700))),
        ]),
        _card('Close your open loops', 'The small unfinished things taking space in your head. Write each one, then tick it off when it is done, scheduled or let go.', [_listEditor('cq_reset_loops', _loopC, 'Message to answer, form to fill in...')]),
        _card('My stop-doing list', 'Knowing what to remove often works better than adding more. What will you stop carrying into the next season?', [_listEditor('cq_reset_stop', _stopC, 'A habit, task or commitment to drop...')]),
        _card('Ten-part life check', 'You do not have to fix all ten today. Tick what you have handled, then take one small step on the next one.', [
          for (var i = 0; i < _lifeCheck.length; i++)
            CheckboxListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              value: done.contains(i),
              onChanged: (_) => _toggle(i),
              title: Text(_lifeCheck[i].$1, style: const TextStyle(fontWeight: FontWeight.w600)),
              subtitle: Text(_lifeCheck[i].$2, style: const TextStyle(fontSize: 12)),
            ),
          Builder(builder: (_) {
            final next = [for (var i = 0; i < _lifeCheck.length; i++) if (!done.contains(i)) i];
            if (next.isEmpty) return const Text('All ten ticked. Nice. Check again in a few months.', style: TextStyle(fontStyle: FontStyle.italic));
            final n = next.first;
            return Align(
              alignment: Alignment.centerLeft,
              child: OutlinedButton.icon(
                icon: const Icon(Icons.add_circle_outline),
                label: Text('Add a step: ${_lifeCheck[n].$1}'),
                onPressed: () => addToGoalsSheet(context, p, 'Life check: ${_lifeCheck[n].$1}', note: _lifeCheck[n].$2),
              ),
            );
          }),
          const SizedBox(height: 4),
          const Text('General reminders only, not financial, legal or medical advice.', style: TextStyle(fontSize: 11, color: Colors.grey)),
        ]),
        _card('Try a small experiment', 'You do not find what you want by thinking harder. You find it by trying small things.', [
          const Text('1. Make a curiosity list: topics, skills or paths you are even a little curious about.\n2. Circle the one you cannot stop thinking about.\n3. Turn it into one line below.\n4. When it ends, ask: what worked, what did not, what do I want to try next?\n5. Go deeper, or pivot and test the next one. Switching is not failing.', style: TextStyle(fontSize: 13)),
          const SizedBox(height: 8),
          Row(children: [
            Expanded(flex: 3, child: TextField(controller: _actC, decoration: const InputDecoration(labelText: 'I will...', hintText: 'journal every morning'))),
            const SizedBox(width: 8),
            Expanded(flex: 2, child: TextField(controller: _forC, decoration: const InputDecoration(labelText: 'for...', hintText: '5 days'))),
          ]),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: FilledButton(
              onPressed: () async {
                final a = _actC.text.trim();
                if (a.isEmpty) return;
                final f = _forC.text.trim();
                final days = int.tryParse(RegExp(r'\d+').firstMatch(f)?.group(0) ?? '') ?? 7;
                final mult = f.toLowerCase().contains('week') ? 7 : f.toLowerCase().contains('month') ? 30 : 1;
                await addGoal(p, title: 'Experiment: $a', note: 'I will $a${f.isEmpty ? '' : ' for $f'}.', imp: 5, days: (days * mult).clamp(1, 120));
                _actC.clear();
                _forC.clear();
                if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Added to your goals.')));
              },
              child: const Text('Start it'),
            ),
          ),
        ]),
        _card('Nine questions for the year', 'Take about 15 minutes. Answer slowly and honestly, on paper or in your journal. Reflecting on what you learned helps it stick.', [
          for (final q in _yearQs) Padding(padding: const EdgeInsets.symmetric(vertical: 3), child: Text('• $q')),
        ]),
        _card('A hard-reset day', 'When life feels scattered, a single day can reset the basics.', [
          const Text('Morning: what have I learned to put up with? If nothing changes, what does an average day look like in five years? What do I want in three years, and what is one thing that person does this week?\n\nDaytime: now and then ask, what am I avoiding? Am I doing this for me, or for someone else\'s approval?\n\nEvening: why was I really stuck? Write "I refuse to become..." and "I am building toward...". Then pick three actions for tomorrow and block time for them.', style: TextStyle(fontSize: 13)),
        ]),
        const SizedBox(height: 4),
        const Text('Ideas here come from common self-improvement and habit research, reworded. They are not therapy or medical advice. If you feel low or overwhelmed for weeks, please talk with someone you trust or a professional.', style: TextStyle(fontSize: 12, fontStyle: FontStyle.italic, color: Colors.grey)),
      ]),
    );
  }
}
