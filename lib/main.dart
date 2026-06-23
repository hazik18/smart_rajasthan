import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:async';
import 'mock_data.dart';

// ─── LANGUAGE (EN / हिंदी) ─────────────────────────────────────────────────────
final ValueNotifier<bool> gHindi = ValueNotifier<bool>(false);
String L(String en, String hi) => gHindi.value ? hi : en;

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(const SmartApp());
}

// ─── THEME (clean indigo / white governance-portal look) ──────────────────────
// Palette derived from the app logo — Rajasthan map in soft cornflower blue
// (#6685BA) with a white AI-circuit glyph.
const kInk      = Color(0xFF2B4673); // deep brand blue (header gradient start)
const kInk2     = Color(0xFF34548A); // header gradient end
const kIndigo   = Color(0xFF3D5E92); // primary / active (accessible on white)
const kIndigoL  = Color(0xFFE9EFF8); // pale active background
const kBlue     = Color(0xFF3D5E92);
const kBlueL    = Color(0xFFE9EFF8);
const kGreen    = Color(0xFF1F9D55); // success (availed / approved)
const kGreenL   = Color(0xFFE3F5EC);
const kPurple   = Color(0xFF55669F); // bluish-slate accent (consents)
const kPurpleL  = Color(0xFFE9ECF7);
const kAmber    = Color(0xFFB87333); // muted copper (documents)
const kAmberL   = Color(0xFFF5EADD);
const kBrand    = Color(0xFF6685BA); // exact logo blue
const kSaffron  = Color(0xFF6685BA); // legacy alias → brand blue accent
const kBg       = Color(0xFFF2F5FA);
const kCard     = Colors.white;
const kBorder   = Color(0xFFE2E7F0);
const kText     = Color(0xFF1B2740);
const kMuted    = Color(0xFF6A7385);

// ─── MOTION & INTERACTION HELPERS ─────────────────────────────────────────────
bool kReduceMotion(BuildContext c) => MediaQuery.maybeOf(c)?.disableAnimations ?? false;

class Pressable extends StatefulWidget {
  const Pressable({super.key, required this.child, required this.onTap, this.scale = 0.97, this.haptic = true});
  final Widget child;
  final VoidCallback onTap;
  final double scale;
  final bool haptic;
  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _down = false;
  @override
  Widget build(BuildContext context) {
    final reduce = kReduceMotion(context);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => setState(() => _down = true),
      onTapCancel: () => setState(() => _down = false),
      onTapUp: (_) => setState(() => _down = false),
      onTap: () {
        if (widget.haptic) HapticFeedback.selectionClick();
        widget.onTap();
      },
      child: AnimatedScale(
        scale: (_down && !reduce) ? widget.scale : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}

class CountUp extends StatelessWidget {
  const CountUp(this.value, {super.key, this.prefix = '', this.style, this.group = false, this.duration = const Duration(milliseconds: 850)});
  final int value;
  final String prefix;
  final bool group;
  final TextStyle? style;
  final Duration duration;

  static String _grouped(int n) {
    final s = n.toString();
    final b = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) b.write(',');
      b.write(s[i]);
    }
    return b.toString();
  }

  String _fmt(int n) => '$prefix${group ? _grouped(n) : '$n'}';

  @override
  Widget build(BuildContext context) {
    if (kReduceMotion(context)) return Text(_fmt(value), style: style);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: value.toDouble()),
      duration: duration,
      curve: Curves.easeOutCubic,
      builder: (_, v, __) => Text(_fmt(v.round()), style: style),
    );
  }
}

// ─── APP ──────────────────────────────────────────────────────────────────────
class SmartApp extends StatelessWidget {
  const SmartApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SMART Rajasthan',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: kIndigo),
        fontFamily: 'Roboto',
        scaffoldBackgroundColor: kBg,
        useMaterial3: true,
        pageTransitionsTheme: const PageTransitionsTheme(builders: {
          TargetPlatform.android: FadeUpwardsPageTransitionsBuilder(),
          TargetPlatform.iOS: FadeUpwardsPageTransitionsBuilder(),
          TargetPlatform.macOS: FadeUpwardsPageTransitionsBuilder(),
          TargetPlatform.windows: FadeUpwardsPageTransitionsBuilder(),
          TargetPlatform.linux: FadeUpwardsPageTransitionsBuilder(),
        }),
      ),
      home: const SplashScreen(),
    );
  }
}

// ─── LANGUAGE TOGGLE PILL ─────────────────────────────────────────────────────
class LangToggle extends StatelessWidget {
  const LangToggle({super.key, this.onDark = true});
  final bool onDark;
  @override
  Widget build(BuildContext context) {
    final base = onDark ? Colors.white : kIndigo;
    Widget seg(String label, bool active) => AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
          decoration: BoxDecoration(
            color: active ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(label, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: active ? kInk : base.withOpacity(0.75))),
        );
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        gHindi.value = !gHindi.value;
      },
      child: Container(
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          color: base.withOpacity(onDark ? 0.14 : 0.08),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: base.withOpacity(0.22)),
        ),
        child: ValueListenableBuilder<bool>(
          valueListenable: gHindi,
          builder: (_, hi, __) => Row(mainAxisSize: MainAxisSize.min, children: [seg('EN', !hi), seg('हिं', hi)]),
        ),
      ),
    );
  }
}

// ─── SPLASH ───────────────────────────────────────────────────────────────────
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _bar;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 2600))..forward();
    _bar = Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));
    Timer(const Duration(milliseconds: 2700), () {
      if (mounted) Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginScreen()));
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [kInk, kInk2, Color(0xFF101A45)])),
        child: SafeArea(
          child: Center(
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              _emblem(96),
              const SizedBox(height: 22),
              const Text('SMART', style: TextStyle(color: Colors.white, fontSize: 38, fontWeight: FontWeight.w900, letterSpacing: -1)),
              const SizedBox(height: 6),
              Text(L('Government of Rajasthan', 'राजस्थान सरकार'),
                  style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 12, letterSpacing: 1)),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: Text(L('Service Management with Artificial Intelligence and Real-Time System',
                        'कृत्रिम बुद्धिमत्ता एवं रियल-टाइम प्रणाली के साथ सेवा प्रबंधन'),
                    textAlign: TextAlign.center, style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 12, height: 1.6)),
              ),
              const SizedBox(height: 28),
              SizedBox(
                width: 200,
                child: AnimatedBuilder(
                  animation: _bar,
                  builder: (_, __) => LinearProgressIndicator(
                    value: _bar.value,
                    backgroundColor: Colors.white.withOpacity(0.15),
                    valueColor: const AlwaysStoppedAnimation<Color>(kSaffron),
                    minHeight: 3,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text('Powered by DoIT&C, Rajasthan', style: TextStyle(color: Colors.white.withOpacity(0.35), fontSize: 10)),
            ]),
          ),
        ),
      ),
    );
  }
}

// Official SMART logo — Rajasthan state map (brand blue) with a white
// AI-circuit glyph. Rendered transparent so the map outline reads on any
// background. (Params kept for call-site compatibility; no longer used.)
Widget _emblem(double size, {Color ring = kBrand, Color bg = Colors.white, Color glyph = kInk}) {
  return Image.asset('assets/logo.png', width: size, height: size, fit: BoxFit.contain);
}

