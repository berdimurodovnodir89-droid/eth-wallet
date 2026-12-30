import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

// ======================= RANGLAR =======================
const cBg = Color(0xFF05030E);
const cBg2 = Color(0xFF0D0620);
const cCard = Color(0xFF1A0E38);
const cCard2 = Color(0xFF241350);
const cPurple = Color(0xFF7B2FF7);
const cPurpleBright = Color(0xFFB06BFF);
const cTxtDim = Color(0xFF9A86C7);
const double kPerTap = 0.0001;
const double kEthPrice = 3400;
const String kAccessCode = '7275';

// ======================= STORE =======================
class Store {
  static final Store I = Store._();
  Store._();

  double balance = 0;
  String name = '', surname = '', phone = '', passport = '', pin = '', avatar = '';
  List<Map<String, String>> cards = [];
  int sel = 0;
  List<Map<String, String>> tx = [];

  Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    final s = p.getString('ethwallet');
    if (s != null) {
      final m = jsonDecode(s);
      balance = (m['balance'] ?? 0).toDouble();
      name = m['name'] ?? ''; surname = m['surname'] ?? '';
      phone = m['phone'] ?? ''; passport = m['passport'] ?? '';
      pin = m['pin'] ?? ''; avatar = m['avatar'] ?? '';
      sel = m['sel'] ?? 0;
      cards = (m['cards'] as List? ?? []).map((e) => Map<String, String>.from(e)).toList();
      tx = (m['tx'] as List? ?? []).map((e) => Map<String, String>.from(e)).toList();
    }
  }

  Future<void> save() async {
    final p = await SharedPreferences.getInstance();
    await p.setString('ethwallet', jsonEncode({
      'balance': balance, 'name': name, 'surname': surname, 'phone': phone,
      'passport': passport, 'pin': pin, 'avatar': avatar, 'sel': sel,
      'cards': cards, 'tx': tx,
    }));
  }

  bool get loggedIn => name.isNotEmpty && pin.isNotEmpty;
  String get fmt => balance.toStringAsFixed(4);
  String get usd => (balance * kEthPrice).toStringAsFixed(2);
}

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const EthApp());
}

class EthApp extends StatelessWidget {
  const EthApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ETH Wallet',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: cBg,
        fontFamily: 'SF Pro Display',
        colorScheme: const ColorScheme.dark(primary: cPurple),
      ),
      home: const Boot(),
    );
  }
}

class Boot extends StatefulWidget {
  const Boot({super.key});
  @override
  State<Boot> createState() => _BootState();
}

class _BootState extends State<Boot> {
  bool ready = false;
  @override
  void initState() {
    super.initState();
    Store.I.load().then((_) => setState(() => ready = true));
  }

  @override
  Widget build(BuildContext context) {
    if (!ready) return const Scaffold(body: Center(child: CircularProgressIndicator(color: cPurple)));
    return Store.I.loggedIn ? const HomeScreen() : const RegisterScreen();
  }
}

// ======================= UMUMIY WIDGETLAR =======================
Widget bgGradient(Widget child) {
  return Container(
    decoration: const BoxDecoration(
      gradient: RadialGradient(
        center: Alignment.topCenter, radius: 1.3,
        colors: [Color(0xFF1A0B3A), Color(0xFF0A0520), cBg],
        stops: [0, .45, 1],
      ),
    ),
    child: child,
  );
}

InputDecoration dec(String hint, {Widget? icon}) => InputDecoration(
  hintText: hint,
  hintStyle: const TextStyle(color: Color(0xFF6B5A92), fontWeight: FontWeight.w500),
  prefixIcon: icon,
  filled: true,
  fillColor: cCard,
  contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide(color: cPurple.withOpacity(.3))),
  focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: const BorderSide(color: cPurpleBright, width: 1.5)),
);

Widget bigBtn(String text, VoidCallback onTap, {bool enabled = true}) {
  return Opacity(
    opacity: enabled ? 1 : .45,
    child: GestureDetector(
      onTap: enabled ? onTap : null,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 19),
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [Color(0xFF9D4BFF), Color(0xFF6A1FE0)]),
          borderRadius: BorderRadius.circular(22),
          boxShadow: [BoxShadow(color: cPurple.withOpacity(.5), blurRadius: 24, offset: const Offset(0, 8))],
        ),
        child: Text(text, textAlign: TextAlign.center, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800, color: Colors.white)),
      ),
    ),
  );
}

void toast(BuildContext c, String msg) {
  ScaffoldMessenger.of(c).showSnackBar(SnackBar(
    content: Text(msg, textAlign: TextAlign.center),
    backgroundColor: const Color(0xFF2A1655),
    behavior: SnackBarBehavior.floating,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    duration: const Duration(milliseconds: 1600),
  ));
}

