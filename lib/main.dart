// lib/main.dart
import 'package:flutter/material.dart';

void main() => runApp(const MyApp());

/// --- APP ROOT ----------------------------------------------------------------

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF4C8BF5),
      brightness: Brightness.dark,
    );
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: colorScheme,
        scaffoldBackgroundColor: const Color(0xFF0B0B0F),
        cardColor: const Color(0xFF17171C),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          foregroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
        ),
        checkboxTheme: const CheckboxThemeData(
          side: BorderSide(color: Colors.white24),
        ),
        textTheme: const TextTheme(
          titleLarge: TextStyle(fontSize: 34, fontWeight: FontWeight.w700),
          titleMedium: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
          labelSmall: TextStyle(color: Colors.white54),
        ),
      ),
      home: OnboardingFlow(model: OnboardingModel()),
    );
  }
}

/// --- STATE MODEL -------------------------------------------------------------

class OnboardingModel {
  // Step 1 – Diet & Lifestyle
  final Set<DietType> diets = {};
  final Set<ReligiousDiet> religious = {};

  // Step 2 – Health & Allergies
  final Set<DigestiveCondition> digestive = {};
  final Set<Allergy> allergies = {};
  final Set<OtherCondition> others = {};

  // Step 3 – Profile
  String name = '';
  final Set<Goal> goals = {};
}

/// --- ENUMS -------------------------------------------------------------------

enum DietType { everything, flexitarian, pescatarian, vegan, vegetarian }
enum ReligiousDiet { halal, kosher }
enum DigestiveCondition { lactose, glutenFree, acidReflux, ibs }
enum Allergy { eggs, peanuts, fish, shellfish, soy, sesame, other }
enum OtherCondition { diabetes, highBp, highCholesterol, kidney }
enum Goal { loseWeight, gainWeight, buildMuscle, gutHealth, pregnancy, child, eatHealthier }

/// --- ONBOARDING PAGES --------------------------------------------------------

class OnboardingFlow extends StatefulWidget {
  const OnboardingFlow({super.key, required this.model});
  final OnboardingModel model;

  @override
  State<OnboardingFlow> createState() => _OnboardingFlowState();
}

class _OnboardingFlowState extends State<OnboardingFlow> {
  final PageController _controller = PageController();

  int _page = 0;