// ─── LOGIN (Rajasthan SSO) ─────────────────────────────────────────────────────
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  @override
  void initState() {
    super.initState();
    gHindi.addListener(_onLang);
  }

  @override
  void dispose() {
    gHindi.removeListener(_onLang);
    super.dispose();
  }

  void _onLang() => setState(() {});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(children: [
        Container(
          decoration: const BoxDecoration(gradient: LinearGradient(colors: [kInk, kInk2]), border: Border(bottom: BorderSide(color: kSaffron, width: 3))),
          padding: const EdgeInsets.fromLTRB(18, 56, 18, 22),
          child: Row(children: [
            _emblem(54),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(L('Government of Rajasthan', 'राजस्थान सरकार'),
                    style: TextStyle(color: Colors.white.withOpacity(0.55), fontSize: 9, letterSpacing: 2)),
                const Text('SMART', style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w900)),
                Text(L('Service Management with Artificial Intelligence and Real-Time System', 'कृत्रिम बुद्धिमत्ता एवं रियल-टाइम प्रणाली के साथ सेवा प्रबंधन'),
                    style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 9), maxLines: 3),
              ]),
            ),
            const LangToggle(),
          ]),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(18),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              const SizedBox(height: 8),
              _infoBanner(L('🔐 Sign in securely with your Rajasthan SSO ID to access SMART citizen services.',
                  '🔐 SMART नागरिक सेवाओं हेतु अपनी राजस्थान SSO ID से सुरक्षित लॉगिन करें।')),
              const SizedBox(height: 18),
              Text(L('SSO ID / Username', 'SSO आईडी / उपयोगकर्ता नाम').toUpperCase(),
                  style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: kMuted, letterSpacing: 0.8)),
              const SizedBox(height: 6),
              const _FakeField(hint: 'ayush.kumar', icon: Icons.person_outline_rounded),
              const SizedBox(height: 12),
              Text(L('Password', 'पासवर्ड').toUpperCase(),
                  style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: kMuted, letterSpacing: 0.8)),
              const SizedBox(height: 6),
              const _FakeField(hint: '••••••••', icon: Icons.lock_outline_rounded, obscure: true),
              const SizedBox(height: 18),
              Pressable(
                onTap: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const MainShell())),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [kIndigo, kInk2]),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [BoxShadow(color: kIndigo.withOpacity(0.3), blurRadius: 14, offset: const Offset(0, 5))],
                  ),
                  child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    const Icon(Icons.login_rounded, color: Colors.white, size: 18),
                    const SizedBox(width: 10),
                    Text(L('Login with Raj SSO', 'Raj SSO से लॉगिन'),
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 14)),
                    const SizedBox(width: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                      decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(5)),
                      child: const Text('SSO', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 0.5)),
                    ),
                  ]),
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(color: kBlueL, borderRadius: BorderRadius.circular(10), border: Border.all(color: kBlue.withOpacity(0.18))),
                child: Text(L('ℹ️ Your SSO ID must be linked with your Jan Aadhaar to use SMART services.',
                    'ℹ️ SMART सेवाओं हेतु आपकी SSO ID जन आधार से लिंक होनी चाहिए।'),
                    style: const TextStyle(fontSize: 10.5, color: kBlue, height: 1.6)),
              ),
            ]),
          ),
        ),
      ]),
    );
  }
}

class _FakeField extends StatelessWidget {
  const _FakeField({required this.hint, required this.icon, this.obscure = false});
  final String hint;
  final IconData icon;
  final bool obscure;
  @override
  Widget build(BuildContext context) {
    return TextField(
      obscureText: obscure,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: Icon(icon, size: 20, color: kMuted),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(vertical: 14),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: kBorder)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: kBorder)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: kIndigo, width: 1.5)),
      ),
    );
  }
}

// ─── MAIN SHELL (header + bottom nav + drawer) ────────────────────────────────
class MainShell extends StatefulWidget {
  const MainShell({super.key});
  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _tab = 0;
  final _scaffoldKey = GlobalKey<ScaffoldState>();

  static const List<(IconData, String, String)> _nav = [
    (Icons.dashboard_rounded, 'Dashboard', 'डैशबोर्ड'),
    (Icons.workspace_premium_rounded, 'Schemes', 'योजनाएं'),
    (Icons.verified_user_rounded, 'Consents', 'सहमति'),
    (Icons.notifications_rounded, 'Alerts', 'सूचना'),
    (Icons.person_rounded, 'Profile', 'प्रोफ़ाइल'),
  ];

  @override
  void initState() {
    super.initState();
    gHindi.addListener(_onLang);
  }

  @override
  void dispose() {
    gHindi.removeListener(_onLang);
    super.dispose();
  }

  void _onLang() => setState(() {});

  void _select(int i) {
    if (i == _tab) return;
    HapticFeedback.selectionClick();
    setState(() => _tab = i);
  }

  Widget _body() {
    switch (_tab) {
      case 1:
        return const SchemesScreen();
      case 2:
        return const ConsentsScreen();
      case 3:
        return const NotificationsScreen();
      case 4:
        return const ProfileScreen();
      default:
        return DashboardScreen(onNavigate: _select, onDocs: _openDocs, onReports: _openReports);
    }
  }

  void _openDocs() {
    Navigator.push(context, MaterialPageRoute(builder: (_) => const DocumentsScreen()));
  }

  void _openReports() {
    Navigator.push(context, MaterialPageRoute(builder: (_) => const ReportsScreen()));
  }

  String _titleFor(int i) => switch (i) {
        1 => L('Your Scheme & Services', 'आपकी योजनाएं एवं सेवाएं'),
        2 => L('Consent Management', 'सहमति प्रबंधन'),
        3 => L('Notifications', 'सूचनाएं'),
        4 => L('Your Profile', 'आपकी प्रोफ़ाइल'),
        _ => L('Citizen Dashboard', 'नागरिक डैशबोर्ड'),
      };