// ======================= RO'YXATDAN O'TISH =======================
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final name = TextEditingController(), surname = TextEditingController(),
      phone = TextEditingController(), pser = TextEditingController(),
      pnum = TextEditingController(), pin = TextEditingController();
  String err = '';

  void register() {
    final n = name.text.trim(), s = surname.text.trim(), ph = phone.text.trim();
    final ps = pser.text.trim().toUpperCase(), pn = pnum.text.trim(), pc = pin.text.trim();
    if (n.isEmpty || s.isEmpty || ph.replaceAll(RegExp(r'\D'), '').length < 9 ||
        ps.length < 2 || pn.length < 7) {
      setState(() => err = "Barcha maydonlarni to'g'ri to'ldiring");
      return;
    }
    if (!RegExp(r'^\d{4}$').hasMatch(pc)) {
      setState(() => err = "PIN 4 ta raqamdan iborat bo'lishi kerak");
      return;
    }
    Store.I..name = n..surname = s..phone = ph..passport = ps + pn..pin = pc;
    Store.I.save();
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const HomeScreen()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: bgGradient(SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(26, 10, 26, 30),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Center(child: SizedBox(width: 100, height: 100, child: Image.asset('assets/logo.png'))),
            const SizedBox(height: 16),
            const Text('Hisob yaratish', textAlign: TextAlign.center, style: TextStyle(fontSize: 27, fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            const Text("Hamyonga kirish uchun ma'lumotlarni to'ldiring", textAlign: TextAlign.center, style: TextStyle(color: cTxtDim, fontWeight: FontWeight.w600)),
            const SizedBox(height: 22),
            _lbl('Ism'), TextField(controller: name, decoration: dec('Ismingizni kiriting'), style: _s),
            const SizedBox(height: 14),
            _lbl('Familiya'), TextField(controller: surname, decoration: dec('Familiyangizni kiriting'), style: _s),
            const SizedBox(height: 14),
            _lbl('Telefon raqami'), TextField(controller: phone, keyboardType: TextInputType.phone, decoration: dec('+998 90 123 45 67'), style: _s),
            const SizedBox(height: 14),
            _lbl('Pasport ID'),
            Row(children: [
              SizedBox(width: 90, child: TextField(controller: pser, textCapitalization: TextCapitalization.characters, maxLength: 2, textAlign: TextAlign.center, decoration: dec('AA').copyWith(counterText: ''), style: _s)),
              const SizedBox(width: 12),
              Expanded(child: TextField(controller: pnum, keyboardType: TextInputType.number, maxLength: 7, inputFormatters: [FilteringTextInputFormatter.digitsOnly], decoration: dec('1234567').copyWith(counterText: ''), style: _s)),
            ]),
            const SizedBox(height: 14),
            _lbl("PIN-kod o'ylab toping (4 raqam)"),
            TextField(controller: pin, keyboardType: TextInputType.number, obscureText: true, maxLength: 4, inputFormatters: [FilteringTextInputFormatter.digitsOnly], decoration: dec('••••').copyWith(counterText: ''), style: _s),
            if (err.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 12), child: Text(err, textAlign: TextAlign.center, style: const TextStyle(color: Color(0xFFFF6B9D), fontWeight: FontWeight.w600))),
            const SizedBox(height: 20),
            bigBtn('Kirish', register),
          ]),
        ),
      )),
    );
  }

  final _s = const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w600);
  Widget _lbl(String t) => Padding(padding: const EdgeInsets.only(left: 6, bottom: 8), child: Text(t, style: const TextStyle(color: cTxtDim, fontWeight: FontWeight.w700, fontSize: 13)));
}