  void _next() {
    if (_page < 2) {
      _controller.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
    } else {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => HomeShell(model: widget.model)),
      );
    }
  }

  void _back() {
    if (_page > 0) {
      _controller.previousPage(duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
    }
  }

  void _notify() {
    setState(() {});
  }

  bool get _canContinue {
    if (_page == 0) {
      return widget.model.diets.isNotEmpty || widget.model.religious.isNotEmpty;
    } else if (_page == 1) {
      return widget.model.digestive.isNotEmpty ||
          widget.model.allergies.isNotEmpty ||
          widget.model.others.isNotEmpty;
    } else if (_page == 2) {
      return widget.model.name.trim().isNotEmpty || widget.model.goals.isNotEmpty;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PageView(
        controller: _controller,
        physics: const ClampingScrollPhysics(),
        onPageChanged: (i) => setState(() => _page = i),
        children: [
          StepDietPage(model: widget.model, onChanged: _notify),
          StepHealthPage(model: widget.model, onChanged: _notify),
          StepProfilePage(model: widget.model, onChanged: _notify),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: Row(
          children: [
            if (_page > 0)
              Expanded(
                child: OutlinedButton(
                  onPressed: _back,
                  child: const Text('Back'),
                ),
              ),
            if (_page > 0) const SizedBox(width: 12),
            Expanded(
              child: FilledButton(
                onPressed: _canContinue ? _next : null,
                child: Text(_page < 2 ? 'Continue' : 'Finish'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// STEP 1 – DIET
class StepDietPage extends StatelessWidget {
  const StepDietPage({super.key, required this.model, required this.onChanged});
  final OnboardingModel model;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    return _LargeTitleScroll(
      title: 'How Do You Eat?',
      children: [
        const _SmallHeader('Diet & Lifestyle Preferences'),
        SectionCard(
          children: [
            CheckboxTile(
              emoji: '🍽️',
              title: 'I eat everything',
              checked: model.diets.contains(DietType.everything),
              onChanged: (v) => _toggle(model.diets, DietType.everything, v),
            ),
            CheckboxTile(
              emoji: '🥗',
              title: 'Mostly Plant (Flexitarian)',
              checked: model.diets.contains(DietType.flexitarian),
              onChanged: (v) => _toggle(model.diets, DietType.flexitarian, v),
            ),
            CheckboxTile(
              emoji: '🐟',
              title: 'No meat, fish OK (Pescatarian)',
              checked: model.diets.contains(DietType.pescatarian),
              onChanged: (v) => _toggle(model.diets, DietType.pescatarian, v),
            ),
            CheckboxTile(
              emoji: '🌱',
              title: 'No animal products (Vegan)',
              checked: model.diets.contains(DietType.vegan),
              onChanged: (v) => _toggle(model.diets, DietType.vegan, v),
            ),
            CheckboxTile(
              emoji: '🥦',
              title: 'No meat, fish, or poultry (Vegetarian)',
              checked: model.diets.contains(DietType.vegetarian),
              onChanged: (v) => _toggle(model.diets, DietType.vegetarian, v),
            ),
          ],
        ),
        const _HelperText('Choose ALL that apply.'),
        const SizedBox(height: 8),
        SectionCard(
          children: [
            CheckboxTile(
              emoji: '☪️',
              title: 'Halal',
              checked: model.religious.contains(ReligiousDiet.halal),
              onChanged: (v) => _toggle(model.religious, ReligiousDiet.halal, v),
            ),
            CheckboxTile(
              emoji: '✡️',
              title: 'Kosher',
              checked: model.religious.contains(ReligiousDiet.kosher),
              onChanged: (v) => _toggle(model.religious, ReligiousDiet.kosher, v),
            ),
          ],
        ),
        const _HelperText('Choose ALL that apply.'),
        const SizedBox(height: 24),
      ],
    );
  }

  void _toggle<T>(Set<T> set, T value, bool v) {
    if (v) {
      set.add(value);
    } else {
      set.remove(value);
    }
    onChanged();
  }
}

/// STEP 2 – HEALTH
class StepHealthPage extends StatelessWidget {
  const StepHealthPage({super.key, required this.model, required this.onChanged});
  final OnboardingModel model;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    return _LargeTitleScroll(
      title: 'Any Health\nConsiderations?',
      children: [
        const _SmallHeader('DIGESTIVE CONDITIONS'),
        SectionCard(
          children: [
            CheckboxTile(
              emoji: '🥛',
              title: 'Lactose Intolerance',
              checked: model.digestive.contains(DigestiveCondition.lactose),
              onChanged: (v) => _toggle(model.digestive, DigestiveCondition.lactose, v),
            ),
            CheckboxTile(
              emoji: '🍞',
              title: 'Gluten-Free',
              checked: model.digestive.contains(DigestiveCondition.glutenFree),
              onChanged: (v) => _toggle(model.digestive, DigestiveCondition.glutenFree, v),
            ),
            CheckboxTile(
              emoji: '🔥',
              title: 'Acid Reflux',
              checked: model.digestive.contains(DigestiveCondition.acidReflux),
              onChanged: (v) => _toggle(model.digestive, DigestiveCondition.acidReflux, v),
            ),
            CheckboxTile(
              emoji: '🌀',
              title: 'Digestive Sensitivity (IBS/IBD)',
              checked: model.digestive.contains(DigestiveCondition.ibs),
              onChanged: (v) => _toggle(model.digestive, DigestiveCondition.ibs, v),
            ),
          ],
        ),
        const SizedBox(height: 12),
        const _SmallHeader('ALLERGIES & FOOD TO AVOID'),
        SectionCard(
          children: [
            CheckboxTile(
              emoji: '🥚',
              title: 'Eggs',
              checked: model.allergies.contains(Allergy.eggs),
              onChanged: (v) => _toggle(model.allergies, Allergy.eggs, v),
            ),
            CheckboxTile(
              emoji: '🥜',
              title: 'Peanuts',
              checked: model.allergies.contains(Allergy.peanuts),
              onChanged: (v) => _toggle(model.allergies, Allergy.peanuts, v),
            ),
            CheckboxTile(
              emoji: '🐟',
              title: 'Fish',
              checked: model.allergies.contains(Allergy.fish),
              onChanged: (v) => _toggle(model.allergies, Allergy.fish, v),
            ),
            CheckboxTile(
              emoji: '🦐',
              title: 'Shellfish',
              checked: model.allergies.contains(Allergy.shellfish),
              onChanged: (v) => _toggle(model.allergies, Allergy.shellfish, v),
            ),
            CheckboxTile(
              emoji: '🌿',
              title: 'Soy',
              checked: model.allergies.contains(Allergy.soy),
              onChanged: (v) => _toggle(model.allergies, Allergy.soy, v),
            ),
            CheckboxTile(
              emoji: '🌱',
              title: 'Sesame',
              checked: model.allergies.contains(Allergy.sesame),
              onChanged: (v) => _toggle(model.allergies, Allergy.sesame, v),
            ),
            CheckboxTile(
              emoji: '❓',
              title: 'Other',
              checked: model.allergies.contains(Allergy.other),
              onChanged: (v) => _toggle(model.allergies, Allergy.other, v),
            ),
          ],
        ),
        const SizedBox(height: 12),
        const _SmallHeader('OTHER CONDITIONS'),
        SectionCard(
          children: [
            CheckboxTile(
              emoji: '💉',
              title: 'Diabetes',
              checked: model.others.contains(OtherCondition.diabetes),
              onChanged: (v) => _toggle(model.others, OtherCondition.diabetes, v),
            ),
            CheckboxTile(
              emoji: '❤️',
              title: 'High Blood Pressure',
              checked: model.others.contains(OtherCondition.highBp),
              onChanged: (v) => _toggle(model.others, OtherCondition.highBp, v),
            ),
            CheckboxTile(
              emoji: '🩺',
              title: 'High Cholesterol',
              checked: model.others.contains(OtherCondition.highCholesterol),
              onChanged: (v) => _toggle(model.others, OtherCondition.highCholesterol, v),
            ),
            CheckboxTile(
              emoji: '💧',
              title: 'Kidney Diseases',
              checked: model.others.contains(OtherCondition.kidney),
              onChanged: (v) => _toggle(model.others, OtherCondition.kidney, v),
            ),
          ],
        ),
        const _HelperText('Choose ALL that apply (or None).'),
        const SizedBox(height: 24),
      ],
    );
  }

  void _toggle<T>(Set<T> set, T value, bool v) {
    if (v) set.add(value); else set.remove(value);
    onChanged();
  }
}

/// STEP 3 – PROFILE
class StepProfilePage extends StatefulWidget {
  const StepProfilePage({super.key, required this.model, required this.onChanged});
  final OnboardingModel model;
  final VoidCallback onChanged;

  @override
  State<StepProfilePage> createState() => _StepProfilePageState();
}

class _StepProfilePageState extends State<StepProfilePage> {
  late final TextEditingController _nameCtrl;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.model.name);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _LargeTitleScroll(
      title: 'Profile',
      trailing: TextButton(
        onPressed: () {
          widget.model.name = _nameCtrl.text.trim();
          widget.onChanged();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Saved')),
          );
        },
        child: const Text('Save'),
      ),
      children: [
        SectionCard(
          title: 'Name',
          children: [
            TextField(
              controller: _nameCtrl,
              decoration: const InputDecoration(
                hintText: 'Your name',
                filled: true,
                border: OutlineInputBorder(borderSide: BorderSide.none, borderRadius: BorderRadius.all(Radius.circular(14))),
              ),
              onChanged: (_) => widget.onChanged(),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SectionCard(
          title: 'Health & Wellness Goals',
          children: [
            goalTile('📉', 'Lose Weight', Goal.loseWeight),
            goalTile('📈', 'Gain weight', Goal.gainWeight),
            goalTile('💪', 'Build Muscle and Strength', Goal.buildMuscle),
            goalTile('🧘', 'Better Digestion or Gut Health', Goal.gutHealth),
            goalTile('🤰', 'Pregnancy or Breastfeeding Nutrition', Goal.pregnancy),
            goalTile('👶', 'My Child’s Nutrition', Goal.child),
            goalTile('🌿', 'Just want to eat healthier overall', Goal.eatHealthier),
          ],
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget goalTile(String emoji, String title, Goal g) {
    final checked = widget.model.goals.contains(g);
    return CheckboxTile(
      emoji: emoji,
      title: title,
      checked: checked,
      onChanged: (v) {
        setState(() {
          if (v) {
            widget.model.goals.add(g);
          } else {
            widget.model.goals.remove(g);
          }
        });
        widget.onChanged();
      },
    );
  }
}

/// --- REUSABLE UI PIECES ------------------------------------------------------

class _LargeTitleScroll extends StatelessWidget {
  const _LargeTitleScroll({
    required this.title,
    this.trailing,
    required this.children,
  });

  final String title;
  final Widget? trailing;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverAppBar.large(
          pinned: true,
          centerTitle: false,
          title: Text(title, style: Theme.of(context).textTheme.titleLarge),
          actions: trailing != null ? [trailing!] : null,
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: children),
          ),
        ),
      ],
    );
  }
}

class SectionCard extends StatelessWidget {
  const SectionCard({super.key, this.title, required this.children});
  final String? title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Column(
          children: [
            if (title != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
                child: Row(
                  children: [
                    Text(title!, style: Theme.of(context).textTheme.titleMedium),
                  ],
                ),
              ),
            ...children,
          ],
        ),
      ),
    );
  }
}

class CheckboxTile extends StatelessWidget {
  const CheckboxTile({
    super.key,
    required this.emoji,
    required this.title,
    required this.checked,
    required this.onChanged,
  });

  final String emoji;
  final String title;
  final bool checked;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return CheckboxListTile(
      value: checked,
      onChanged: (v) => onChanged(v ?? false),
      controlAffinity: ListTileControlAffinity.trailing,
      dense: false,
      title: Text(title),
      secondary: Text(emoji, style: const TextStyle(fontSize: 22)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
    );
  }
}

class _SmallHeader extends StatelessWidget {
  const _SmallHeader(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, left: 4),
      child: Text(text.toUpperCase(),
          style: Theme.of(context).textTheme.labelSmall!.copyWith(letterSpacing: 0.6)),
    );
  }
}

class _HelperText extends StatelessWidget {
  const _HelperText(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 6, top: 8),
      child: Text(text, style: Theme.of(context).textTheme.labelSmall),
    );
  }
}