  @override
  Widget build(BuildContext context) {
    final reduce = kReduceMotion(context);
    return Scaffold(
      key: _scaffoldKey,
      drawer: _buildDrawer(),
      body: Column(children: [
        _PortalHeader(
          title: _titleFor(_tab),
          onMenu: () => _scaffoldKey.currentState?.openDrawer(),
        ),
        Expanded(
          child: AnimatedSwitcher(
            duration: Duration(milliseconds: reduce ? 0 : 240),
            switchInCurve: Curves.easeOutCubic,
            transitionBuilder: (child, anim) => reduce
                ? child
                : FadeTransition(
                    opacity: anim,
                    child: SlideTransition(position: Tween<Offset>(begin: const Offset(0.04, 0), end: Offset.zero).animate(anim), child: child),
                  ),
            child: KeyedSubtree(key: ValueKey<int>(_tab), child: _body()),
          ),
        ),
      ]),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: kBorder)),
          boxShadow: [BoxShadow(color: Color(0x14000000), blurRadius: 12, offset: Offset(0, -2))],
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
            child: Row(children: [for (int i = 0; i < _nav.length; i++) _navItem(i)]),
          ),
        ),
      ),
    );
  }

  Widget _navItem(int i) {
    final active = _tab == i;
    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => _select(i),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 240),
                curve: Curves.easeOutCubic,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                decoration: BoxDecoration(color: active ? kIndigoL : Colors.transparent, borderRadius: BorderRadius.circular(14)),
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 1, end: active ? 1.12 : 1),
                  duration: const Duration(milliseconds: 260),
                  curve: Curves.easeOutBack,
                  builder: (_, s, child) => Transform.scale(scale: s, child: child),
                  child: Icon(_nav[i].$1, size: 22, color: active ? kIndigo : kMuted),
                ),
              ),
              const SizedBox(height: 2),
              AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 200),
                style: TextStyle(fontSize: 9.5, fontWeight: active ? FontWeight.w800 : FontWeight.w600, color: active ? kIndigo : kMuted),
                child: Text(L(_nav[i].$2, _nav[i].$3)),
              ),
            ]),
          ),
        ),
      ),
    );
  }

  Widget _buildDrawer() {
    Widget item(IconData ico, String en, String hi, VoidCallback onTap, {bool active = false, bool sub = false}) {
      return Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            Navigator.pop(context);
            onTap();
          },
          child: Container(
            padding: EdgeInsets.fromLTRB(sub ? 38 : 18, 12, 18, 12),
            decoration: BoxDecoration(
              color: active ? kIndigoL : Colors.transparent,
              border: Border(left: BorderSide(color: active ? kIndigo : Colors.transparent, width: 3)),
            ),
            child: Row(children: [
              Icon(ico, size: sub ? 17 : 20, color: active ? kIndigo : kMuted),
              const SizedBox(width: 12),
              Text(L(en, hi), style: TextStyle(fontSize: sub ? 12.5 : 13.5, fontWeight: active ? FontWeight.w800 : FontWeight.w600, color: active ? kIndigo : kText)),
            ]),
          ),
        ),
      );
    }

    return Drawer(
      backgroundColor: Colors.white,
      child: Column(children: [
        Container(
          width: double.infinity,
          decoration: const BoxDecoration(gradient: LinearGradient(colors: [kInk, kInk2])),
          padding: const EdgeInsets.fromLTRB(18, 54, 18, 18),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              _emblem(42),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('SMART CITIZEN', style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w900, letterSpacing: 0.5)),
                  Text('DASHBOARD', style: TextStyle(color: Colors.white70, fontSize: 11, letterSpacing: 3)),
                ]),
              ),
            ]),
            const SizedBox(height: 14),
            Row(children: [
              CircleAvatar(radius: 18, backgroundColor: Colors.white, child: Text(MockApi.instance.displayName[0], style: const TextStyle(color: kInk, fontWeight: FontWeight.w900))),
              const SizedBox(width: 10),
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(MockApi.instance.displayName, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13)),
                const Text('CITIZEN', style: TextStyle(color: Color(0xFFBCD0EA), fontSize: 9, fontWeight: FontWeight.w800, letterSpacing: 1.5)),
              ]),
            ]),
          ]),
        ),
        Expanded(
          child: ListView(padding: EdgeInsets.zero, children: [
            item(Icons.dashboard_rounded, 'Dashboard', 'डैशबोर्ड', () => _select(0), active: _tab == 0),
            const Padding(padding: EdgeInsets.fromLTRB(18, 12, 0, 4), child: Text('YOUR SCHEME & SERVICES', style: TextStyle(fontSize: 9, color: kMuted, fontWeight: FontWeight.w800, letterSpacing: 1))),
            item(Icons.workspace_premium_rounded, 'Schemes & Services', 'योजनाएं एवं सेवाएं', () => _select(1), active: _tab == 1),
            item(Icons.inventory_2_outlined, 'Availed Schemes & Benefits', 'प्राप्त योजनाएं एवं लाभ', () => _select(1), sub: true),
            item(Icons.fact_check_outlined, 'Check Eligibility', 'पात्रता जांचें', () => _select(1), sub: true),
            const Padding(padding: EdgeInsets.fromLTRB(18, 10, 0, 4), child: Text('CONSENT MANAGEMENT', style: TextStyle(fontSize: 9, color: kMuted, fontWeight: FontWeight.w800, letterSpacing: 1))),
            item(Icons.verified_user_rounded, 'Consent Management', 'सहमति प्रबंधन', () => _select(2), active: _tab == 2),
            item(Icons.list_alt_rounded, 'View Consent', 'सहमति देखें', () => _select(2), sub: true),
            const Padding(padding: EdgeInsets.fromLTRB(18, 10, 0, 4), child: Text('REPORTS', style: TextStyle(fontSize: 9, color: kMuted, fontWeight: FontWeight.w800, letterSpacing: 1))),
            item(Icons.insert_chart_outlined_rounded, 'Reports', 'रिपोर्ट', _openReports),
            const Divider(height: 14, color: kBorder),
            item(Icons.folder_copy_rounded, 'View Documents', 'दस्तावेज़ देखें', _openDocs),
            item(Icons.notifications_rounded, 'Notification', 'सूचना', () => _select(3), active: _tab == 3),
            item(Icons.person_rounded, 'Your Profile', 'आपकी प्रोफ़ाइल', () => _select(4), active: _tab == 4),
            const Divider(height: 14, color: kBorder),
            item(Icons.logout_rounded, 'Logout', 'लॉग आउट', () {
              Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const LoginScreen()), (r) => false);
            }),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.all(14),
          child: Text('DoIT&C, Government of Rajasthan', style: TextStyle(fontSize: 9, color: kMuted)),
        ),
      ]),
    );
  }
}

// Shared navy portal header used by the shell.
class _PortalHeader extends StatelessWidget {
  const _PortalHeader({required this.title, this.onMenu, this.onBack});
  final String title;
  final VoidCallback? onMenu;
  final VoidCallback? onBack;
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(gradient: LinearGradient(colors: [kInk, kInk2]), border: Border(bottom: BorderSide(color: kSaffron, width: 2.5))),
      padding: EdgeInsets.fromLTRB(8, MediaQuery.of(context).padding.top + 8, 12, 12),
      child: Row(children: [
        IconButton(
          onPressed: onMenu ?? onBack,
          icon: Icon(onBack != null ? Icons.arrow_back_rounded : Icons.menu_rounded, color: Colors.white),
        ),
        _emblem(34),
        const SizedBox(width: 10),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
            const Text('SMART', style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w900, height: 1)),
            Text(title, style: const TextStyle(color: Colors.white70, fontSize: 9.5, height: 1.2), maxLines: 1, overflow: TextOverflow.ellipsis),
          ]),
        ),
        const LangToggle(),
        const SizedBox(width: 8),
        CircleAvatar(radius: 16, backgroundColor: Colors.white, child: Text(MockApi.instance.displayName[0], style: const TextStyle(color: kInk, fontWeight: FontWeight.w900, fontSize: 14))),
      ]),
    );
  }
}