// ======================= ASOSIY (TAP) =======================
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  int tab = 0;
  late AnimationController _ac;
  @override
  void initState() {
    super.initState();
    _ac = AnimationController(vsync: this, duration: const Duration(milliseconds: 400), lowerBound: 0, upperBound: 1);
  }
  @override
  void dispose() { _ac.dispose(); super.dispose(); }

  void tapCoin() {
    setState(() => Store.I.balance = double.parse((Store.I.balance + kPerTap).toStringAsFixed(4)));
    Store.I.save();
    _ac.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: bgGradient(SafeArea(child: tab == 0 ? _home() : const ProfileBody())),
      bottomNavigationBar: _nav(),
    );
  }

  Widget _home() {
    final s = Store.I;
    return Column(children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(22, 6, 22, 0),
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          _iconBtn(Icons.settings, () => push(const SettingsScreen())),
          GestureDetector(
            onTap: () => push(const CodeScreen(mode: 'access')),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
              decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF311A66), Color(0xFF1E1142)]), borderRadius: BorderRadius.circular(18), border: Border.all(color: cPurpleBright.withOpacity(.4)), boxShadow: [BoxShadow(color: cPurple.withOpacity(.4), blurRadius: 16)]),
              child: const Row(children: [Icon(Icons.account_balance_wallet_outlined, size: 20, color: Color(0xFFD7C3FF)), SizedBox(width: 8), Text('Yechib olish', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)), SizedBox(width: 4), Icon(Icons.chevron_right, size: 18)]),
            ),
          ),
        ]),
      ),
      const SizedBox(height: 24),
      Text(s.fmt, style: const TextStyle(fontSize: 54, fontWeight: FontWeight.w800)),
      Text('≈ \$${s.usd}', style: const TextStyle(fontSize: 21, color: cTxtDim, fontWeight: FontWeight.w600)),
      Expanded(
        child: Center(
          child: GestureDetector(
            onTap: tapCoin,
            child: AnimatedBuilder(
              animation: _ac,
              builder: (_, child) {
                final sc = 1 + (_ac.value < .3 ? _ac.value / .3 * .12 : (1 - (_ac.value - .3) / .7) * .12);
                return Transform.scale(scale: sc, child: child);
              },
              child: Container(
                width: 230, height: 230,
                decoration: BoxDecoration(shape: BoxShape.circle, boxShadow: [BoxShadow(color: cPurple.withOpacity(.6), blurRadius: 50, spreadRadius: 6)]),
                child: Image.asset('assets/logo.png'),
              ),
            ),
          ),
        ),
      ),
      const Padding(padding: EdgeInsets.only(bottom: 10), child: Text('Ishlab topish uchun tanga ustiga bosing', style: TextStyle(color: cTxtDim, fontWeight: FontWeight.w600, fontSize: 14))),
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
        child: Row(children: [
          _action(Icons.send, 'Yuborish'), const SizedBox(width: 12),
          _action(Icons.south, 'Qabul qilish'), const SizedBox(width: 12),
          _action(Icons.swap_horiz, 'Almashtirish'), const SizedBox(width: 12),
          _action(Icons.shopping_cart_outlined, 'Sotib olish'),
        ]),
      ),
    ]);
  }

  Widget _action(IconData i, String t) => Expanded(
    child: GestureDetector(
      onTap: () => toast(context, '«$t» funksiyasi tez orada'),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 4),
        decoration: BoxDecoration(gradient: const LinearGradient(colors: [cCard2, Color(0xFF160C33)]), borderRadius: BorderRadius.circular(20), border: Border.all(color: cPurple.withOpacity(.3))),
        child: Column(children: [Icon(i, color: const Color(0xFFC9B3FF), size: 24), const SizedBox(height: 8), Text(t, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600))]),
      ),
    ),
  );

  Widget _nav() => Container(
    decoration: const BoxDecoration(border: Border(top: BorderSide(color: Color(0x33825CDC)))),
    padding: const EdgeInsets.only(top: 10, bottom: 24),
    child: Row(children: [
      _navItem(Icons.home_filled, 'Asosiy', 0),
      _navItem(Icons.person, 'Profil', 1),
    ]),
  );

  Widget _navItem(IconData i, String t, int idx) => Expanded(
    child: GestureDetector(
      onTap: () => setState(() => tab = idx),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Icon(i, color: tab == idx ? cPurpleBright : cTxtDim),
        const SizedBox(height: 4),
        Text(t, style: TextStyle(color: tab == idx ? cPurpleBright : cTxtDim, fontSize: 12, fontWeight: FontWeight.w600)),
      ]),
    ),
  );

  void push(Widget w) => Navigator.push(context, MaterialPageRoute(builder: (_) => w)).then((_) => setState(() {}));
}

Widget _iconBtn(IconData i, VoidCallback onTap) => GestureDetector(
  onTap: onTap,
  child: Container(width: 50, height: 50, decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF2A1657), cBg2]), borderRadius: BorderRadius.circular(16), border: Border.all(color: cPurple.withOpacity(.35)), boxShadow: [BoxShadow(color: cPurple.withOpacity(.4), blurRadius: 14)]), child: Icon(i, color: const Color(0xFFC9B3FF))),
);

// ======================= PROFIL =======================
class ProfileBody extends StatefulWidget {
  const ProfileBody({super.key});
  @override
  State<ProfileBody> createState() => _ProfileBodyState();
}

