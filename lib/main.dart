import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() => runApp(const NexoraApp());

const bg = Color(0xFF070B18);
const panel = Color(0xFF111A30);
const blue = Color(0xFF35C8FF);
const violet = Color(0xFF9B72FF);
const apiBaseUrl = String.fromEnvironment('NEXORA_API_URL', defaultValue: '');

class NexoraApp extends StatelessWidget {
  const NexoraApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'NEXORA AI',
    theme: ThemeData.dark().copyWith(
      scaffoldBackgroundColor: bg,
      colorScheme: const ColorScheme.dark(primary: blue, secondary: violet, surface: panel),
      textTheme: ThemeData.dark().textTheme.apply(fontFamily: 'Roboto'),
    ),
    home: const HomePage(),
  );
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with SingleTickerProviderStateMixin {
  int tab = 0;
  late final AnimationController pulse = AnimationController(vsync: this, duration: const Duration(seconds: 3))..repeat(reverse: true);
  final messages = <String>[];
  final input = TextEditingController();
  bool sending = false;
  @override
  void dispose() { pulse.dispose(); input.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final pages = [dashboard(), chatPage(), toolsPage(), profilePage()];
    return Scaffold(
      body: SafeArea(child: AnimatedSwitcher(duration: const Duration(milliseconds: 250), child: pages[tab])),
      bottomNavigationBar: NavigationBar(
        backgroundColor: const Color(0xFF0C1427),
        indicatorColor: blue.withOpacity(.16),
        selectedIndex: tab,
        onDestinationSelected: (v) => setState(() => tab = v),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.grid_view_rounded), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.auto_awesome), label: 'AI Chat'),
          NavigationDestination(icon: Icon(Icons.hub_rounded), label: 'Tools'),
          NavigationDestination(icon: Icon(Icons.person_outline), label: 'Profile'),
        ],
      ),
    );
  }

  Widget dashboard() => ListView(padding: const EdgeInsets.fromLTRB(20, 18, 20, 28), children: [
    Row(children: [
      Container(width: 42, height: 42, decoration: BoxDecoration(borderRadius: BorderRadius.circular(14), gradient: const LinearGradient(colors: [blue, violet])), child: const Icon(Icons.all_inclusive, color: Colors.white, size: 27)),
      const SizedBox(width: 12),
      const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('NEXORA AI', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 2, fontSize: 17)), Text('BUILT TO THINK BEYOND', style: TextStyle(color: Colors.white54, fontSize: 9, letterSpacing: 1.6))]),
      const Spacer(),
      IconButton(onPressed: () => setState(() => tab = 3), icon: const Icon(Icons.tune_rounded, color: Colors.white70)),
    ]),
    const SizedBox(height: 26),
    const Text('Your intelligence,', style: TextStyle(fontSize: 27, fontWeight: FontWeight.w300)),
    const Text('amplified.', style: TextStyle(fontSize: 31, fontWeight: FontWeight.w900, color: blue)),
    const SizedBox(height: 5),
    const Text('One space for ideas, answers and possibilities.', style: TextStyle(color: Colors.white54)),
    const SizedBox(height: 24),
    AnimatedBuilder(animation: pulse, builder: (context, _) {
      final t = pulse.value;
      return Container(height: 210, decoration: BoxDecoration(borderRadius: BorderRadius.circular(28), gradient: const RadialGradient(colors: [Color(0xFF243D76), Color(0xFF111A35), Color(0xFF0C1225)], radius: .9), border: Border.all(color: blue.withOpacity(.28)), boxShadow: [BoxShadow(color: blue.withOpacity(.08 + t * .12), blurRadius: 28, spreadRadius: 2)]),
        child: Stack(alignment: Alignment.center, children: [
          Container(width: 142 + t * 15, height: 142 + t * 15, decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: violet.withOpacity(.35), width: 1.5))),
          Container(width: 112 + t * 9, height: 112 + t * 9, decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: blue.withOpacity(.5), width: 2), boxShadow: [BoxShadow(color: blue.withOpacity(.22), blurRadius: 30)])),
          Container(width: 82, height: 82, decoration: const BoxDecoration(shape: BoxShape.circle, gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [blue, Color(0xFF5355D9), violet])), child: const Icon(Icons.auto_awesome, size: 39, color: Colors.white)),
          const Positioned(bottom: 17, child: Text('NEXORA CORE  •  ONLINE', style: TextStyle(letterSpacing: 2, fontSize: 10, color: Colors.white70, fontWeight: FontWeight.bold))),
        ]),
      );
    }),
    const SizedBox(height: 24),
    Row(children: [const Text('Explore your AI', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)), const Spacer(), Text('4 MODULES', style: TextStyle(color: blue.withOpacity(.8), fontSize: 10, letterSpacing: 1.5))]),
    const SizedBox(height: 13),
    GridView.count(crossAxisCount: 2, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), mainAxisSpacing: 12, crossAxisSpacing: 12, childAspectRatio: 1.23, children: [
      module(Icons.forum_rounded, 'AI Brain', 'Ask. Learn. Create.', blue, () => setState(() => tab = 1)),
      module(Icons.shield_moon_rounded, 'Cyber Guardian', 'Stay safer online', const Color(0xFF65D6A5), () => showInfo('Cyber Guardian', 'Check suspicious links carefully, use unique passwords and enable two-step verification. This demo does not scan live websites yet.')),
      module(Icons.visibility_rounded, 'Vision AI', 'Understand images', violet, () => showInfo('Vision AI', 'Image understanding is planned for the connected AI service. This screen is currently a preview.')),
      module(Icons.code_rounded, 'Future Lab', 'Build and explore', const Color(0xFFFFB86B), () => showInfo('Future Lab', 'Your space for coding ideas, app concepts and creative experiments.')),
    ]),
    const SizedBox(height: 18),
    Container(padding: const EdgeInsets.all(17), decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.white10)), child: const Row(children: [Icon(Icons.bolt_rounded, color: Color(0xFFFFD166), size: 26), SizedBox(width: 12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('NEXORA is ready', style: TextStyle(fontWeight: FontWeight.bold)), Text('Your next big idea starts here.', style: TextStyle(color: Colors.white54, fontSize: 12))]))])),
  ]);

  Widget module(IconData icon, String title, String subtitle, Color color, VoidCallback action) => InkWell(onTap: action, borderRadius: BorderRadius.circular(20), child: Container(padding: const EdgeInsets.all(15), decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(20), border: Border.all(color: color.withOpacity(.22))), child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Container(width: 39, height: 39, decoration: BoxDecoration(color: color.withOpacity(.13), borderRadius: BorderRadius.circular(12)), child: Icon(icon, color: color)), Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)), const SizedBox(height: 3), Text(subtitle, style: const TextStyle(color: Colors.white54, fontSize: 10))])])));
  
  Future<void> sendMessage() async {
    final prompt = input.text.trim();
    if (prompt.isEmpty || sending) return;
    setState(() { messages.add('You: $prompt'); sending = true; input.clear(); });
    if (apiBaseUrl.isEmpty) {
      setState(() { messages.add('NEXORA: Live AI server is not connected yet.'); sending = false; });
      return;
    }
    try {
      final response = await http.post(
        Uri.parse('${apiBaseUrl.replaceAll(RegExp(r'/+$'), '')}/chat'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'message': prompt}),
      ).timeout(const Duration(seconds: 45));
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      if (response.statusCode >= 200 && response.statusCode < 300) {
        setState(() => messages.add('NEXORA: ${data['reply'] ?? 'No response received.'}'));
      } else {
        setState(() => messages.add('NEXORA: ${data['detail'] ?? 'The AI service is temporarily unavailable.'}'));
      }
    } catch (_) {
      setState(() => messages.add('NEXORA: Could not reach the AI server. Please check your connection and try again.'));
    } finally {
      if (mounted) setState(() => sending = false);
    }
  }

  Widget chatPage() => Column(children: [
    const Padding(padding: EdgeInsets.all(20), child: Row(children: [Icon(Icons.auto_awesome, color: blue), SizedBox(width: 10), Text('NEXORA AI CHAT', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.5)), Spacer(), Text('LIVE AI', style: TextStyle(color: violet, fontSize: 10))])),
    Expanded(child: messages.isEmpty ? const Center(child: Padding(padding: EdgeInsets.all(30), child: Column(mainAxisSize: MainAxisSize.min, children: [Icon(Icons.forum_outlined, size: 48, color: blue), SizedBox(height: 15), Text('What shall we explore?', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)), SizedBox(height: 7), Text('Ask NEXORA anything. Connect the secure server to enable live answers.', textAlign: TextAlign.center, style: TextStyle(color: Colors.white54))]))) : ListView.builder(padding: const EdgeInsets.all(16), itemCount: messages.length + (sending ? 1 : 0), itemBuilder: (c, i) {
      if (i == messages.length) return const Padding(padding: EdgeInsets.all(12), child: Row(children: [SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)), SizedBox(width: 10), Text('NEXORA is thinking...', style: TextStyle(color: Colors.white54))]));
      final mine = messages[i].startsWith('You:');
      return Align(alignment: mine ? Alignment.centerRight : Alignment.centerLeft, child: Container(constraints: const BoxConstraints(maxWidth: 310), margin: const EdgeInsets.only(bottom: 10), padding: const EdgeInsets.all(13), decoration: BoxDecoration(color: mine ? const Color(0xFF1B3155) : panel, borderRadius: BorderRadius.circular(16), border: Border.all(color: mine ? blue.withOpacity(.2) : violet.withOpacity(.2))), child: Text(messages[i])));
    })),
    Padding(padding: const EdgeInsets.fromLTRB(14, 8, 14, 16), child: Row(children: [Expanded(child: TextField(controller: input, enabled: !sending, onSubmitted: (_) => sendMessage(), style: const TextStyle(color: Colors.white), decoration: InputDecoration(hintText: 'Message NEXORA...', hintStyle: const TextStyle(color: Colors.white38), filled: true, fillColor: panel, border: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide.none), contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13)))), const SizedBox(width: 8), IconButton(onPressed: sending ? null : sendMessage, style: IconButton.styleFrom(backgroundColor: blue, foregroundColor: bg), icon: const Icon(Icons.arrow_upward_rounded))])),
  ]);

  Widget toolsPage() => ListView(padding: const EdgeInsets.all(20), children: [
    const Text('AI TOOLKIT', style: TextStyle(fontSize: 12, color: blue, letterSpacing: 2, fontWeight: FontWeight.bold)),
    const SizedBox(height: 8), const Text('Explore more.', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
    const SizedBox(height: 20),
    toolTile(Icons.link_rounded, 'Link Safety Guide', 'Learn to recognise suspicious links', () => showInfo('Link Safety Guide', 'Check the domain carefully, avoid unexpected attachments, and never enter passwords after following an unsolicited link.')),
    toolTile(Icons.password_rounded, 'Password Checkup', 'Simple password safety advice', () => showInfo('Password Checkup', 'Use a unique long password for every account. Consider a trusted password manager and enable two-step verification.')),
    toolTile(Icons.lightbulb_outline, 'Idea Generator', 'Turn a thought into a project', () => showInfo('Idea Generator', 'Start with a problem, identify who it affects, then sketch the smallest useful solution.')),
    toolTile(Icons.terminal_rounded, 'Code Companion', 'Plan your next coding project', () => showInfo('Code Companion', 'Choose a small goal, split it into tasks, build one feature at a time and test as you go.')),
  ]);

  Widget toolTile(IconData icon, String title, String subtitle, VoidCallback onTap) => ListTile(onTap: onTap, contentPadding: const EdgeInsets.symmetric(vertical: 7), leading: Container(width: 45, height: 45, decoration: BoxDecoration(color: blue.withOpacity(.12), borderRadius: BorderRadius.circular(14)), child: Icon(icon, color: blue)), title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)), subtitle: Text(subtitle, style: const TextStyle(color: Colors.white54, fontSize: 12)), trailing: const Icon(Icons.chevron_right, color: Colors.white38));

  Widget profilePage() => ListView(padding: const EdgeInsets.all(22), children: [
    const SizedBox(height: 25), const Center(child: CircleAvatar(radius: 43, backgroundColor: Color(0xFF263B70), child: Icon(Icons.person_rounded, size: 45, color: blue))),
    const SizedBox(height: 15), const Center(child: Text('NEXORA USER', style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold, letterSpacing: 1.5))),
    const Center(child: Text('FREE PLAN', style: TextStyle(color: blue, letterSpacing: 2, fontSize: 10))),
    const SizedBox(height: 30), toolTile(Icons.workspace_premium, 'NEXORA Premium', 'Premium plan preview', () => showInfo('NEXORA Premium', 'Premium subscription and payments are not active in this demo.')),
    toolTile(Icons.settings_outlined, 'App Settings', 'Preferences and appearance', () => showInfo('Settings', 'More settings will be added in a future version.')),
    toolTile(Icons.info_outline, 'About NEXORA', 'Built to Think Beyond.', () => showInfo('About NEXORA AI', 'A futuristic AI companion interface. Some features are previews and need a secure backend and AI service connection.')),
  ]);

  void showInfo(String title, String body) => showDialog(context: context, builder: (c) => AlertDialog(backgroundColor: panel, title: Text(title), content: Text(body, style: const TextStyle(color: Colors.white70)), actions: [TextButton(onPressed: () => Navigator.pop(c), child: const Text('GOT IT'))]));
}