// ─── DASHBOARD ────────────────────────────────────────────────────────────────
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key, required this.onNavigate, required this.onDocs, required this.onReports});
  final void Function(int) onNavigate;
  final VoidCallback onDocs;
  final VoidCallback onReports;

  @override
  Widget build(BuildContext context) {
    final api = MockApi.instance;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('${L('Welcome', 'स्वागत है')}, ${api.displayName} 👋', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: kText)),
        const SizedBox(height: 2),
        Text(L('Here is your benefits & consent summary.', 'यह आपके लाभ एवं सहमति का सारांश है।'), style: const TextStyle(fontSize: 12, color: kMuted)),
        const SizedBox(height: 18),
        _sectionTitle(L('Status of Services', 'सेवाओं की स्थिति')),
        const SizedBox(height: 10),
        _statCard(
          icon: Icons.verified_outlined, chip: kBlueL, fg: kBlue,
          count: api.eligibleCount, label: L('Eligible Services', 'पात्र सेवाएं'),
          onView: () => onNavigate(1),
        ),
        const SizedBox(height: 10),
        _statCard(
          icon: Icons.groups_2_outlined, chip: kGreenL, fg: kGreen,
          count: api.availedCount, label: L('Total Services Availed', 'कुल प्राप्त सेवाएं'),
          onView: () => onNavigate(1),
        ),
        const SizedBox(height: 18),
        _sectionTitle(L('Status of Consents', 'सहमति की स्थिति')),
        const SizedBox(height: 10),
        _statCard(
          icon: Icons.fact_check_outlined, chip: kPurpleL, fg: kPurple,
          count: api.consentCount, label: L('Total Consent Submitted', 'कुल सहमति जमा'),
          onView: () => onNavigate(2),
        ),
        const SizedBox(height: 18),
        _sectionTitle(L('Quick Actions', 'त्वरित कार्य')),
        const SizedBox(height: 10),
        Row(children: [
          _quickAction(Icons.fact_check_outlined, L('Check\nEligibility', 'पात्रता\nजांचें'), kBlue, kBlueL, () => onNavigate(1)),
          const SizedBox(width: 10),
          _quickAction(Icons.folder_copy_outlined, L('View\nDocuments', 'दस्तावेज़\nदेखें'), kAmber, kAmberL, onDocs),
          const SizedBox(width: 10),
          _quickAction(Icons.insert_chart_outlined_rounded, L('View\nReports', 'रिपोर्ट\nदेखें'), kGreen, kGreenL, onReports),
        ]),
        const SizedBox(height: 18),
        _sectionTitle(L('Reports', 'रिपोर्ट')),
        const SizedBox(height: 10),
        Pressable(
          onTap: onReports,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [kInk, kInk2]),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [BoxShadow(color: kInk.withOpacity(0.18), blurRadius: 14, offset: const Offset(0, 5))],
            ),
            child: Row(children: [
              Container(width: 48, height: 48, decoration: BoxDecoration(color: Colors.white.withOpacity(0.15), borderRadius: BorderRadius.circular(14)), child: const Icon(Icons.insert_chart_rounded, color: Colors.white, size: 26)),
              const SizedBox(width: 14),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(L('Your Reports', 'आपकी रिपोर्ट'), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: Colors.white)),
                  const SizedBox(height: 2),
                  Text(L('${MockApi.instance.reportsForRole().length} reports available • benefits, consents, services', '${MockApi.instance.reportsForRole().length} रिपोर्ट उपलब्ध • लाभ, सहमति, सेवाएं'),
                      style: TextStyle(fontSize: 10.5, color: Colors.white.withOpacity(0.7), height: 1.4)),
                ]),
              ),
              const Icon(Icons.chevron_right_rounded, color: Colors.white, size: 22),
            ]),
          ),
        ),
        const SizedBox(height: 16),
        Center(child: Text('DoIT&C, Government of Rajasthan • smart.rajasthan.gov.in', style: const TextStyle(fontSize: 9, color: kMuted))),
      ]),
    );
  }

  Widget _statCard({required IconData icon, required Color chip, required Color fg, required int count, required String label, required VoidCallback onView}) {
    return Pressable(
      onTap: onView,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: kCard,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: kBorder),
          boxShadow: [BoxShadow(color: kInk.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 3))],
        ),
        child: Row(children: [
          Container(
            width: 52, height: 52,
            decoration: BoxDecoration(color: chip, borderRadius: BorderRadius.circular(14)),
            child: Icon(icon, color: fg, size: 26),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              CountUp(count, style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w900, color: kText, height: 1)),
              const SizedBox(height: 2),
              Text(label.toUpperCase(), style: const TextStyle(fontSize: 10.5, color: kMuted, fontWeight: FontWeight.w700, letterSpacing: 0.5)),
            ]),
          ),
          Row(children: [
            Text(L('View Details', 'विवरण'), style: TextStyle(fontSize: 11, color: fg, fontWeight: FontWeight.w800)),
            Icon(Icons.chevron_right_rounded, color: fg, size: 18),
          ]),
        ]),
      ),
    );
  }

  Widget _quickAction(IconData ico, String label, Color fg, Color bg, VoidCallback onTap) {
    return Expanded(
      child: Pressable(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
          decoration: BoxDecoration(color: kCard, borderRadius: BorderRadius.circular(14), border: Border.all(color: kBorder)),
          child: Column(children: [
            Container(width: 40, height: 40, decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12)), child: Icon(ico, color: fg, size: 21)),
            const SizedBox(height: 8),
            Text(label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: kText, height: 1.25)),
          ]),
        ),
      ),
    );
  }
}

// ─── SCHEMES & SERVICES (Eligible / Availed tabs) ─────────────────────────────
class SchemesScreen extends StatefulWidget {
  const SchemesScreen({super.key});
  @override
  State<SchemesScreen> createState() => _SchemesScreenState();
}

class _SchemesScreenState extends State<SchemesScreen> with SingleTickerProviderStateMixin {
  late TabController _tc;
  bool _sortByName = false; // false → by date

  @override
  void initState() {
    super.initState();
    _tc = TabController(length: 2, vsync: this);
    gHindi.addListener(_onLang);
  }

  @override
  void dispose() {
    _tc.dispose();
    gHindi.removeListener(_onLang);
    super.dispose();
  }

  void _onLang() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final api = MockApi.instance;
    final availed = [...api.availedServices];
    if (_sortByName) {
      availed.sort((a, b) => a['name']!.compareTo(b['name']!));
    }
    return Column(children: [
      Container(
        color: Colors.white,
        child: TabBar(
          controller: _tc,
          indicatorColor: kIndigo,
          indicatorWeight: 3,
          labelColor: kIndigo,
          unselectedLabelColor: kMuted,
          labelStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
          tabs: [
            Tab(text: L('Check Eligibility', 'पात्रता जांचें')),
            Tab(text: L('Availed Benefits', 'प्राप्त लाभ')),
          ],
        ),
      ),
      Expanded(
        child: TabBarView(controller: _tc, children: [
          // Eligible
          ListView(padding: const EdgeInsets.all(16), children: [
            _infoBanner(L('🎯 You are eligible for these services. Provide OTP consent to avail them.',
                '🎯 आप इन सेवाओं हेतु पात्र हैं। लाभ हेतु OTP सहमति दें।'), color: kBlueL, fg: kBlue),
            const SizedBox(height: 12),
            ...api.eligibleServices.map((s) => _eligibleCard(context, s)),
          ]),
          // Availed
          ListView(padding: const EdgeInsets.all(16), children: [
            Row(children: [
              Text(L('Sort by:', 'क्रमबद्ध:'), style: const TextStyle(fontSize: 11, color: kMuted, fontWeight: FontWeight.w700)),
              const SizedBox(width: 8),
              _sortChip(L('Date', 'तिथि'), !_sortByName, () => setState(() => _sortByName = false)),
              const SizedBox(width: 6),
              _sortChip(L('Name', 'नाम'), _sortByName, () => setState(() => _sortByName = true)),
            ]),
            const SizedBox(height: 12),
            ...availed.map((s) => _availedCard(s)),
          ]),
        ]),
      ),
    ]);
  }

  Widget _sortChip(String label, bool active, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        decoration: BoxDecoration(
          color: active ? kIndigo : kBg,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: active ? kIndigo : kBorder),
        ),
        child: Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: active ? Colors.white : kMuted)),
      ),
    );
  }

  Widget _eligibleCard(BuildContext context, Map<String, String> s) {
    return _accentCard(kBlue, Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(L(s['name']!, s['nameHi']!), style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: kText)),
              const SizedBox(height: 2),
              Text(L(s['nameHi']!, s['name']!), style: const TextStyle(fontSize: 10, color: kMuted)),
            ]),
          ),
          if (s['amount'] != '—') Text(s['amount']!, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: kIndigo)),
        ]),
        const SizedBox(height: 10),
        Wrap(spacing: 6, runSpacing: 6, children: [
          _pill(s['type']!, kBlueL, kBlue),
          _pill('🏛 ${s['dept']}', kBg, kMuted),
        ]),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: Pressable(
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => GiveConsentScreen(serviceName: s['name']!, serviceNameHi: s['nameHi']!))),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 11),
              alignment: Alignment.center,
              decoration: BoxDecoration(gradient: const LinearGradient(colors: [kIndigo, kInk2]), borderRadius: BorderRadius.circular(10)),
              child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                const Icon(Icons.lock_outline_rounded, color: Colors.white, size: 16),
                const SizedBox(width: 8),
                Text(L('Provide Consent', 'सहमति दें'), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 12.5)),
              ]),
            ),
          ),
        ),
      ]));
  }

  Widget _availedCard(Map<String, String> s) {
    return _accentCard(kGreen, Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(L(s['name']!, s['nameHi']!), style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: kText)),
              const SizedBox(height: 2),
              Text('🏛 ${s['dept']}', style: const TextStyle(fontSize: 10, color: kMuted)),
            ]),
          ),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text(s['amount']!, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: kGreen)),
            Container(
              margin: const EdgeInsets.only(top: 3),
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
              decoration: BoxDecoration(color: kGreenL, borderRadius: BorderRadius.circular(20)),
              child: Text(L('Disbursed', 'वितरित'), style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w800, color: kGreen)),
            ),
          ]),
        ]),
        const SizedBox(height: 10),
        Row(children: [
          _metaCol(L('Benefit Type', 'लाभ प्रकार'), s['type']!),
          _metaCol(L('Sanction Date', 'स्वीकृति तिथि'), s['date']!),
        ]),
      ]));
  }

  Widget _metaCol(String label, String val) {
    return Expanded(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label.toUpperCase(), style: const TextStyle(fontSize: 8.5, color: kMuted, fontWeight: FontWeight.w700, letterSpacing: 0.4)),
        const SizedBox(height: 1),
        Text(val, style: const TextStyle(fontSize: 11.5, color: kText, fontWeight: FontWeight.w700)),
      ]),
    );
  }
}