class _ProfileBodyState extends State<ProfileBody> {
  final picker = ImagePicker();
  Future<void> pick() async {
    try {
      final x = await picker.pickImage(source: ImageSource.gallery, imageQuality: 70);
      if (x != null) { Store.I.avatar = x.path; await Store.I.save(); setState(() {}); }
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final s = Store.I;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 6, 20, 20),
      child: Column(children: [
        const SizedBox(height: 6),
        const Text('Profil', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
        const SizedBox(height: 16),
        Stack(alignment: Alignment.bottomRight, children: [
          Container(
            width: 140, height: 140,
            decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: cPurpleBright.withOpacity(.8), width: 3), boxShadow: [BoxShadow(color: cPurple.withOpacity(.6), blurRadius: 30)]),
            child: ClipOval(child: s.avatar.isNotEmpty ? Image.file(File(s.avatar), fit: BoxFit.cover) : const Icon(Icons.person, size: 70, color: Color(0xFF9D6BFF))),
          ),
          GestureDetector(
            onTap: pick,
            child: Container(width: 42, height: 42, decoration: BoxDecoration(shape: BoxShape.circle, gradient: const LinearGradient(colors: [Color(0xFF8A3DFF), Color(0xFF5E1FD6)]), border: Border.all(color: cBg, width: 3)), child: const Icon(Icons.camera_alt, size: 18, color: Colors.white)),
          ),
        ]),
        const SizedBox(height: 16),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Text('${s.name} ${s.surname}', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
          const SizedBox(width: 6), const Icon(Icons.verified, color: cPurpleBright, size: 22),
        ]),
        const Text('ETH foydalanuvchi', style: TextStyle(color: cTxtDim, fontWeight: FontWeight.w600)),
        const SizedBox(height: 22),
        _infoCard([
          _infoRow(Icons.person, 'Ism', s.name),
          _infoRow(Icons.person, 'Familiya', s.surname),
          _infoRow(Icons.phone, 'Telefon raqami', s.phone),
          _infoRow(Icons.badge, 'Pasport ID', s.passport),
        ]),
        const SizedBox(height: 14),
        _infoCard([
          _infoRow(Icons.credit_card, 'Mening kartalarim', s.cards.isNotEmpty ? 'VISA •• ${s.cards[s.sel]['number']!.substring(s.cards[s.sel]['number']!.length - 4)}' : "Karta yo'q", onTap: () => _go(const CardsScreen())),
          _infoRow(Icons.receipt_long, 'Tranzaksiyalar tarixi', '${s.tx.length} ta amal', onTap: () => _go(const TxScreen())),
        ]),
      ]),
    );
  }

  void _go(Widget w) => Navigator.push(context, MaterialPageRoute(builder: (_) => w)).then((_) => setState(() {}));

  Widget _infoCard(List<Widget> rows) => Container(
    decoration: BoxDecoration(borderRadius: BorderRadius.circular(24), gradient: LinearGradient(colors: [const Color(0xFF281655).withOpacity(.75), const Color(0xFF160C2E).withOpacity(.75)]), border: Border.all(color: cPurple.withOpacity(.28))),
    child: Column(children: rows),
  );

  Widget _infoRow(IconData i, String lbl, String val, {VoidCallback? onTap}) => GestureDetector(
    onTap: onTap,
    behavior: HitTestBehavior.opaque,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      child: Row(children: [
        Container(width: 44, height: 44, decoration: BoxDecoration(borderRadius: BorderRadius.circular(13), gradient: const LinearGradient(colors: [Color(0xFF3A2070), Color(0xFF241247)])), child: Icon(i, color: const Color(0xFF9D6BFF), size: 22)),
        const SizedBox(width: 16),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(lbl, style: const TextStyle(color: cTxtDim, fontSize: 13, fontWeight: FontWeight.w600)),
          const SizedBox(height: 2),
          Text(val.isEmpty ? '—' : val, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
        ])),
        const Icon(Icons.chevron_right, color: cTxtDim),
      ]),
    ),
  );
}

// ======================= KARTALAR =======================
class CardsScreen extends StatefulWidget {
  const CardsScreen({super.key});
  @override
  State<CardsScreen> createState() => _CardsScreenState();
}

class _CardsScreenState extends State<CardsScreen> {
  String mask(String n) {
    final d = n.replaceAll(RegExp(r'\D'), '');
    final m = List.generate(d.length, (i) => i < d.length - 4 ? '•' : d[i]).join();
    return m.replaceAllMapped(RegExp(r'.{4}'), (x) => '${x[0]} ').trim();
  }

  @override
  Widget build(BuildContext context) {
    final s = Store.I;
    return Scaffold(
      appBar: _bar('Mening kartalarim'),
      body: bgGradient(SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 6, 20, 20),
          child: Column(children: [
            if (s.cards.isEmpty)
              const Padding(padding: EdgeInsets.only(top: 40), child: Text("Hozircha karta yo'q.\nVISA karta qo'shing.", textAlign: TextAlign.center, style: TextStyle(color: cTxtDim, fontWeight: FontWeight.w600, height: 1.5))),
            ...List.generate(s.cards.length, (i) {
              final c = s.cards[i];
              final isSel = i == s.sel;
              return GestureDetector(
                onTap: () { setState(() => s.sel = i); s.save(); },
                child: Container(
                  margin: const EdgeInsets.only(top: 16),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(22),
                    gradient: const LinearGradient(colors: [Color(0xFF4A1FB0), cPurple, Color(0xFF3A1890)]),
                    border: Border.all(color: isSel ? Colors.white : Colors.transparent, width: 2),
                    boxShadow: [BoxShadow(color: cPurple.withOpacity(.5), blurRadius: 24, offset: const Offset(0, 8))],
                  ),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                      const Text('VISA', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, fontStyle: FontStyle.italic)),
                      if (isSel) const CircleAvatar(radius: 12, backgroundColor: Colors.white, child: Icon(Icons.check, size: 15, color: Color(0xFF6A1FE0))),
                    ]),
                    const SizedBox(height: 20),
                    Text(mask(c['number']!), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600, letterSpacing: 2)),
                    const SizedBox(height: 14),
                    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                      Text(c['holder'] ?? 'KARTA EGASI', style: const TextStyle(fontSize: 13, color: Color(0xFFEFE6FF))),
                      Text(c['exp'] ?? '', style: const TextStyle(fontSize: 13, color: Color(0xFFEFE6FF))),
                    ]),
                  ]),
                ),
              );
            }),
            const SizedBox(height: 16),
            GestureDetector(
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AddCardScreen())).then((_) => setState(() {})),
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), border: Border.all(color: cPurpleBright.withOpacity(.5), width: 2, style: BorderStyle.solid)),
                child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.add, color: cPurpleBright), SizedBox(width: 10), Text("VISA karta qo'shish", style: TextStyle(color: cPurpleBright, fontWeight: FontWeight.w700))]),
              ),
            ),
          ]),
        ),
      )),
    );
  }
}