/// --- HOME (Onboarding sonrası basit tab bar) ---------------------------------

class HomeShell extends StatefulWidget {
  const HomeShell({super.key, required this.model});
  final OnboardingModel model;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int index = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      const HistoryPage(),
      const ShoppingListPage(),
      const ScanPage(),
      ProfileSummaryPage(model: widget.model),
    ];

    return Scaffold(
      body: pages[index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (i) => setState(() => index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.history), label: 'History'),
          NavigationDestination(icon: Icon(Icons.list_alt), label: 'Shopping List'),
          NavigationDestination(icon: Icon(Icons.qr_code_scanner), label: 'Scan'),
          NavigationDestination(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}

class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return _LargeTitleScroll(
      title: 'Scan History',
      children: const [
        SizedBox(height: 40),
        Center(child: Text('No Scan History', style: TextStyle(color: Colors.white70))),
        SizedBox(height: 12),
        Center(child: Text('Your past scans will appear here.', style: TextStyle(color: Colors.white38))),
      ],
    );
  }
}

class ShoppingListPage extends StatelessWidget {
  const ShoppingListPage({super.key});
  @override
  Widget build(BuildContext context) {
    return _LargeTitleScroll(title: 'Shopping List', children: const [
      SizedBox(height: 40),
      Center(child: Text('Empty list')),
    ]);
  }
}