// ─── GIVE CONSENT (OTP stepper) ───────────────────────────────────────────────
class GiveConsentScreen extends StatefulWidget {
  const GiveConsentScreen({super.key, required this.serviceName, required this.serviceNameHi});
  final String serviceName;
  final String serviceNameHi;
  @override
  State<GiveConsentScreen> createState() => _GiveConsentScreenState();
}

class _GiveConsentScreenState extends State<GiveConsentScreen> {
  int _step = 1; // 0 send, 1 verify, 2 done
  bool _agreed = false;
  int _seconds = 806; // 13:26
  Timer? _timer;
  final _ctrls = List.generate(6, (_) => TextEditingController());
  final _nodes = List.generate(6, (_) => FocusNode());

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_seconds > 0) {
        setState(() => _seconds--);
      } else {
        t.cancel();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    for (final c in _ctrls) c.dispose();
    for (final n in _nodes) n.dispose();
    super.dispose();
  }

  void _verify() {
    if (!_agreed) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(L('Please accept the declaration to continue.', 'जारी रखने हेतु घोषणा स्वीकार करें।')),
        backgroundColor: kAmber,
        behavior: SnackBarBehavior.floating,
      ));
      return;
    }
    HapticFeedback.mediumImpact();
    setState(() => _step = 2);
  }

  String get _timerStr {
    final m = (_seconds ~/ 60).toString().padLeft(2, '0');
    final s = (_seconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(children: [
        _PortalHeader(title: L('Provide Consent', 'सहमति दें'), onBack: () => Navigator.pop(context)),
        Expanded(
          child: _step == 2
              ? _success()
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(18),
                  child: Column(children: [
                    _stepper(),
                    const SizedBox(height: 22),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(color: kCard, borderRadius: BorderRadius.circular(14), border: Border.all(color: kBorder)),
                      child: Column(children: [
                        Text(L('Enter the OTP we sent to your registered mobile number',
                            'अपने पंजीकृत मोबाइल नंबर पर भेजा गया OTP दर्ज करें'),
                            textAlign: TextAlign.center, style: const TextStyle(fontSize: 12, color: kMuted, height: 1.5)),
                        const SizedBox(height: 8),
                        Row(mainAxisAlignment: MainAxisAlignment.center, children: const [
                          Icon(Icons.smartphone_rounded, size: 15, color: kText),
                          SizedBox(width: 6),
                          Text('******8920', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: kText)),
                        ]),
                        const SizedBox(height: 18),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(6, (i) => Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 3),
                            child: SizedBox(
                              width: 42, height: 52,
                              child: TextField(
                                controller: _ctrls[i],
                                focusNode: _nodes[i],
                                maxLength: 1,
                                keyboardType: TextInputType.number,
                                textAlign: TextAlign.center,
                                onChanged: (v) {
                                  if (v.isNotEmpty && i < 5) _nodes[i + 1].requestFocus();
                                  if (v.isEmpty && i > 0) _nodes[i - 1].requestFocus();
                                },
                                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: kIndigo),
                                decoration: InputDecoration(
                                  counterText: '',
                                  filled: true,
                                  fillColor: kBg,
                                  contentPadding: EdgeInsets.zero,
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: kBorder, width: 1.5)),
                                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: kBorder, width: 1.5)),
                                  focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: kIndigo, width: 2)),
                                ),
                              ),
                            ),
                          )),
                        ),
                        const SizedBox(height: 16),
                        GestureDetector(
                          onTap: () => setState(() => _agreed = !_agreed),
                          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Icon(_agreed ? Icons.check_box_rounded : Icons.check_box_outline_blank_rounded, color: _agreed ? kIndigo : kMuted, size: 22),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                L('I, ${MockApi.instance.displayName}, hereby give my full and voluntary consent to avail "${widget.serviceName}".',
                                  'मैं, ${MockApi.instance.displayName}, "${widget.serviceNameHi}" का लाभ लेने हेतु अपनी पूर्ण एवं स्वैच्छिक सहमति देता/देती हूँ।'),
                                style: const TextStyle(fontSize: 11.5, color: kText, height: 1.5),
                              ),
                            ),
                          ]),
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          child: Pressable(
                            onTap: _verify,
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              alignment: Alignment.center,
                              decoration: BoxDecoration(gradient: const LinearGradient(colors: [kIndigo, kInk2]), borderRadius: BorderRadius.circular(12)),
                              child: Text(L('Verify & Submit Consent', 'सत्यापित करें एवं सहमति जमा करें'), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 13.5)),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(L("Didn't receive code?", 'कोड नहीं मिला?'), style: const TextStyle(fontSize: 11, color: kMuted)),
                        Text('${L('Resend OTP after', 'OTP पुनः भेजें')} - $_timerStr ${L('minutes', 'मिनट')}',
                            style: const TextStyle(fontSize: 11, color: kSaffron, fontWeight: FontWeight.w700)),
                      ]),
                    ),
                  ]),
                ),
        ),
      ]),
    );
  }

  Widget _stepper() {
    Widget node(int idx, String label) {
      final active = _step >= idx;
      return Column(children: [
        Container(
          width: 30, height: 30,
          decoration: BoxDecoration(color: active ? (idx < _step || _step == 2 ? kGreen : kIndigo) : kBorder, shape: BoxShape.circle),
          child: Center(
            child: (idx < _step)
                ? const Icon(Icons.check, color: Colors.white, size: 16)
                : Text('${idx + 1}', style: TextStyle(color: active ? Colors.white : kMuted, fontWeight: FontWeight.w800, fontSize: 13)),
          ),
        ),
        const SizedBox(height: 5),
        Text(label, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: active ? kText : kMuted)),
      ]);
    }

    Widget line(bool on) => Expanded(child: Container(height: 2, margin: const EdgeInsets.only(bottom: 18), color: on ? kIndigo : kBorder));

    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      node(0, L('Send OTP', 'OTP भेजें')),
      line(_step >= 1),
      node(1, L('Verify OTP', 'OTP सत्यापित')),
      line(_step >= 2),
      node(2, L('Consent', 'सहमति')),
    ]);
  }

  Widget _success() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeOutBack,
            builder: (_, v, child) => Transform.scale(scale: v, child: child),
            child: Container(
              width: 90, height: 90,
              decoration: const BoxDecoration(color: kGreenL, shape: BoxShape.circle),
              child: const Icon(Icons.check_circle_rounded, color: kGreen, size: 60),
            ),
          ),
          const SizedBox(height: 18),
          Text(L('Consent Submitted', 'सहमति जमा हुई'), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: kText)),
          const SizedBox(height: 6),
          Text(
            L('Your consent for "${widget.serviceName}" has been recorded successfully. You will be notified once processed.',
              '"${widget.serviceNameHi}" हेतु आपकी सहमति सफलतापूर्वक दर्ज की गई है। प्रोसेस होने पर आपको सूचित किया जाएगा।'),
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12.5, color: kMuted, height: 1.6),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(color: kBg, borderRadius: BorderRadius.circular(10), border: Border.all(color: kBorder)),
            child: Text('${L('Reference', 'संदर्भ')}: SMART-CNS-2026-${widget.serviceName.hashCode.abs() % 90000 + 10000}',
                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: kText)),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: Pressable(
              onTap: () => Navigator.pop(context),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 14),
                alignment: Alignment.center,
                decoration: BoxDecoration(gradient: const LinearGradient(colors: [kIndigo, kInk2]), borderRadius: BorderRadius.circular(12)),
                child: Text(L('Back to Services', 'सेवाओं पर वापस'), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 14)),
              ),
            ),
          ),
        ]),
      ),
    );
  }
}