class AddCardScreen extends StatefulWidget {
  const AddCardScreen({super.key});
  @override
  State<AddCardScreen> createState() => _AddCardScreenState();
}

class _AddCardScreenState extends State<AddCardScreen> {
  final num = TextEditingController(), exp = TextEditingController(), cvv = TextEditingController(), holder = TextEditingController();
  String err = '';
  final _s = const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w600);

  void saveCard() {
    final n = num.text.replaceAll(' ', '');
    if (n.length < 16) { setState(() => err = 'Karta raqami 16 ta raqam bo\'lishi kerak'); return; }
    if (!RegExp(r'^\d{2}/\d{2}$').hasMatch(exp.text)) { setState(() => err = 'Muddat MM/YY shaklida bo\'lsin'); return; }
    if (cvv.text.length < 3) { setState(() => err = 'CVV 3 ta raqam'); return; }
    if (holder.text.trim().isEmpty) { setState(() => err = 'Karta egasini kiriting'); return; }
    Store.I.cards.add({'number': n, 'exp': exp.text, 'cvv': cvv.text, 'holder': holder.text.trim().toUpperCase()});
    Store.I.sel = Store.I.cards.length - 1;
    Store.I.save();
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _bar('Yangi karta'),
      body: bgGradient(SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 6, 22, 20),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            _lbl('VISA karta raqami'),
            TextField(controller: num, keyboardType: TextInputType.number, maxLength: 19, inputFormatters: [_CardNumFmt()], decoration: dec('1234 5678 9012 3456', icon: const Icon(Icons.credit_card, color: Color(0xFF9D6BFF))).copyWith(counterText: ''), style: _s),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [_lbl('Muddat'), TextField(controller: exp, keyboardType: TextInputType.number, maxLength: 5, inputFormatters: [_ExpFmt()], decoration: dec('MM/YY').copyWith(counterText: ''), style: _s)])),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [_lbl('CVV'), TextField(controller: cvv, keyboardType: TextInputType.number, obscureText: true, maxLength: 3, inputFormatters: [FilteringTextInputFormatter.digitsOnly], decoration: dec('•••').copyWith(counterText: ''), style: _s)])),
            ]),
            const SizedBox(height: 12),
            _lbl('Karta egasi'),
            TextField(controller: holder, textCapitalization: TextCapitalization.characters, decoration: dec('ISM FAMILIYA'), style: _s),
            if (err.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 12), child: Text(err, textAlign: TextAlign.center, style: const TextStyle(color: Color(0xFFFF6B9D), fontWeight: FontWeight.w600))),
            const SizedBox(height: 20),
            bigBtn('Kartani saqlash', saveCard),
          ]),
        ),
      )),
    );
  }

  Widget _lbl(String t) => Padding(padding: const EdgeInsets.only(left: 6, bottom: 8), child: Text(t, style: const TextStyle(color: cTxtDim, fontWeight: FontWeight.w700, fontSize: 13)));
}

class _CardNumFmt extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue o, TextEditingValue n) {
    final digits = n.text.replaceAll(RegExp(r'\D'), '');
    final d = digits.length > 16 ? digits.substring(0, 16) : digits;
    final b = StringBuffer();
    for (int i = 0; i < d.length; i++) { if (i != 0 && i % 4 == 0) b.write(' '); b.write(d[i]); }
    return TextEditingValue(text: b.toString(), selection: TextSelection.collapsed(offset: b.length));
  }
}

class _ExpFmt extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue o, TextEditingValue n) {
    var d = n.text.replaceAll(RegExp(r'\D'), '');
    if (d.length > 4) d = d.substring(0, 4);
    String t = d.length >= 3 ? '${d.substring(0, 2)}/${d.substring(2)}' : d;
    return TextEditingValue(text: t, selection: TextSelection.collapsed(offset: t.length));
  }
}

// ======================= PUL YECHISH =======================
class WithdrawScreen extends StatefulWidget {
  const WithdrawScreen({super.key});
  @override
  State<WithdrawScreen> createState() => _WithdrawScreenState();
}

