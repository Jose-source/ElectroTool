import 'package:flutter/material.dart';
import 'screens/ohm_screen.dart';
import 'screens/resistor_screen.dart';
import 'screens/converter_screen.dart';
import 'screens/led_screen.dart';
import 'screens/formulas_screen.dart';
import 'screens/power_screen.dart';
import 'screens/divider_screen.dart';
import 'screens/capacitor_screen.dart';
import 'screens/number_screen.dart';

void main() {
  runApp(const ElectroToolApp());
}

class ElectroToolApp extends StatelessWidget {
  const ElectroToolApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'ElectroTool',
      theme: ThemeData(
        brightness: Brightness.dark,
        primarySwatch: Colors.blue,
        scaffoldBackgroundColor: const Color(0xFF0D1117),
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final modules = [
      _ModuleEntry("Ley de Ohm",         Icons.bolt,             const OhmScreen()),
      _ModuleEntry("Resistencias",        Icons.memory,           const ResistorScreen()),
      _ModuleEntry("Divisor V / I",       Icons.call_split,       const DividerScreen()),
      _ModuleEntry("Condensadores",       Icons.radio_button_checked, const CapacitorScreen()),
      _ModuleEntry("LED Calculator",      Icons.lightbulb,        const LedScreen()),
      _ModuleEntry("Power Calculator",    Icons.flash_on,         const PowerScreen()),
      _ModuleEntry("Conversor",           Icons.swap_horiz,       ConverterScreen()),
      _ModuleEntry("Conversor de Números",  Icons.tag,              const NumberScreen()),
      _ModuleEntry("Fórmulas",            Icons.functions,        const FormulasScreen()),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFF0D1117),
      appBar: AppBar(
        title: const Text(
          "ElectroTool",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w700,
            fontSize: 20,
            letterSpacing: 0.5,
          ),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFF161B22),
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            height: 1,
            color: Colors.white12,
          ),
        ),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
        itemCount: modules.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, i) => _ToolCard(entry: modules[i]),
      ),
    );
  }
}

// ─── Modelo de módulo ─────────────────────────────────────────────────────────
class _ModuleEntry {
  final String title;
  final IconData icon;
  final Widget screen;
  const _ModuleEntry(this.title, this.icon, this.screen);
}

// ─── Card de módulo ───────────────────────────────────────────────────────────
class _ToolCard extends StatefulWidget {
  final _ModuleEntry entry;
  const _ToolCard({required this.entry});

  @override
  State<_ToolCard> createState() => _ToolCardState();
}

class _ToolCardState extends State<_ToolCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => widget.entry.screen),
        );
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        decoration: BoxDecoration(
          color: _pressed
              ? const Color(0xFF1C2330)
              : const Color(0xFF161B22),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: _pressed
                ? Colors.cyanAccent.withOpacity(0.40)
                : Colors.white12,
            width: 1,
          ),
          boxShadow: _pressed
              ? [
                  BoxShadow(
                    color: Colors.cyanAccent.withOpacity(0.08),
                    blurRadius: 12,
                    spreadRadius: 1,
                  )
                ]
              : [],
        ),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        child: Row(
          children: [
            // Icono con fondo
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: Colors.cyanAccent.withOpacity(0.08),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: Colors.cyanAccent.withOpacity(0.20),
                ),
              ),
              child: Icon(
                widget.entry.icon,
                color: Colors.cyanAccent,
                size: 22,
              ),
            ),
            const SizedBox(width: 16),
            // Título
            Expanded(
              child: Text(
                widget.entry.title,
                style: const TextStyle(
                  fontSize: 16,
                  color: Colors.white,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 0.2,
                ),
              ),
            ),
            // Flecha
            const Icon(
              Icons.chevron_right_rounded,
              color: Colors.white24,
              size: 22,
            ),
          ],
        ),
      ),
    );
  }
}