// ─── CONSENT MANAGEMENT (View All Consents) ───────────────────────────────────
class ConsentsScreen extends StatelessWidget {
  const ConsentsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final list = MockApi.instance.consents;
    return ListView(padding: const EdgeInsets.all(16), children: [
      _infoBanner(L('📋 All consents you have provided for services & schemes.',
          '📋 सेवाओं एवं योजनाओं हेतु दी गई आपकी सभी सहमति।')),
      const SizedBox(height: 12),
      ...list.map((c) => Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: kCard, borderRadius: BorderRadius.circular(14), border: Border.all(color: kBorder), boxShadow: [BoxShadow(color: kInk.withOpacity(0.04), blurRadius: 8, offset: const Offset(0, 2))]),
            child: Row(children: [
              Container(width: 44, height: 44, decoration: BoxDecoration(color: kPurpleL, borderRadius: BorderRadius.circular(12)), child: const Icon(Icons.verified_user_outlined, color: kPurple, size: 22)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(L(c['service']!, c['serviceHi']!), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: kText)),
                  const SizedBox(height: 2),
                  Text('${L('Consent date', 'सहमति तिथि')}: ${c['date']}', style: const TextStyle(fontSize: 10.5, color: kMuted)),
                ]),
              ),
              _statusBadge(c['status']!),
            ]),
          )),
    ]);
  }
}

// ─── DOCUMENTS ────────────────────────────────────────────────────────────────
class DocumentsScreen extends StatelessWidget {
  const DocumentsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final docs = MockApi.instance.documents;
    return Scaffold(
      body: Column(children: [
        _PortalHeader(title: L('View Documents', 'दस्तावेज़ देखें'), onBack: () => Navigator.pop(context)),
        Expanded(
          child: ListView(padding: const EdgeInsets.all(16), children: [
            _infoBanner(L('📂 Documents related to your availed schemes & services.',
                '📂 आपकी प्राप्त योजनाओं एवं सेवाओं से संबंधित दस्तावेज़।'), color: kAmberL, fg: kAmber),
            const SizedBox(height: 12),
            ...docs.map((d) => Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(color: kCard, borderRadius: BorderRadius.circular(14), border: Border.all(color: kBorder)),
                  child: Row(children: [
                    Container(width: 46, height: 46, decoration: BoxDecoration(color: kAmberL, borderRadius: BorderRadius.circular(12)), child: const Icon(Icons.description_rounded, color: kAmber, size: 24)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(L(d['name']!, d['nameHi']!), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: kText)),
                        const SizedBox(height: 2),
                        Text('${d['dept']} • ${d['date']}', style: const TextStyle(fontSize: 10.5, color: kMuted)),
                      ]),
                    ),
                    Pressable(
                      onTap: () => ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                        content: Text(L('Downloading ${d['name']}…', '${d['nameHi']} डाउनलोड हो रहा है…')),
                        backgroundColor: kIndigo,
                        behavior: SnackBarBehavior.floating,
                      )),
                      child: Container(width: 38, height: 38, decoration: BoxDecoration(color: kIndigo, borderRadius: BorderRadius.circular(10)), child: const Icon(Icons.download_rounded, color: Colors.white, size: 19)),
                    ),
                  ]),
                )),
          ]),
        ),
      ]),
    );
  }
}

// ─── REPORTS (RBAC-scoped) ────────────────────────────────────────────────────
// Category → icon/colour mapping (kept in the UI layer so mock_data stays
// framework-free).
({IconData icon, Color fg, Color bg}) _reportMeta(String category) => switch (category) {
      'benefits' => (icon: Icons.account_balance_wallet_rounded, fg: kGreen, bg: kGreenL),
      'consent' => (icon: Icons.fact_check_rounded, fg: kPurple, bg: kPurpleL),
      'services' => (icon: Icons.workspace_premium_rounded, fg: kBlue, bg: kBlueL),
      'documents' => (icon: Icons.folder_copy_rounded, fg: kAmber, bg: kAmberL),
      'activity' => (icon: Icons.history_rounded, fg: kIndigo, bg: kIndigoL),
      _ => (icon: Icons.insert_chart_rounded, fg: kIndigo, bg: kIndigoL),
    };

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final api = MockApi.instance;
    final role = api.currentRole;
    final reports = api.reportsForRole();
    return Scaffold(
      body: Column(children: [
        _PortalHeader(title: L('Reports', 'रिपोर्ट'), onBack: () => Navigator.pop(context)),
        Expanded(
          child: ListView(padding: const EdgeInsets.all(16), children: [
            _infoBanner(L('📊 Reports available to you, scoped to your role. Tap any report to view or download.',
                '📊 आपकी भूमिका के अनुसार उपलब्ध रिपोर्ट। देखने या डाउनलोड करने हेतु किसी भी रिपोर्ट पर टैप करें।')),
            const SizedBox(height: 12),
            // RBAC indicator
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(color: kIndigoL, borderRadius: BorderRadius.circular(12), border: Border.all(color: kIndigo.withOpacity(0.15))),
              child: Row(children: [
                const Icon(Icons.shield_outlined, size: 18, color: kIndigo),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(L('Access level', 'पहुँच स्तर'),
                      style: const TextStyle(fontSize: 11.5, color: kIndigo, fontWeight: FontWeight.w700)),
                ),
                _pill(L(role.en, role.hi), kIndigo, Colors.white),
              ]),
            ),
            const SizedBox(height: 14),
            _sectionTitle(L('Available Reports', 'उपलब्ध रिपोर्ट')),
            const SizedBox(height: 10),
            ...reports.map((r) => _reportCard(context, r)),
            const SizedBox(height: 8),
            Center(child: Text('DoIT&C, Government of Rajasthan • smart.rajasthan.gov.in', style: const TextStyle(fontSize: 9, color: kMuted))),
          ]),
        ),
      ]),
    );
  }

  Widget _reportCard(BuildContext context, ReportDef r) {
    final m = _reportMeta(r.category);
    final api = MockApi.instance;
    return Pressable(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ReportDetailScreen(report: r))),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: kCard,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: kBorder),
          boxShadow: [BoxShadow(color: kInk.withOpacity(0.05), blurRadius: 8, offset: const Offset(0, 2))],
        ),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(width: 46, height: 46, decoration: BoxDecoration(color: m.bg, borderRadius: BorderRadius.circular(12)), child: Icon(m.icon, color: m.fg, size: 24)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(L(r.titleEn, r.titleHi), style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: kText, height: 1.25)),
              const SizedBox(height: 3),
              Text(L(r.descEn, r.descHi), style: const TextStyle(fontSize: 11, color: kMuted, height: 1.4)),
              const SizedBox(height: 8),
              Row(children: [
                Flexible(child: _pill(L(api.reportMetricEn(r.id), api.reportMetricHi(r.id)), m.bg, m.fg)),
                const SizedBox(width: 8),
                const Icon(Icons.event_note_rounded, size: 12, color: kMuted),
                const SizedBox(width: 3),
                Text(r.period, style: const TextStyle(fontSize: 10, color: kMuted)),
              ]),
            ]),
          ),
          const Icon(Icons.chevron_right_rounded, color: kMuted, size: 20),
        ]),
      ),
    );
  }
}