class _WithdrawScreenState extends State<WithdrawScreen> {
  final amount = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final s = Store.I;
    final c = s.cards.isNotEmpty ? s.cards[s.sel] : null;
    final v = double.tryParse(amount.text.replaceAll(',', '.')) ?? 0;
    final ok = v > 0 && v <= s.balance && c != null;
    final last4 = c != null ? c['number']!.substring(c['number']!.length - 4) : '••••';
    return Scaffold(
      appBar: _bar('Yechib olish'),
      body: bgGradient(SafeArea(
        child: Column(children: [
          Expanded(child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(22, 6, 22, 0),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              GestureDetector(
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CardsScreen())).then((_) => setState(() {})),
                child: Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(borderRadius: BorderRadius.circular(24), gradient: const LinearGradient(colors: [Color(0xFF4A1FB0), cPurple, Color(0xFF3A1890)]), boxShadow: [BoxShadow(color: cPurple.withOpacity(.5), blurRadius: 30, offset: const Offset(0, 10))]),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text('VISA', style: TextStyle(fontSize: 32, fontWeight: FontWeight.w800, fontStyle: FontStyle.italic)), Icon(Icons.credit_card, color: Colors.white)]),
                    const SizedBox(height: 24),
                    Text(c != null ? '••••  ••••  ••••  $last4' : '••••  ••••  ••••  ••••', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600, letterSpacing: 2)),
                    const SizedBox(height: 14),
                    Text(c?['holder'] ?? "KARTA QO'SHING", style: const TextStyle(fontSize: 13, color: Color(0xFFEFE6FF))),
                    const SizedBox(height: 14),
                    Row(children: [
                      Expanded(child: _chip(Icons.lock, 'CVV', '•••')),
                      const SizedBox(width: 14),
                      Expanded(child: _chip(Icons.calendar_month, 'Muddat', c?['exp'] ?? '--/--')),
                    ]),
                  ]),
                ),
              ),
              const SizedBox(height: 24),
              const Text('Yechib olish summasi', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
                decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), gradient: const LinearGradient(colors: [cCard2, Color(0xFF160C33)]), border: Border.all(color: cPurple.withOpacity(.35))),
                child: Row(children: [
                  SizedBox(width: 28, height: 28, child: Image.asset('assets/logo.png')),
                  const SizedBox(width: 12),
                  Expanded(child: TextField(controller: amount, keyboardType: const TextInputType.numberWithOptions(decimal: true), onChanged: (_) => setState(() {}), decoration: const InputDecoration(border: InputBorder.none, hintText: 'Summani kiriting', hintStyle: TextStyle(color: cTxtDim, fontWeight: FontWeight.w600)), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700))),
                  const Text('ETH', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: cPurpleBright)),
                ]),
              ),
              const SizedBox(height: 12),
              Center(child: Text.rich(TextSpan(text: 'Mavjud: ', style: const TextStyle(color: cTxtDim, fontWeight: FontWeight.w600), children: [TextSpan(text: '${s.fmt} ETH', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700))]))),
            ]),
          )),
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 10, 22, 20),
            child: bigBtn('Davom etish', () {
              if (s.cards.isEmpty) { toast(context, "Avval VISA karta qo'shing"); Navigator.push(context, MaterialPageRoute(builder: (_) => const CardsScreen())).then((_) => setState(() {})); return; }
              Navigator.push(context, MaterialPageRoute(builder: (_) => CodeScreen(mode: 'confirm', amount: v))).then((_) => setState(() {}));
            }, enabled: ok),
          ),
        ]),
      )),
    );
  }

  Widget _chip(IconData i, String lbl, String val) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(borderRadius: BorderRadius.circular(16), color: const Color(0xFF0A051E).withOpacity(.4), border: Border.all(color: Colors.white.withOpacity(.18))),
    child: Row(children: [Icon(i, color: Colors.white, size: 20), const SizedBox(width: 10), Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(lbl, style: const TextStyle(fontSize: 12, color: Color(0xFFE0D2FF), fontWeight: FontWeight.w600)), Text(val, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, letterSpacing: 1))])]),
  );
}

// ======================= PIN / KIRISH KODI =======================
class CodeScreen extends StatefulWidget {
  final String mode; // 'access' yoki 'confirm'
  final double amount;
  const CodeScreen({super.key, required this.mode, this.amount = 0});
  @override
  State<CodeScreen> createState() => _CodeScreenState();
}

class _CodeScreenState extends State<CodeScreen> {
  String entry = '';
  String err = '';
  bool shake = false;

  void press(String n) {
    if (entry.length >= 4) return;
    setState(() { entry += n; err = ''; });
    if (entry.length == 4) Future.delayed(const Duration(milliseconds: 180), verify);
  }

  void del() => setState(() { if (entry.isNotEmpty) entry = entry.substring(0, entry.length - 1); err = ''; });