class ScanPage extends StatelessWidget {
  const ScanPage({super.key});
  @override
  Widget build(BuildContext context) {
    return _LargeTitleScroll(title: 'Scan', children: const [
      SizedBox(height: 40),
      Center(child: Text('Scanner coming soon…')),
    ]);
  }
}

class ProfileSummaryPage extends StatelessWidget {
  const ProfileSummaryPage({super.key, required this.model});
  final OnboardingModel model;

  @override
  Widget build(BuildContext context) {
    return _LargeTitleScroll(
      title: 'Profile',
      children: [
        if (model.name.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 8),
            child: Text('Hello, ${model.name}!', style: Theme.of(context).textTheme.titleMedium),
          ),
        const _SmallHeader('Your selections'),
        SectionCard(children: [
          _kv('Diet', model.diets.map(_dietLabel).join(', ').ifEmpty('-')),
          _kv('Religious', model.religious.map(_religiousLabel).join(', ').ifEmpty('-')),
          _kv('Digestive', model.digestive.map(_digestiveLabel).join(', ').ifEmpty('-')),
          _kv('Allergies', model.allergies.map(_allergyLabel).join(', ').ifEmpty('-')),
          _kv('Other', model.others.map(_otherLabel).join(', ').ifEmpty('-')),
          _kv('Goals', model.goals.map(_goalLabel).join(', ').ifEmpty('-')),
        ]),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _kv(String k, String v) {
    return ListTile(
      dense: true,
      title: Text(k),
      subtitle: Text(v),
    );
  }

  String _dietLabel(DietType d) => switch (d) {
        DietType.everything => 'Everything',
        DietType.flexitarian => 'Flexitarian',
        DietType.pescatarian => 'Pescatarian',
        DietType.vegan => 'Vegan',
        DietType.vegetarian => 'Vegetarian',
      };

  String _religiousLabel(ReligiousDiet r) => switch (r) {
        ReligiousDiet.halal => 'Halal',
        ReligiousDiet.kosher => 'Kosher',
      };

  String _digestiveLabel(DigestiveCondition d) => switch (d) {
        DigestiveCondition.lactose => 'Lactose Intolerance',
        DigestiveCondition.glutenFree => 'Gluten-Free',
        DigestiveCondition.acidReflux => 'Acid Reflux',
        DigestiveCondition.ibs => 'IBS/IBD',
      };

  String _allergyLabel(Allergy a) => switch (a) {
        Allergy.eggs => 'Eggs',
        Allergy.peanuts => 'Peanuts',
        Allergy.fish => 'Fish',
        Allergy.shellfish => 'Shellfish',
        Allergy.soy => 'Soy',
        Allergy.sesame => 'Sesame',
        Allergy.other => 'Other',
      };

  String _otherLabel(OtherCondition o) => switch (o) {
        OtherCondition.diabetes => 'Diabetes',
        OtherCondition.highBp => 'High Blood Pressure',
        OtherCondition.highCholesterol => 'High Cholesterol',
        OtherCondition.kidney => 'Kidney Diseases',
      };

  String _goalLabel(Goal g) => switch (g) {
        Goal.loseWeight => 'Lose Weight',
        Goal.gainWeight => 'Gain Weight',
        Goal.buildMuscle => 'Build Muscle',
        Goal.gutHealth => 'Gut Health',
        Goal.pregnancy => 'Pregnancy/Breastfeeding',
        Goal.child => 'Child’s Nutrition',
        Goal.eatHealthier => 'Eat Healthier',
      };
}

/// --- SMALL EXT ---------------------------------------------------------------

extension _Str on String {
  String ifEmpty(String alt) => isEmpty ? alt : this;
}