class ReportDetailScreen extends StatelessWidget {
  const ReportDetailScreen({super.key, required this.report});
  final ReportDef report;

  @override
  Widget build(BuildContext context) {
    final m = _reportMeta(report.category);
    final api = MockApi.instance;
    return Scaffold(
      body: Column(children: [
        _PortalHeader(title: L(report.titleEn, report.titleHi), onBack: () => Navigator.pop(context)),
        Expanded(
          child: ListView(padding: const EdgeInsets.all(16), children: [
            // Report summary header
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [m.bg, kCard]),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: kBorder),
              ),
              child: Row(children: [
                Container(width: 50, height: 50, decoration: BoxDecoration(color: kCard, borderRadius: BorderRadius.circular(14), border: Border.all(color: m.fg.withOpacity(0.3))), child: Icon(m.icon, color: m.fg, size: 26)),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(L(report.titleEn, report.titleHi), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: kText, height: 1.25)),
                    const SizedBox(height: 4),
                    Text('${L('Beneficiary', 'लाभार्थी')}: ${api.displayName}  •  ${report.period}', style: const TextStyle(fontSize: 10.5, color: kMuted)),
                  ]),
                ),
              ]),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Text(L(api.reportMetricEn(report.id), api.reportMetricHi(report.id)),
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w900, color: m.fg)),
            ),
            const SizedBox(height: 6),
            ..._rows(context),
            const SizedBox(height: 14),
            Pressable(
              onTap: () => ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                content: Text(L('Generating PDF of ${report.titleEn}…', '${report.titleHi} की PDF बन रही है…')),
                backgroundColor: kIndigo,
                behavior: SnackBarBehavior.floating,
              )),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 14),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [kIndigo, kInk2]),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [BoxShadow(color: kIndigo.withOpacity(0.3), blurRadius: 12, offset: const Offset(0, 4))],
                ),
                child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  const Icon(Icons.download_rounded, color: Colors.white, size: 18),
                  const SizedBox(width: 8),
                  Text(L('Download Report (PDF)', 'रिपोर्ट डाउनलोड करें (PDF)'), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 13)),
                ]),
              ),
            ),
            const SizedBox(height: 8),
            Center(child: Text(L('This is a system-generated report. No signature required.', 'यह सिस्टम-जनित रिपोर्ट है। हस्ताक्षर आवश्यक नहीं।'), textAlign: TextAlign.center, style: const TextStyle(fontSize: 9.5, color: kMuted))),
          ]),
        ),
      ]),
    );
  }

  List<Widget> _rows(BuildContext context) {
    final api = MockApi.instance;
    switch (report.category) {
      case 'benefits':
        return api.availedServices.map((s) => _accentCard(kGreen, Row(children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(L(s['name']!, s['nameHi']!), style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: kText)),
                  const SizedBox(height: 3),
                  Text('${s['type']} • ${s['dept']} • ${s['date']}', style: const TextStyle(fontSize: 10, color: kMuted)),
                ]),
              ),
              const SizedBox(width: 8),
              Text(s['amount']!, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w900, color: kGreen)),
            ]))).toList();
      case 'consent':
        return api.consents.map((c) => _accentCard(kPurple, Row(children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(L(c['service']!, c['serviceHi']!), style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: kText)),
                  const SizedBox(height: 3),
                  Text('${L('Submitted', 'जमा')}: ${c['date']}', style: const TextStyle(fontSize: 10, color: kMuted)),
                ]),
              ),
              const SizedBox(width: 8),
              _statusBadge(c['status']!),
            ]))).toList();
      case 'services':
        return [
          Padding(padding: const EdgeInsets.symmetric(vertical: 6), child: _sectionTitle(L('Availed (${api.availedCount})', 'प्राप्त (${api.availedCount})'))),
          ...api.availedServices.map((s) => _accentCard(kGreen, Row(children: [
                const Icon(Icons.check_circle_rounded, color: kGreen, size: 18),
                const SizedBox(width: 10),
                Expanded(child: Text(L(s['name']!, s['nameHi']!), style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: kText))),
              ]))),
          Padding(padding: const EdgeInsets.symmetric(vertical: 6), child: _sectionTitle(L('Eligible (${api.eligibleCount})', 'पात्र (${api.eligibleCount})'))),
          ...api.eligibleServices.map((s) => _accentCard(kBlue, Row(children: [
                const Icon(Icons.radio_button_unchecked_rounded, color: kBlue, size: 18),
                const SizedBox(width: 10),
                Expanded(child: Text(L(s['name']!, s['nameHi']!), style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: kText))),
              ]))),
        ];
      case 'documents':
        return api.documents.map((d) => _accentCard(kAmber, Row(children: [
              const Icon(Icons.description_rounded, color: kAmber, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(L(d['name']!, d['nameHi']!), style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: kText)),
                  const SizedBox(height: 2),
                  Text('${d['dept']} • ${d['date']}', style: const TextStyle(fontSize: 10, color: kMuted)),
                ]),
              ),
            ]))).toList();
      case 'activity':
        return api.notifications.map((n) => _accentCard(kIndigo, Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(L(n['msg']!, n['msgHi']!), style: const TextStyle(fontSize: 12, color: kText, height: 1.45, fontWeight: FontWeight.w600)),
              const SizedBox(height: 5),
              Row(children: [
                const Icon(Icons.schedule_rounded, size: 12, color: kMuted),
                const SizedBox(width: 4),
                Text(n['date']!, style: const TextStyle(fontSize: 10, color: kMuted)),
              ]),
            ]))).toList();
      default:
        return [];
    }
  }
}