  void verify() {
    final expected = widget.mode == 'access' ? kAccessCode : Store.I.pin;
    if (entry == expected) {
      if (widget.mode == 'access') {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const WithdrawScreen()));
      } else {
        final s = Store.I;
        s.balance = double.parse((s.balance - widget.amount).toStringAsFixed(4));
        if (s.balance < 0) s.balance = 0;
        final c = s.cards[s.sel];
        final last4 = c['number']!.substring(c['number']!.length - 4);
        final d = DateTime.now();
        String p(int n) => n.toString().padLeft(2, '0');
        final ds = '${p(d.day)}.${p(d.month)}.${d.year} ${p(d.hour)}:${p(d.minute)}';
        s.tx.add({'amount': widget.amount.toStringAsFixed(4), 'last4': last4, 'date': ds});
        s.save();
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => SuccessScreen(amount: widget.amount, last4: last4)));
      }
    } else {
      setState(() { err = widget.mode == 'access' ? "Kirish kodi noto'g'ri" : "PIN-kod noto'g'ri"; shake = true; });
      Future.delayed(const Duration(milliseconds: 450), () => setState(() { entry = ''; shake = false; }));
    }
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.mode == 'access' ? 'Kirish kodi' : 'PIN-kodni kiriting';
    final sub = widget.mode == 'access' ? "Pul yechish bo'limini ochish uchun kodni kiriting" : 'Amalni tasdiqlash uchun 4 xonali kodni kiriting';
    return Scaffold(
      body: bgGradient(SafeArea(
        child: Column(children: [
          Align(alignment: Alignment.topRight, child: Padding(padding: const EdgeInsets.all(20), child: _iconBtn(Icons.close, () => Navigator.pop(context)))),
          const SizedBox(height: 10),
          Container(width: 100, height: 100, decoration: BoxDecoration(shape: BoxShape.circle, color: cPurple.withOpacity(.15), boxShadow: [BoxShadow(color: cPurple.withOpacity(.4), blurRadius: 30)]), child: const Icon(Icons.shield, color: Color(0xFFD7C3FF), size: 44)),
          const SizedBox(height: 24),
          Text(title, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
          const SizedBox(height: 12),
          Padding(padding: const EdgeInsets.symmetric(horizontal: 40), child: Text(sub, textAlign: TextAlign.center, style: const TextStyle(color: cTxtDim, fontWeight: FontWeight.w600, height: 1.4))),
          const SizedBox(height: 26),
          AnimatedPadding(
            duration: const Duration(milliseconds: 60),
            padding: EdgeInsets.only(left: shake ? 20 : 0, right: shake ? 0 : 20),
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: List.generate(4, (i) {
              final filled = i < entry.length;
              return Container(
                width: 58, height: 60, margin: const EdgeInsets.symmetric(horizontal: 8),
                decoration: BoxDecoration(borderRadius: BorderRadius.circular(18), color: const Color(0xFF1A1038), border: Border.all(color: filled ? cPurpleBright : cPurple.withOpacity(.35), width: 2)),
                child: filled ? const Center(child: CircleAvatar(radius: 8, backgroundColor: Colors.white)) : null,
              );
            })),
          ),
          SizedBox(height: 16, child: Text(err, style: const TextStyle(color: Color(0xFFFF6B9D), fontWeight: FontWeight.w600))),
          const Spacer(),
          _keypad(),
          const SizedBox(height: 10),
        ]),
      )),
    );
  }

  Widget _keypad() {
    final letters = {'2': 'ABC', '3': 'DEF', '4': 'GHI', '5': 'JKL', '6': 'MNO', '7': 'PQRS', '8': 'TUV', '9': 'WXYZ'};
    Widget key(String d) => GestureDetector(
      onTap: () => press(d),
      child: Container(
        height: 68, margin: const EdgeInsets.all(7),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), gradient: const LinearGradient(colors: [Color(0xFF1D1142), Color(0xFF140B30)]), border: Border.all(color: cPurple.withOpacity(.3))),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Text(d, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w700)), if (letters[d] != null) Text(letters[d]!, style: const TextStyle(fontSize: 10, letterSpacing: 2, color: cTxtDim, fontWeight: FontWeight.w600))]),
      ),
    );
    Widget row(List<Widget> c) => Row(children: c.map((w) => Expanded(child: w)).toList());
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(children: [
        row([key('1'), key('2'), key('3')]),
        row([key('4'), key('5'), key('6')]),
        row([key('7'), key('8'), key('9')]),
        row([const SizedBox(), key('0'), GestureDetector(onTap: del, child: Container(height: 68, margin: const EdgeInsets.all(7), decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), gradient: const LinearGradient(colors: [Color(0xFF1D1142), Color(0xFF140B30)]), border: Border.all(color: cPurple.withOpacity(.3))), child: const Icon(Icons.backspace_outlined, color: Color(0xFFD7C3FF))))]),
      ]),
    );
  }
}