// ─── NOTIFICATIONS ────────────────────────────────────────────────────────────
class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final list = MockApi.instance.notifications;
    return ListView(padding: const EdgeInsets.all(16), children: [
      _infoBanner(L('🔔 Updates on your schemes, services & consents.',
          '🔔 आपकी योजनाओं, सेवाओं एवं सहमति की अद्यतन सूचनाएं।')),
      const SizedBox(height: 12),
      ...list.map((n) => Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: kCard, borderRadius: BorderRadius.circular(14), border: Border.all(color: kBorder)),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Container(width: 38, height: 38, decoration: BoxDecoration(color: kIndigoL, borderRadius: BorderRadius.circular(10)), child: const Icon(Icons.notifications_active_rounded, color: kIndigo, size: 19)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(L(n['msg']!, n['msgHi']!), style: const TextStyle(fontSize: 12, color: kText, height: 1.5, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 6),
                  Row(children: [
                    const Icon(Icons.schedule_rounded, size: 12, color: kMuted),
                    const SizedBox(width: 4),
                    Text(n['date']!, style: const TextStyle(fontSize: 10, color: kMuted)),
                    const SizedBox(width: 10),
                    const Icon(Icons.smartphone_rounded, size: 12, color: kMuted),
                    const SizedBox(width: 4),
                    Text(n['mobile']!, style: const TextStyle(fontSize: 10, color: kMuted)),
                  ]),
                ]),
              ),
            ]),
          )),
    ]);
  }
}

// ─── PROFILE ──────────────────────────────────────────────────────────────────
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final p = MockApi.instance.profile;
    return ListView(padding: EdgeInsets.zero, children: [
      Container(
        decoration: const BoxDecoration(gradient: LinearGradient(colors: [kInk, kInk2])),
        padding: const EdgeInsets.symmetric(vertical: 22),
        child: Column(children: [
          Container(
            width: 74, height: 74,
            decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle, border: Border.all(color: kBrand, width: 3)),
            child: Center(child: Text(p['fullEn']![0], style: const TextStyle(color: kInk, fontSize: 34, fontWeight: FontWeight.w900))),
          ),
          const SizedBox(height: 10),
          Text(L(p['fullEn']!, p['fullHi']!), style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w900)),
          const SizedBox(height: 2),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
            decoration: BoxDecoration(color: Colors.white.withOpacity(0.18), borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.white.withOpacity(0.3))),
            child: const Text('CITIZEN', style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w800, letterSpacing: 2)),
          ),
        ]),
      ),
      Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _sectionTitle(L('Personal Details', 'व्यक्तिगत विवरण')),
          const SizedBox(height: 10),
          _detailCard([
            _detailRow(L('Full Name', 'पूरा नाम'), L(p['fullEn']!, p['fullHi']!)),
            _detailRow(L("Father's Name", 'पिता का नाम'), L(p['fatherEn']!, p['fatherHi']!)),
            _detailRow(L("Mother's Name", 'माता का नाम'), L(p['motherEn']!, p['motherHi']!)),
            _detailRow(L('Gender', 'लिंग'), L(p['genderEn']!, p['genderHi']!)),
            _detailRow(L('Mobile Number', 'मोबाइल नंबर'), p['mobile']!),
            _detailRow(L('District', 'जिला'), p['district']!, last: true),
          ]),
          const SizedBox(height: 16),
          _sectionTitle(L('Linked IDs', 'लिंक की गई आईडी')),
          const SizedBox(height: 10),
          _detailCard([
            _detailRow(L('Jan Aadhaar ID', 'जन आधार आईडी'), p['janAadhaar']!),
            _detailRow(L('Jan Member ID', 'जन सदस्य आईडी'), p['janMember']!),
            _detailRow(L('Raj SSO ID', 'राज SSO आईडी'), p['sso']!, last: true),
          ]),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: Pressable(
              onTap: () => Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const LoginScreen()), (r) => false),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 13),
                alignment: Alignment.center,
                decoration: BoxDecoration(color: kCard, borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFE5B4B4))),
                child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  const Icon(Icons.logout_rounded, color: Color(0xFFC0392B), size: 18),
                  const SizedBox(width: 8),
                  Text(L('Logout', 'लॉग आउट'), style: const TextStyle(color: Color(0xFFC0392B), fontWeight: FontWeight.w800, fontSize: 13)),
                ]),
              ),
            ),
          ),
        ]),
      ),
    ]);
  }
}

// ─── SHARED HELPERS ───────────────────────────────────────────────────────────
Widget _sectionTitle(String text) {
  return Row(children: [
    Container(width: 4, height: 16, decoration: BoxDecoration(color: kIndigo, borderRadius: BorderRadius.circular(2))),
    const SizedBox(width: 8),
    Text(text, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: kText)),
  ]);
}

// A rounded white card with a coloured left-accent stripe. Uses ClipRRect +
// a stripe instead of a multi-colour Border (which is illegal with borderRadius).
Widget _accentCard(Color accent, Widget child) {
  return Container(
    margin: const EdgeInsets.only(bottom: 12),
    decoration: BoxDecoration(
      color: kCard,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: kBorder),
      boxShadow: [BoxShadow(color: kInk.withOpacity(0.05), blurRadius: 8, offset: const Offset(0, 2))],
    ),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(13),
      child: IntrinsicHeight(
        child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Container(width: 4, color: accent),
          Expanded(child: Padding(padding: const EdgeInsets.all(14), child: child)),
        ]),
      ),
    ),
  );
}

Widget _infoBanner(String text, {Color color = kIndigoL, Color fg = kIndigo}) {
  return ClipRRect(
    borderRadius: BorderRadius.circular(10),
    child: IntrinsicHeight(
      child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Container(width: 3, color: fg),
        Expanded(
          child: Container(
            color: color,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Text(text, style: TextStyle(fontSize: 11.5, color: fg, height: 1.5, fontWeight: FontWeight.w600)),
          ),
        ),
      ]),
    ),
  );
}

Widget _pill(String text, Color bg, Color fg) {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
    child: Text(text, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: fg)),
  );
}

Widget _statusBadge(String status) {
  Color bg, fg;
  if (status == 'Approved') {
    bg = kGreenL;
    fg = kGreen;
  } else if (status == 'Processing') {
    bg = kAmberL;
    fg = kAmber;
  } else {
    bg = kBlueL;
    fg = kBlue;
  }
  final label = status == 'Approved'
      ? L('Approved', 'स्वीकृत')
      : status == 'Processing'
          ? L('Processing', 'प्रक्रियाधीन')
          : status == 'Submitted'
              ? L('Submitted', 'जमा')
              : status;
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
    decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
    child: Text(label, style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w800, color: fg)),
  );
}

Widget _detailCard(List<Widget> rows) {
  return Container(
    decoration: BoxDecoration(color: kCard, borderRadius: BorderRadius.circular(14), border: Border.all(color: kBorder), boxShadow: [BoxShadow(color: kInk.withOpacity(0.04), blurRadius: 8)]),
    child: Column(children: rows),
  );
}

Widget _detailRow(String key, String val, {bool last = false, Color? valColor}) {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
    decoration: BoxDecoration(border: last ? null : const Border(bottom: BorderSide(color: kBorder))),
    child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Flexible(child: Text(key, style: const TextStyle(fontSize: 11.5, color: kMuted, fontWeight: FontWeight.w600))),
      const SizedBox(width: 12),
      Flexible(child: Text(val, textAlign: TextAlign.right, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: valColor ?? kText))),
    ]),
  );
}