// ======================= MUVAFFAQIYAT =======================
class SuccessScreen extends StatelessWidget {
  final double amount; final String last4;
  const SuccessScreen({super.key, required this.amount, required this.last4});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: bgGradient(SafeArea(
        child: Column(children: [
          Expanded(child: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(width: 120, height: 120, decoration: BoxDecoration(shape: BoxShape.circle, color: const Color(0xFF3CDC96).withOpacity(.15), boxShadow: [BoxShadow(color: const Color(0xFF3CDC96).withOpacity(.4), blurRadius: 30)]), child: const Icon(Icons.check, color: Color(0xFF7AFFC0), size: 56)),
            const SizedBox(height: 28),
            const Text('Muvaffaqiyatli yuborildi!', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
            const SizedBox(height: 12),
            Padding(padding: const EdgeInsets.symmetric(horizontal: 40), child: Text('${amount.toStringAsFixed(4)} ETH summasi\nVISA •• $last4 kartasiga yechib olindi va qayta ishlanmoqda', textAlign: TextAlign.center, style: const TextStyle(color: cTxtDim, fontWeight: FontWeight.w600, height: 1.5))),
          ]))),
          Padding(padding: const EdgeInsets.fromLTRB(22, 0, 22, 24), child: bigBtn('Asosiyga qaytish', () => Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const HomeScreen()), (r) => false))),
        ]),
      )),
    );
  }
}

// ======================= TRANZAKSIYALAR =======================
class TxScreen extends StatelessWidget {
  const TxScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final tx = Store.I.tx.reversed.toList();
    return Scaffold(
      appBar: _bar('Tranzaksiyalar'),
      body: bgGradient(SafeArea(
        child: tx.isEmpty
            ? const Center(child: Padding(padding: EdgeInsets.all(40), child: Text("Hozircha tranzaksiyalar yo'q.\nPul yechib olganingizda bu yerda ko'rinadi.", textAlign: TextAlign.center, style: TextStyle(color: cTxtDim, fontWeight: FontWeight.w600, height: 1.5))))
            : ListView.builder(
                padding: const EdgeInsets.all(20),
                itemCount: tx.length,
                itemBuilder: (_, i) {
                  final t = tx[i];
                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(borderRadius: BorderRadius.circular(18), gradient: const LinearGradient(colors: [Color(0xFF1D1142), Color(0xFF140B30)]), border: Border.all(color: cPurple.withOpacity(.25))),
                    child: Row(children: [
                      Container(width: 44, height: 44, decoration: BoxDecoration(borderRadius: BorderRadius.circular(13), gradient: const LinearGradient(colors: [Color(0xFF3A2070), Color(0xFF241247)])), child: const Icon(Icons.north_east, color: Color(0xFFFF9DC0), size: 22)),
                      const SizedBox(width: 14),
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        const Text('Pul yechish', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                        const SizedBox(height: 2),
                        Text('VISA •• ${t['last4']} · ${t['date']}', style: const TextStyle(color: cTxtDim, fontSize: 13, fontWeight: FontWeight.w600)),
                      ])),
                      Text('−${t['amount']} ETH', style: const TextStyle(fontWeight: FontWeight.w800, color: Color(0xFFFF9DC0), fontSize: 16)),
                    ]),
                  );
                },
              ),
      )),
    );
  }
}

// ======================= SOZLAMALAR =======================
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    Widget row(IconData i, String t, VoidCallback onTap, {bool danger = false}) => GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(top: 14),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(18), gradient: const LinearGradient(colors: [Color(0xFF1D1142), Color(0xFF140B30)]), border: Border.all(color: cPurple.withOpacity(.25))),
        child: Row(children: [
          Icon(i, color: danger ? const Color(0xFFFF6B9D) : const Color(0xFFC9B3FF)),
          const SizedBox(width: 16),
          Text(t, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16, color: danger ? const Color(0xFFFF6B9D) : Colors.white)),
          const Spacer(),
          if (!danger) const Icon(Icons.chevron_right, color: cTxtDim),
        ]),
      ),
    );
    return Scaffold(
      appBar: _bar('Sozlamalar'),
      body: bgGradient(SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(children: [
            row(Icons.credit_card, 'Mening kartalarim', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CardsScreen()))),
            row(Icons.notifications_none, 'Bildirishnomalar', () => toast(context, 'Bildirishnomalar yoqilgan')),
            row(Icons.shield_outlined, 'Xavfsizlik', () => toast(context, 'Kirish kodi: $kAccessCode')),
            row(Icons.logout, 'Hisobdan chiqish', () {
              showDialog(context: context, builder: (_) => AlertDialog(
                backgroundColor: cCard,
                title: const Text('Hisobdan chiqish', style: TextStyle(color: Colors.white)),
                content: const Text("Hisobdan chiqasizmi? Ma'lumotlar qurilmada saqlanadi.", style: TextStyle(color: cTxtDim)),
                actions: [
                  TextButton(onPressed: () => Navigator.pop(context), child: const Text('Bekor')),
                  TextButton(onPressed: () => Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const RegisterScreen()), (r) => false), child: const Text('Chiqish', style: TextStyle(color: Color(0xFFFF6B9D)))),
                ],
              ));
            }, danger: true),
          ]),
        ),
      )),
    );
  }
}

// ======================= APPBAR =======================
PreferredSizeWidget _bar(String title) => AppBar(
  backgroundColor: Colors.transparent,
  elevation: 0,
  centerTitle: true,
  title: Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 20)),
  iconTheme: const IconThemeData(color: Color(0xFFC9B3FF)),
);
