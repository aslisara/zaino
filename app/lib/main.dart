import 'splash.dart';
import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'ai_plan.dart';
import 'city_photos.dart';
import 'explore.dart';
import 'l10n.dart';
import 'names_en.dart';
import 'notes.dart';
import 'open_now.dart';
import 'password_reset.dart';
import 'profile_edit.dart';
import 'retry.dart';
import 'session_client.dart';
import 'smart_bag.dart';
import 'stickers.dart';
import 'today.dart';
import 'trip_map.dart';
import 'trip_calendar.dart';
import 'trip_dates.dart';
import 'trip_share.dart';
import 'trip_store.dart';
import 'weather.dart';

/// Varsayılan: internetteki backend. Yerel backend ile denemek için:
/// flutter run -d chrome --dart-define=API_URL=http://localhost:8080
const String baseUrl =
    String.fromEnvironment('API_URL', defaultValue: 'https://zaino.onrender.com');
String? authToken;

const _tokenKey = 'auth_token';

/// Oturumu cihazda saklar (null verilirse siler), böylece her açılışta şifre sorulmaz.
Future<void> saveSession(String? token) async {
  authToken = token;
  if (token == null) await TripStore.clear();
  try {
    final p = await SharedPreferences.getInstance();
    token == null ? await p.remove(_tokenKey) : await p.setString(_tokenKey, token);
  } catch (_) {}
}

/// Kayıtlı oturum hâlâ geçerliyse true. Sunucu oturumu reddederse kaydı siler;
/// sunucuya ulaşılamazsa kaydı korur. Telefonda kayıtlı gezi varsa yine içeri alır
/// (yurt dışında internet yokken plan açılabilsin), yoksa giriş ekranına yönlendirir.
Future<bool> restoreSession() async {
  String? token;
  try {
    token = (await SharedPreferences.getInstance()).getString(_tokenKey);
  } catch (_) {}
  if (token == null) return false;
  authToken = token;
  final hasTrips = (await TripStore.trips()).isNotEmpty;
  try {
    final res = await http
        .get(Uri.parse('$baseUrl/api/me'), headers: authHeaders())
        .timeout(Duration(seconds: hasTrips ? 6 : 70));
    if (res.statusCode == 200) return true;
    if (res.statusCode == 401 || res.statusCode == 403) {
      await saveSession(null);
      return false;
    }
  } catch (_) {}
  if (hasTrips) return true;
  authToken = null;
  return false;
}

Map<String, String> authHeaders() => {
      'Content-Type': 'application/json',
      if (authToken != null) 'Authorization': 'Bearer $authToken',
    };

/// Bütün http istekleri [SessionClient] üzerinden geçsin diye uygulama bu bölgede başlar.
Future<void> main() => http.runWithClient(() async {
      WidgetsFlutterBinding.ensureInitialized();
      final theme = await loadPrefs();
      themeMode.value = ThemeMode.values.firstWhere((m) => m.name == theme, orElse: () => ThemeMode.system);
      runApp(const ExploreApp());
    }, () => SessionClient(isCurrentSession: _usesCurrentSession, onExpired: () => endSession(expired: true)));

/// Açılıştaki oturum denetimi (GET /api/me) sayılmaz: onu restoreSession kendisi yorumlar.
bool _usesCurrentSession(http.BaseRequest r) =>
    authToken != null &&
    r.url.toString().startsWith(baseUrl) &&
    r.headers['Authorization'] == 'Bearer $authToken' &&
    !(r.method == 'GET' && r.url.path == '/api/me');

final navigatorKey = GlobalKey<NavigatorState>();

/// Oturumu kapatır ve giriş ekranını açar. [expired]: kullanıcı değil sunucu kapattı.
void endSession({bool expired = false}) {
  saveSession(null);
  accentColor.value = kDefaultAccent;
  myStickers.value = <Map<String, dynamic>>[];
  navigatorKey.currentState?.pushAndRemoveUntil(
    MaterialPageRoute(builder: (_) => LoginPage(expired: expired)),
    (route) => false,
  );
}

/// Gizlilik politikası (docs/privacy.html); mağazalar uygulamanın içinde de bağlantı ister.
Future<void> openPrivacyPolicy() => launchUrl(
    Uri.parse('https://aslisara.github.io/zaino/privacy.html${appLang.value == 'en' ? '#en' : ''}'),
    mode: LaunchMode.externalApplication);

/// Açık / koyu / sistem teması (Profil sekmesinden değişir).
final ValueNotifier<ThemeMode> themeMode = ValueNotifier(ThemeMode.system);

// Zaino paleti (tasarim/DEVIR.md). Kullanıcının vurgu rengi ve açık/koyu tema seçimi korunur;
// zemin, kart ve ana düğme renkleri bu sabitlerden gelir. Küre kendi sabit renkleriyle çizilir.
const kSpaceNavy = Color(0xFF060B20); // koyu zemin

/// Başlık ve metin yazı tipleri (DEVIR: başlıkta Bricolage Grotesque, metinde Figtree).
const String kDisplayFont = 'BricolageGrotesque';
const String kBodyFont = 'Figtree';

/// Giriş ekranlarının yazısı: "zaino" adı ve büyük başlık.
const String kBrandFont = 'Newsreader';

/// "zaino" yazısı: ince, tırnaklı Newsreader.
class ZainoWordmark extends StatelessWidget {
  final double size;
  const ZainoWordmark({super.key, required this.size});

  @override
  Widget build(BuildContext context) => Text(
        'zaino',
        style: TextStyle(
          fontFamily: kBrandFont,
          fontWeight: FontWeight.w500,
          fontSize: size,
          height: 1,
          letterSpacing: -size * 0.01,
          color: Colors.white,
        ),
      );
}

/// Alt ağaçtaki metinleri (alanlar, düğmeler) Figtree ile yazar.
Widget withBodyFont(BuildContext context, Widget child) {
  final theme = Theme.of(context);
  return Theme(
    data: theme.copyWith(
      textTheme: theme.textTheme.apply(fontFamily: kBodyFont),
      primaryTextTheme: theme.primaryTextTheme.apply(fontFamily: kBodyFont),
    ),
    child: child,
  );
}
const kInk = Color(0xFF0C1535); // metin, mercan üstündeki yazı
const kNavy = Color(0xFF1B2C63); // ana renk
const kCardNavy = Color(0xFF141D40); // koyu zemindeki kartlar
const kCoral = Color(0xFFFF8066); // ana düğme, küçük vurgular
const kDeepCoral = Color(0xFFC63D26); // açık zeminde vurgu yazısı
const kIce = Color(0xFFD9E4FF); // sayfa başlıkları, bilgi kartları
const kPaper = Color(0xFFF6F7FB); // açık zemin

ThemeData _buildTheme(Brightness brightness, Color seed) {
  final dark = brightness == Brightness.dark;
  final cs = ColorScheme.fromSeed(seedColor: seed, brightness: brightness).copyWith(
    secondary: kCoral,
    onSecondary: kInk,
    surface: dark ? kSpaceNavy : kPaper,
    onSurface: dark ? Colors.white : kInk,
    surfaceContainerLowest: dark ? const Color(0xFF0A1128) : Colors.white,
    surfaceContainerLow: dark ? const Color(0xFF0F1734) : Colors.white,
    surfaceContainer: dark ? kCardNavy : const Color(0xFFEEF1F8),
    surfaceContainerHigh: dark ? const Color(0xFF1A2550) : const Color(0xFFE6EAF4),
    surfaceContainerHighest: dark ? const Color(0xFF223061) : const Color(0xFFDDE3F0),
  );
  final coralButton = ButtonStyle(
    backgroundColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.disabled) ? cs.onSurface.withValues(alpha: 0.12) : kCoral),
    foregroundColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.disabled) ? cs.onSurface.withValues(alpha: 0.38) : kInk),
    textStyle: const WidgetStatePropertyAll(TextStyle(fontWeight: FontWeight.w700)),
    shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.circular(28))),
  );
  // Metinler Figtree; büyük başlıklar ve sayfa başlıkları Bricolage Grotesque.
  const display = TextStyle(fontFamily: kDisplayFont, fontWeight: FontWeight.w700, letterSpacing: -0.3);
  return ThemeData(
    useMaterial3: true,
    colorScheme: cs,
    fontFamily: kBodyFont,
    textTheme: const TextTheme(
      displayLarge: display,
      displayMedium: display,
      displaySmall: display,
      headlineLarge: display,
      headlineMedium: display,
      headlineSmall: display,
      titleLarge: display,
    ),
    scaffoldBackgroundColor: cs.surface,
    appBarTheme: AppBarTheme(centerTitle: false, backgroundColor: cs.surface, surfaceTintColor: Colors.transparent),
    cardTheme: CardThemeData(
      elevation: 0,
      color: dark ? kCardNavy : Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
    filledButtonTheme: FilledButtonThemeData(style: coralButton),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: kCoral,
      foregroundColor: kInk,
      extendedTextStyle: TextStyle(fontWeight: FontWeight.w700),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: dark ? kSpaceNavy : Colors.white,
      surfaceTintColor: Colors.transparent,
    ),
    dialogTheme: DialogThemeData(backgroundColor: dark ? kCardNavy : Colors.white),
    inputDecorationTheme: InputDecorationTheme(
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
    ),
    chipTheme: ChipThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
  );
}

class ExploreApp extends StatelessWidget {
  const ExploreApp({super.key});
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Color>(
      valueListenable: accentColor,
      builder: (_, seed, __) => ValueListenableBuilder<ThemeMode>(
        valueListenable: themeMode,
        builder: (_, mode, __) => ValueListenableBuilder<String>(
          valueListenable: appLang,
          builder: (_, lang, __) => MaterialApp(
            title: 'Zaino',
            navigatorKey: navigatorKey,
            debugShowCheckedModeBanner: false,
            theme: _buildTheme(Brightness.light, seed),
            darkTheme: _buildTheme(Brightness.dark, seed),
            themeMode: mode,
            // Tarih seçici gibi hazır bileşenler de uygulama dilinde görünsün.
            locale: Locale(lang),
            supportedLocales: const [Locale('tr'), Locale('en')],
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            home: const SplashPage(),
          ),
        ),
      ),
    );
  }
}

// ---------------- GİRİŞ / KAYIT ----------------
const kLoginLabel = Color(0xFFB4BDD3);
const kLoginError = Color(0xFFFFB4A8);

/// Giriş ekranlarının koyu zemindeki alanı.
InputDecoration loginField(String label) => InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: kLoginLabel),
      floatingLabelStyle: const TextStyle(color: kLoginLabel),
      border: InputBorder.none,
      enabledBorder: const UnderlineInputBorder(borderSide: BorderSide(color: Color(0xFF6F7B99))),
      disabledBorder: const UnderlineInputBorder(borderSide: BorderSide(color: Color(0xFF6F7B99))),
      focusedBorder: const UnderlineInputBorder(borderSide: BorderSide(color: Colors.white, width: 1.5)),
      filled: false,
      contentPadding: const EdgeInsets.symmetric(vertical: 12),
    );

/// Giriş ekranlarının beyaz ana düğmesi.
ButtonStyle loginButton() => FilledButton.styleFrom(
      backgroundColor: Colors.white,
      foregroundColor: kSpaceNavy,
      disabledBackgroundColor: Colors.white70,
      disabledForegroundColor: kSpaceNavy,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      textStyle: const TextStyle(fontFamily: kBodyFont, fontSize: 16, fontWeight: FontWeight.w700),
    );

class LoginPage extends StatefulWidget {
  /// Oturumu sunucu kapattıysa nedenini söyler.
  final bool expired;
  const LoginPage({super.key, this.expired = false});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _name = TextEditingController();
  bool _register = false;
  String? _error;
  bool _loading = false;

  /// İstek birkaç saniyeyi geçerse sunucu büyük ihtimalle uykudan uyanıyordur
  /// (Render ücretsiz plan); kullanıcıya bunu söyleriz.
  bool _slow = false;
  Timer? _slowTimer;

  @override
  void dispose() {
    _slowTimer?.cancel();
    super.dispose();
  }

  String _errorFrom(http.Response res, String fallback) {
    try {
      final j = jsonDecode(utf8.decode(res.bodyBytes));
      if (j is Map) {
        final m = j['message'] ?? j['error'] ?? j['detail'];
        if (m is String && m.isNotEmpty) return m;
      }
    } catch (_) {}
    return fallback;
  }

  Future<void> _submit() async {
    setState(() {
      _loading = true;
      _error = null;
      _slow = false;
    });
    _slowTimer?.cancel();
    _slowTimer = Timer(const Duration(seconds: 4), () {
      if (mounted && _loading) setState(() => _slow = true);
    });
    try {
      if (_register) {
        final r = await http.post(
          Uri.parse('$baseUrl/api/auth/register'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'email': _email.text.trim(),
            'password': _password.text,
            'displayName': _name.text.trim(),
          }),
        );
        if (r.statusCode != 200 && r.statusCode != 201) {
          setState(() => _error = _errorFrom(r, t('Kaydın tamamlanamadı. Biraz sonra tekrar dene.', 'Your sign-up could not be completed. Try again in a moment.')));
          return;
        }
      }
      final res = await http.post(
        Uri.parse('$baseUrl/api/auth/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': _email.text.trim(), 'password': _password.text}),
      );
      if (res.statusCode == 200) {
        await saveSession(jsonDecode(res.body)['token'] as String);
        if (!mounted) return;
        Navigator.pushReplacement(
            context, MaterialPageRoute(builder: (_) => const MainShell()));
      } else {
        setState(() => _error = _errorFrom(res, t('Giriş yapılamadı. Biraz sonra tekrar dene.', 'Could not log you in. Try again in a moment.')));
      }
    } catch (e) {
      setState(() => _error = t("Zaino'ya ulaşılamadı. Bağlantını kontrol edip tekrar dene.", 'Could not reach Zaino. Check your connection and try again.'));
    } finally {
      _slowTimer?.cancel();
      if (mounted) {
        setState(() {
          _loading = false;
          _slow = false;
        });
      }
    }
  }

  // Giriş ekranı kullanıcının temasından bağımsız olarak hep koyudur (tasarim/ekranlar/02-giris.png).
  static const _bg = kSpaceNavy;

  @override
  Widget build(BuildContext context) {
    const input = TextStyle(fontFamily: kBodyFont, color: Colors.white, fontSize: 17);
    return withBodyFont(context, Scaffold(
      backgroundColor: _bg,
      body: LayoutBuilder(
        builder: (context, box) {
          // Ölçüler 390 genişlikteki tasarıma göre oranlanır; geniş ekranda form 480'de durur.
          final w = box.maxWidth < 480 ? box.maxWidth : 480.0;
          final k = w / 390;
          return SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            child: Center(
              child: SizedBox(
                width: w,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Mevcut küre büyütülür ve sağ üstten taşar; taşan kısım kesilir.
                    SizedBox(
                      width: w,
                      height: 400 * k,
                      child: Stack(
                        clipBehavior: Clip.hardEdge,
                        children: [
                          Positioned(
                            left: 10 * k,
                            top: -178 * k,
                            child: MiniGlobe(size: 560 * k, seconds: 90),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(32, 8, 32, 32),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const ZainoWordmark(size: 30),
                          const SizedBox(height: 14),
                          Text(t('Kaybolmaya hazır mısın?', 'Ready to get lost?'),
                              style: const TextStyle(
                                  fontFamily: kBrandFont,
                                  color: Colors.white,
                                  fontSize: 46,
                                  fontWeight: FontWeight.w500,
                                  height: 1.06,
                                  letterSpacing: -0.4)),
                          const SizedBox(height: 20),
                          if (widget.expired) ...[
                            Text(t('Oturumun kapandı. Tekrar giriş yap.', 'Your session has ended. Please log in again.'),
                                style: const TextStyle(color: kLoginLabel, fontSize: 15)),
                            const SizedBox(height: 12),
                          ],
                          if (_register) ...[
                            TextField(
                              controller: _name,
                              style: input,
                              cursorColor: Colors.white,
                              textInputAction: TextInputAction.next,
                              decoration: loginField(t('Adın', 'Your name')),
                            ),
                            const SizedBox(height: 8),
                          ],
                          TextField(
                            controller: _email,
                            style: input,
                            cursorColor: Colors.white,
                            keyboardType: TextInputType.emailAddress,
                            autofillHints: const [AutofillHints.email],
                            textInputAction: TextInputAction.next,
                            decoration: loginField(t('E-posta', 'Email')),
                          ),
                          const SizedBox(height: 8),
                          TextField(
                            controller: _password,
                            style: input,
                            cursorColor: Colors.white,
                            obscureText: true,
                            autofillHints: const [AutofillHints.password],
                            onSubmitted: (_) => _loading ? null : _submit(),
                            decoration: loginField(t('Şifre', 'Password')),
                          ),
                          if (_error != null) ...[
                            const SizedBox(height: 12),
                            Text(_error!, style: const TextStyle(color: kLoginError)),
                          ],
                          const SizedBox(height: 28),
                          SizedBox(
                            width: double.infinity,
                            height: 56,
                            child: FilledButton(
                              style: loginButton(),
                              onPressed: _loading ? null : _submit,
                              child: Text(_loading
                                  ? t('Kapıyı açıyorum...', 'Opening the door...')
                                  : (_register ? t('Kayıt ol', 'Sign up') : t('Giriş yap', 'Log in'))),
                            ),
                          ),
                          if (_slow) ...[
                            const SizedBox(height: 12),
                            Center(
                              child: Text(
                                t('Zaino uyanıyor, bir dakika sürebilir.',
                                    'Zaino is waking up, this can take a minute.'),
                                textAlign: TextAlign.center,
                                style: const TextStyle(color: kLoginLabel),
                              ),
                            ),
                          ],
                          const SizedBox(height: 12),
                          Center(
                            child: TextButton(
                              style: TextButton.styleFrom(foregroundColor: Colors.white),
                              onPressed: _loading
                                  ? null
                                  : () => setState(() {
                                        _register = !_register;
                                        _error = null;
                                      }),
                              child: Text.rich(TextSpan(children: [
                                TextSpan(
                                    text: _register
                                        ? t('Hesabın var mı? ', 'Already have an account? ')
                                        : t('Hesabın yok mu? ', 'No account yet? ')),
                                TextSpan(
                                    text: _register ? t('Giriş yap', 'Log in') : t('Kayıt ol', 'Sign up'),
                                    style: const TextStyle(fontWeight: FontWeight.w800)),
                              ])),
                            ),
                          ),
                          if (!_register)
                            Center(
                              child: TextButton(
                                style: TextButton.styleFrom(foregroundColor: Colors.white),
                                onPressed: _loading
                                    ? null
                                    : () => Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                            builder: (_) => PasswordResetPage(email: _email.text.trim()))),
                                child: Text(t('Şifremi unuttum', 'Forgot password')),
                              ),
                            ),
                          Center(
                            child: TextButton(
                              style: TextButton.styleFrom(foregroundColor: kLoginLabel),
                              onPressed: openPrivacyPolicy,
                              child: Text(t('Gizlilik politikası', 'Privacy policy')),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    ));
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});
  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _tab = 0;
  int _favGen = 0;
  int _tripGen = 0;
  bool _touched = false;

  @override
  void initState() {
    super.initState();
    retryUntilLoaded(() async => await fetchProfile() != null); // vurgu rengini uygular
    retryUntilLoaded(loadStickers);
    _openOnTripDay();
  }

  /// Bugün gezideysek uygulama küreyle değil gezilerle açılır.
  Future<void> _openOnTripDay() async {
    final trips = await TripStore.trips();
    if (mounted && !_touched && activeTrip(trips, DateTime.now()) != null) setState(() => _tab = 2);
  }

  void _select(int i) {
    _touched = true;
    setState(() {
      if (i == 1) _favGen++; // sekmeye her girişte liste yenilensin
      if (i == 2) _tripGen++;
      _tab = i;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _tab,
        children: [
          const ExplorePage(),
          FavoritesPage(key: ValueKey('fav$_favGen')),
          HomePage(key: ValueKey('trips$_tripGen')),
          const ProfilePage(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: _select,
        destinations: [
          NavigationDestination(
              icon: Icon(Icons.public_outlined),
              selectedIcon: Icon(Icons.public),
              label: t('Keşfet', 'Explore')),
          NavigationDestination(
              icon: Icon(Icons.favorite_border),
              selectedIcon: Icon(Icons.favorite),
              label: t('Favoriler', 'Favorites')),
          NavigationDestination(
              icon: Icon(Icons.luggage_outlined),
              selectedIcon: Icon(Icons.luggage),
              label: t('Seyahatlerim', 'My trips')),
          NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person),
              label: t('Profil', 'Profile')),
        ],
      ),
    );
  }
}

// ---------------- PROFİL ----------------
class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});
  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  Map<String, dynamic>? _me;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final j = await fetchProfile();
    if (j != null && mounted) setState(() => _me = j);
  }

  Future<void> _edit() async {
    final updated = await showEditProfileDialog(context, _me ?? <String, dynamic>{});
    if (updated != null && mounted) setState(() => _me = updated);
  }

  Future<void> _changePassword() async {
    final current = TextEditingController();
    final next = TextEditingController();
    final again = TextEditingController();
    String? error;
    bool saving = false;
    final done = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setD) {
          Future<void> save() async {
            if (next.text.length < 8) {
              setD(() => error = t('Yeni şifre en az 8 karakter olmalı', 'The new password must be at least 8 characters'));
              return;
            }
            if (next.text != again.text) {
              setD(() => error = t('Yeni şifreler aynı değil', 'The new passwords do not match'));
              return;
            }
            setD(() {
              saving = true;
              error = null;
            });
            try {
              final res = await http.put(
                Uri.parse('$baseUrl/api/me/password'),
                headers: authHeaders(),
                body: jsonEncode({'currentPassword': current.text, 'newPassword': next.text}),
              );
              if (res.statusCode == 200) {
                // Eski oturumlar kapandı; bu cihaz sunucunun verdiği yeni oturumla sürer.
                await saveSession(jsonDecode(res.body)['token'] as String);
                if (ctx.mounted) Navigator.pop(ctx, true);
                return;
              }
              String msg = t('Şifren değiştirilemedi. Biraz sonra tekrar dene.', 'Your password could not be changed. Try again in a moment.');
              try {
                final m = (jsonDecode(utf8.decode(res.bodyBytes)) as Map)['message'];
                if (res.statusCode == 400 && m is String && m.contains('Mevcut')) {
                  msg = t('Mevcut şifre yanlış', 'Current password is wrong');
                } else if (res.statusCode == 400 && m is String && m.contains('aynı')) {
                  msg = t('Yeni şifre eskisiyle aynı olamaz', 'The new password must differ from the old one');
                }
              } catch (_) {}
              setD(() => error = msg);
            } catch (_) {
              setD(() => error = t("Zaino'ya ulaşılamadı. Bağlantını kontrol edip tekrar dene.", 'Could not reach Zaino. Check your connection and try again.'));
            } finally {
              if (ctx.mounted) setD(() => saving = false);
            }
          }

          InputDecoration deco(String label) => InputDecoration(labelText: label);
          return AlertDialog(
            title: Text(t('Şifre değiştir', 'Change password')),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(controller: current, obscureText: true, decoration: deco(t('Mevcut şifre', 'Current password'))),
                  const SizedBox(height: 8),
                  TextField(controller: next, obscureText: true, decoration: deco(t('Yeni şifre (en az 8)', 'New password (min 8)'))),
                  const SizedBox(height: 8),
                  TextField(
                    controller: again,
                    obscureText: true,
                    decoration: deco(t('Yeni şifre (tekrar)', 'New password (again)')),
                    onSubmitted: (_) => saving ? null : save(),
                  ),
                  if (error != null) ...[
                    const SizedBox(height: 12),
                    Text(error!, style: TextStyle(color: Theme.of(ctx).colorScheme.error)),
                  ],
                ],
              ),
            ),
            actions: [
              TextButton(onPressed: saving ? null : () => Navigator.pop(ctx, false), child: Text(t('Vazgeç', 'Cancel'))),
              FilledButton(onPressed: saving ? null : save, child: Text(saving ? t('Kaydediliyor...', 'Saving...') : t('Kaydet', 'Save'))),
            ],
          );
        },
      ),
    );
    if (done == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(t('Şifren değiştirildi', 'Your password has been changed'))));
    }
  }

  Future<void> _deleteAccount() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(t('Hesabı sil', 'Delete account')),
        content: Text(t(
            'Hesabın ve tüm verilerin (gezilerin, favorilerin, stickerların) kalıcı olarak silinecek. Bu işlem geri alınamaz.',
            'Your account and all your data (trips, favorites, stickers) will be permanently deleted. This cannot be undone.')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(t('Vazgeç', 'Cancel'))),
          FilledButton(
            style: FilledButton.styleFrom(
                backgroundColor: Theme.of(ctx).colorScheme.error,
                foregroundColor: Theme.of(ctx).colorScheme.onError),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(t('Sil', 'Delete')),
          ),
        ],
      ),
    );
    if (ok != true) return;
    try {
      final res = await http
          .delete(Uri.parse('$baseUrl/api/me'), headers: authHeaders())
          .timeout(const Duration(seconds: 60));
      if (!mounted) return;
      if (res.statusCode == 200 || res.statusCode == 204) {
        endSession();
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(t('Hesabın silinemedi. Biraz sonra tekrar dene.', 'Your account could not be deleted. Try again in a moment.'))));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(t('Hesabın silinemedi. Bağlantını kontrol edip tekrar dene.', 'Your account could not be deleted. Check your connection and try again.'))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final name = '${_me?['displayName'] ?? _me?['name'] ?? t('Gezgin', 'Traveler')}';
    final email = '${_me?['email'] ?? ''}';
    final initial = name.isNotEmpty ? name.characters.first.toUpperCase() : '?';
    return Scaffold(
      appBar: AppBar(
        title: Text(t('Profil', 'Profile')),
        actions: [
          IconButton(
            tooltip: t('Profili düzenle', 'Edit profile'),
            icon: const Icon(Icons.edit_outlined),
            onPressed: _edit,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const SizedBox(height: 8),
          Center(
            child: CircleAvatar(
              radius: 44,
              backgroundColor: cs.primaryContainer,
              child: Text(initial,
                  style: tt.displaySmall?.copyWith(color: cs.onPrimaryContainer)),
            ),
          ),
          const SizedBox(height: 12),
          Center(child: Text(name, style: tt.titleLarge)),
          if (email.isNotEmpty)
            Center(
              child: Text(email, style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant)),
            ),
          if ('${_me?['bio'] ?? ''}'.isNotEmpty) ...[
            const SizedBox(height: 10),
            Center(
              child: Text(
                '“${_me?['bio']}”',
                textAlign: TextAlign.center,
                style: tt.bodyMedium?.copyWith(fontStyle: FontStyle.italic),
              ),
            ),
          ],
          const SizedBox(height: 24),
          ValueListenableBuilder<List<Map<String, dynamic>>>(
            valueListenable: myStickers,
            builder: (_, list, __) => StickerSummary(stickers: list),
          ),
          const SizedBox(height: 28),
          Text(t('Görünüm', 'Appearance'), style: tt.titleSmall),
          const SizedBox(height: 8),
          ValueListenableBuilder<ThemeMode>(
            valueListenable: themeMode,
            builder: (_, mode, __) => SegmentedButton<ThemeMode>(
              segments: [
                ButtonSegment(
                    value: ThemeMode.system,
                    icon: Icon(Icons.brightness_auto),
                    label: Text(t('Sistem', 'System'))),
                ButtonSegment(
                    value: ThemeMode.light,
                    icon: Icon(Icons.light_mode),
                    label: Text(t('Açık', 'Light'))),
                ButtonSegment(
                    value: ThemeMode.dark,
                    icon: Icon(Icons.dark_mode),
                    label: Text(t('Koyu', 'Dark'))),
              ],
              selected: {mode},
              onSelectionChanged: (s) {
                themeMode.value = s.first;
                savePref('theme', s.first.name);
              },
            ),
          ),
          const SizedBox(height: 28),
          Text(t('Dil', 'Language'), style: tt.titleSmall),
          const SizedBox(height: 8),
          ValueListenableBuilder<String>(
            valueListenable: appLang,
            builder: (_, lang, __) => SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'tr', label: Text('Türkçe')),
                ButtonSegment(value: 'en', label: Text('English')),
              ],
              selected: {lang},
              onSelectionChanged: (s) {
                appLang.value = s.first;
                savePref('lang', s.first);
                rebuildAll();
              },
            ),
          ),
          const SizedBox(height: 28),
          OutlinedButton.icon(
            onPressed: _changePassword,
            icon: const Icon(Icons.password),
            label: Text(t('Şifre değiştir', 'Change password')),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: endSession,
            icon: const Icon(Icons.logout),
            label: Text(t('Çıkış yap', 'Log out')),
          ),
          const SizedBox(height: 8),
          TextButton.icon(
            onPressed: openPrivacyPolicy,
            icon: const Icon(Icons.privacy_tip_outlined),
            label: Text(t('Gizlilik politikası', 'Privacy policy')),
          ),
          const SizedBox(height: 8),
          TextButton.icon(
            onPressed: _deleteAccount,
            icon: Icon(Icons.delete_forever, color: cs.error),
            label: Text(t('Hesabımı sil', 'Delete my account'), style: TextStyle(color: cs.error)),
          ),
          const SizedBox(height: 24),
          Center(
            child: Text(t('Zaino · seyahat rehberi', 'Zaino · travel guide'),
                style: tt.labelSmall?.copyWith(color: cs.onSurfaceVariant)),
          ),
        ],
      ),
    );
  }
}

// ---------------- SEYAHATLERİM ----------------
class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<dynamic> _trips = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadSaved();
    _load();
  }

  /// Sunucu cevap verene kadar (ya da internet yoksa) telefondaki kayıtlı liste görünür.
  Future<void> _loadSaved() async {
    final saved = await TripStore.trips();
    if (!mounted || saved.isEmpty || !_loading) return;
    setState(() {
      _trips = saved;
      _loading = false;
    });
  }

  Future<void> _load() async {
    try {
      final res = await http.get(
        Uri.parse('$baseUrl/api/trips?_=${DateTime.now().millisecondsSinceEpoch}'),
        headers: authHeaders(),
      );
      if (res.statusCode == 200) {
        final list = jsonDecode(utf8.decode(res.bodyBytes)) as List<dynamic>;
        TripStore.saveTrips(list).then((_) => TripStore.syncDetails(list)).ignore();
        if (!mounted) return;
        setState(() {
          _trips = list;
          _loading = false;
          _error = null;
        });
      } else {
        if (!mounted) return;
        setState(() {
          _loading = false;
          _error = t('Listen açılamadı. Biraz sonra tekrar dene.', 'Your list could not be opened. Try again in a moment.');
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = t("Zaino'ya ulaşılamadı. Bağlantını kontrol edip tekrar dene.", 'Could not reach Zaino. Check your connection and try again.');
      });
    }
  }

  Future<void> _openToday(dynamic id) =>
      Navigator.push(context, MaterialPageRoute(builder: (_) => TodayPage(tripId: id)));

  Future<void> _openTrip(dynamic id) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => TripDetailPage(tripId: id)),
    );
    // Detayda tarih değişmiş olabilir.
    await _load();
  }

  void _openCalendar() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => TripCalendarPage(trips: _trips, onOpenTrip: _openTrip),
      ),
    );
  }

  Future<void> _addTrip() async {
    final created = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(builder: (_) => const CreateTripPage()),
    );
    if (created == null) return;

    setState(() {
      _trips = [created, ..._trips.where((t) => t['id'] != created['id'])];
    });

    await Future.delayed(const Duration(milliseconds: 700));
    await _load();

    if (!mounted) return;
    if (!_trips.any((t) => t['id'] == created['id'])) {
      setState(() => _trips = [created, ..._trips]);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final today = activeTrip(_trips, DateTime.now());
    final head = <Widget>[
      if (_error != null) const OfflineNote(),
      if (today != null) TodayCard(trip: today, onTap: () => _openToday(today['id'])),
    ];
    return Scaffold(
      appBar: AppBar(
        title: Text(t('Seyahatlerim', 'My trips')),
        actions: [
          IconButton(
            tooltip: t('Seyahat takvimi', 'Trip calendar'),
            icon: const Icon(Icons.calendar_month_outlined),
            onPressed: _openCalendar,
          ),
          IconButton(
            tooltip: t('Yenile', 'Refresh'),
            icon: const Icon(Icons.refresh),
            onPressed: _load,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addTrip,
        icon: const Icon(Icons.add),
        label: Text(t('Yeni gezi', 'New trip')),
      ),
      body: _loading
          ? WaitingNote(t('Bavulunu hazırlıyorum...', 'Packing your bag...'))
          : _error != null && _trips.isEmpty
              ? ErrorNote(_error!, onRetry: _load)
              : RefreshIndicator(
                  onRefresh: _load,
                  child: _trips.isEmpty
                      ? ListView(children: [
                          const SizedBox(height: 120),
                          Icon(Icons.luggage_outlined, size: 64, color: cs.outline),
                          const SizedBox(height: 12),
                          Center(child: Text(t('Henüz bir gezin yok. Nereye gitsek?', 'No trips yet. Where shall we go?'))),
                          const SizedBox(height: 4),
                          Center(child: Text(t('İlk gezini aşağıdaki "Yeni gezi" ile kur.', 'Plan your first one with "New trip" below.'))),
                        ])
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                          itemCount: head.length + _trips.length,
                          itemBuilder: (context, i) {
                            if (i < head.length) return head[i];
                            final trip = _trips[i - head.length];
                            final days = (trip['days'] is List)
                                ? (trip['days'] as List).length
                                : (trip['dayCount'] ?? '?');
                            final start = parseDay(trip['startDate']);
                            final when = start == null
                                ? ''
                                : '\n${rangeLabel(start, parseDay(trip['endDate']))}';
                            return Card(
                              margin: const EdgeInsets.symmetric(vertical: 6),
                              child: ListTile(
                                contentPadding:
                                    const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                                leading: CircleAvatar(
                                  backgroundColor: cs.primaryContainer,
                                  child: Icon(Icons.luggage, color: cs.onPrimaryContainer),
                                ),
                                title: Text('${trip['title'] ?? ''}',
                                    style: const TextStyle(fontWeight: FontWeight.w600)),
                                subtitle: Text(
                                    t('${trip['city'] ?? ''}, ${trip['country'] ?? ''} · $days gün$when', '${trip['city'] ?? ''}, ${trip['country'] ?? ''} · $days days$when')),
                                trailing: const Icon(Icons.chevron_right),
                                onTap: () => _openTrip(trip['id']),
                              ),
                            );
                          },
                        ),
                ),
    );
  }
}

// ---------------- YENİ GEZİ ----------------
class CreateTripPage extends StatefulWidget {
  const CreateTripPage({super.key});
  @override
  State<CreateTripPage> createState() => _CreateTripPageState();
}

class _CreateTripPageState extends State<CreateTripPage> {
  final _title = TextEditingController();
  final _city = TextEditingController();
  final _country = TextEditingController();
  final _days = TextEditingController(text: '3');
  DateTime? _start;
  String? _error;
  bool _saving = false;

  Future<void> _save() async {
    final days = int.tryParse(_days.text.trim()) ?? 0;
    if (_title.text.trim().isEmpty ||
        _city.text.trim().isEmpty ||
        _country.text.trim().isEmpty ||
        days < 1 ||
        days > 30) {
      setState(() => _error = t('Başlığı, şehri ve ülkeyi yaz. Gün sayısı 1 ile 30 arasında olsun.', 'Enter a title, a city and a country. Days must be between 1 and 30.'));
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final res = await http.post(
        Uri.parse('$baseUrl/api/trips'),
        headers: authHeaders(),
        body: jsonEncode({
          'title': _title.text.trim(),
          'city': _city.text.trim(),
          'country': _country.text.trim(),
          'dayCount': days,
          if (_start != null) 'startDate': isoDay(_start!),
        }),
      );
      if (res.statusCode == 200 || res.statusCode == 201) {
        final body = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
        if (!mounted) return;
        Navigator.pop(context, {
          'id': body['id'],
          'title': body['title'] ?? _title.text.trim(),
          'city': body['city'] ?? _city.text.trim(),
          'country': body['country'] ?? _country.text.trim(),
          'dayCount': days,
          'startDate': body['startDate'],
          'endDate': body['endDate'],
        });
      } else {
        setState(() => _error = t('Kaydedilemedi. Biraz sonra tekrar dene.', 'Could not save. Try again in a moment.'));
      }
    } catch (e) {
      setState(() => _error = t("Zaino'ya ulaşılamadı. Bağlantını kontrol edip tekrar dene.", 'Could not reach Zaino. Check your connection and try again.'));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(t('Yeni gezi', 'New trip'))),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          TextField(
              controller: _title,
              decoration: InputDecoration(
                  labelText: t('Başlık', 'Title'), border: OutlineInputBorder())),
          const SizedBox(height: 12),
          TextField(
              controller: _city,
              decoration: InputDecoration(
                  labelText: t('Şehir', 'City'), border: OutlineInputBorder())),
          const SizedBox(height: 12),
          TextField(
              controller: _country,
              decoration: InputDecoration(
                  labelText: t('Ülke', 'Country'), border: OutlineInputBorder())),
          const SizedBox(height: 12),
          TextField(
              controller: _days,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                  labelText: t('Gün sayısı', 'Number of days'), border: OutlineInputBorder())),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () async {
              final picked = await pickTripStart(context, _start);
              if (picked != null) setState(() => _start = picked);
            },
            icon: const Icon(Icons.event_outlined),
            label: Text(_start == null
                ? t('Başlangıç tarihi (isteğe bağlı)', 'Start date (optional)')
                : '${t('Başlangıç', 'Start')}: ${dayLabel(_start!)} ${_start!.year}'),
          ),
          if (_start != null)
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => setState(() => _start = null),
                child: Text(t('Tarihi kaldır', 'Clear date')),
              ),
            ),
          const SizedBox(height: 12),
          if (_error != null)
            Text(_error!, style: const TextStyle(color: Colors.red)),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: _saving ? null : _save,
            child: Text(_saving ? t('Kaydediliyor...', 'Saving...') : t('Kaydet', 'Save')),
          ),
        ],
      ),
    );
  }
}

// ---------------- GEZİ DETAYI ----------------
class TripDetailPage extends StatefulWidget {
  final dynamic tripId;
  const TripDetailPage({super.key, required this.tripId});
  @override
  State<TripDetailPage> createState() => _TripDetailPageState();
}

class _TripDetailPageState extends State<TripDetailPage> {
  Map<String, dynamic>? _trip;
  String? _error;
  bool _offline = false;

  @override
  void initState() {
    super.initState();
    _loadSaved();
    _load();
  }

  Future<void> _loadSaved() async {
    final saved = await TripStore.trip(widget.tripId);
    if (mounted && saved != null && _trip == null) setState(() => _trip = saved);
  }

  /// Sunucudan gelen geziyi gösterir ve internetsiz açılabilsin diye telefona kaydeder.
  void _show(Map<String, dynamic> trip) {
    TripStore.saveTrip(trip).ignore();
    if (!mounted) return;
    setState(() {
      _trip = trip;
      _error = null;
      _offline = false;
    });
  }

  void _msg(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _load() async {
    try {
      final res = await http.get(
        Uri.parse(
            '$baseUrl/api/trips/${widget.tripId}?_=${DateTime.now().millisecondsSinceEpoch}'),
        headers: authHeaders(),
      );
      if (res.statusCode == 200) {
        _show(jsonDecode(utf8.decode(res.bodyBytes)));
      } else {
        if (!mounted) return;
        setState(() => _error = t('Gezin açılamadı. Biraz sonra tekrar dene.', 'Your trip could not be opened. Try again in a moment.'));
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        if (_trip != null) {
          _offline = true;
        } else {
          _error = t("Zaino'ya ulaşılamadı. Bağlantını kontrol edip tekrar dene.", 'Could not reach Zaino. Check your connection and try again.');
        }
      });
    }
  }

  Future<void> _setStart(DateTime? date) async {
    try {
      final res = await http.put(
        Uri.parse('$baseUrl/api/trips/${widget.tripId}/start-date'),
        headers: authHeaders(),
        body: jsonEncode({'startDate': date == null ? null : isoDay(date)}),
      );
      if (res.statusCode == 200) {
        _show(jsonDecode(utf8.decode(res.bodyBytes)));
      } else {
        _msg(t('Tarih kaydedilemedi. Biraz sonra tekrar dene.', 'Could not save the date. Try again in a moment.'));
      }
    } catch (e) {
      _msg(t("Zaino'ya ulaşılamadı. Bağlantını kontrol edip tekrar dene.", 'Could not reach Zaino. Check your connection and try again.'));
    }
  }

  Future<void> _pickStart() async {
    final picked = await pickTripStart(context, parseDay(_trip?['startDate']));
    if (picked != null) await _setStart(picked);
  }

  Widget _dateCard() {
    final cs = Theme.of(context).colorScheme;
    final start = parseDay(_trip?['startDate']);
    if (start == null) {
      return Card(
        margin: const EdgeInsets.only(bottom: 16),
        child: ListTile(
          leading: Icon(Icons.event_outlined, color: cs.primary),
          title: Text(t('Ne zaman yola çıkıyorsun?', 'When are you setting off?')),
          subtitle: Text(t('Tarih seçersen takvimde görünür ve telefon takvimine ekleyebilirsin.',
              'Pick a date to see it in the calendar and add it to your phone calendar.')),
          trailing: FilledButton.tonal(onPressed: _pickStart, child: Text(t('Tarih seç', 'Pick date'))),
        ),
      );
    }
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.event, color: cs.primary),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(rangeLabel(start, parseDay(_trip?['endDate'])),
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                ),
                IconButton(
                  tooltip: t('Tarihi değiştir', 'Change date'),
                  icon: const Icon(Icons.edit_calendar_outlined),
                  onPressed: _pickStart,
                ),
                IconButton(
                  tooltip: t('Tarihi kaldır', 'Clear date'),
                  icon: const Icon(Icons.event_busy_outlined),
                  onPressed: () => _setStart(null),
                ),
              ],
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () => addTripToCalendar(context, widget.tripId),
                icon: const Icon(Icons.edit_calendar),
                label: Text(t('Telefon takvimine ekle', 'Add to phone calendar')),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _addStop(int dayNumber) async {
    final name = TextEditingController();
    final note = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(t('$dayNumber. gün - durak ekle', 'Day $dayNumber - add stop')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
                controller: name,
                autofocus: true,
                decoration: InputDecoration(
                    labelText: t('Yer adı', 'Place name'), border: OutlineInputBorder())),
            const SizedBox(height: 12),
            TextField(
                controller: note,
                decoration: InputDecoration(
                    labelText: t('Not (isteğe bağlı)', 'Note (optional)'), border: OutlineInputBorder())),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(t('Vazgeç', 'Cancel'))),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(t('Ekle', 'Add'))),
        ],
      ),
    );
    if (ok != true || name.text.trim().isEmpty) return;
    try {
      final res = await http.post(
        Uri.parse('$baseUrl/api/trips/${widget.tripId}/stops'),
        headers: authHeaders(),
        body: jsonEncode({
          'dayNumber': dayNumber,
          'name': name.text.trim(),
          'latitude': null,
          'longitude': null,
          'note': note.text.trim().isEmpty ? null : note.text.trim(),
        }),
      );
      if (res.statusCode != 200 && res.statusCode != 201) {
        _msg(t('Eklenemedi. Biraz sonra tekrar dene.', 'Could not add it. Try again in a moment.'));
      }
    } catch (e) {
      _msg(t("Zaino'ya ulaşılamadı. Bağlantını kontrol edip tekrar dene.", 'Could not reach Zaino. Check your connection and try again.'));
    }
    await _load();
  }

  // position: gün içindeki yeni sıra (1'den başlar)
  Future<void> _move(dynamic stopId, int dayNumber, int position) async {
    try {
      final res = await http.put(
        Uri.parse('$baseUrl/api/trips/${widget.tripId}/stops/$stopId/move'),
        headers: authHeaders(),
        body: jsonEncode({'dayNumber': dayNumber, 'position': position}),
      );
      if (res.statusCode != 200 && res.statusCode != 204) {
        _msg(t('Taşınamadı. Biraz sonra tekrar dene.', 'Could not move it. Try again in a moment.'));
      }
    } catch (e) {
      _msg(t("Zaino'ya ulaşılamadı. Bağlantını kontrol edip tekrar dene.", 'Could not reach Zaino. Check your connection and try again.'));
    }
    await _load();
  }

  Future<void> _delete(dynamic stopId) async {
    try {
      final res = await http.delete(
        Uri.parse('$baseUrl/api/trips/${widget.tripId}/stops/$stopId'),
        headers: authHeaders(),
      );
      if (res.statusCode != 200 && res.statusCode != 204) {
        _msg(t('Silinemedi. Biraz sonra tekrar dene.', 'Could not delete it. Try again in a moment.'));
      }
    } catch (e) {
      _msg(t("Zaino'ya ulaşılamadı. Bağlantını kontrol edip tekrar dene.", 'Could not reach Zaino. Check your connection and try again.'));
    }
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final days = (_trip?['days'] as List<dynamic>?) ?? [];
    return Scaffold(
      appBar: AppBar(
        title: Text('${_trip?['title'] ?? t('Gezi', 'Trip')}'),
        actions: [
          if (_trip != null)
            IconButton(
              tooltip: t('Haritada gör', 'View on map'),
              icon: const Icon(Icons.map_outlined),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => TripMapPage(trip: _trip!)),
              ),
            ),
          if (_trip != null)
            IconButton(
              tooltip: t('Çantamı hazırla', 'Pack my bag'),
              icon: const Icon(Icons.backpack_outlined),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => SmartBagPage.forTrip(_trip!)),
              ),
            ),
          if (_trip != null)
            IconButton(
              tooltip: t('Paylaş', 'Share'),
              icon: const Icon(Icons.share_outlined),
              onPressed: () => shareTrip(context, _trip!, _show),
            ),
        ],
      ),
      body: _error != null
          ? ErrorNote(_error!, onRetry: _load)
          : _trip == null
              ? WaitingNote(t('Gezini açıyorum...', 'Opening your trip...'))
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    if (_offline) const OfflineNote(),
                    _dateCard(),
                    for (final d in days) ...[
                      Text(
                          t('${d['dayNumber']}. Gün', 'Day ${d['dayNumber']}') +
                              (parseDay(d['date']) == null ? '' : ' · ${dayLabel(parseDay(d['date'])!)}'),
                          style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: Theme.of(context).colorScheme.primary)),
                      const SizedBox(height: 6),
                      if ((d['stops'] as List<dynamic>? ?? []).isEmpty)
                        Padding(
                          padding: EdgeInsets.only(bottom: 8),
                          child: Text(t('Bu gün henüz boş', 'This day is still open')),
                        ),
                      ..._stopCards(d),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: TextButton.icon(
                          onPressed: () => _addStop(d['dayNumber'] as int),
                          icon: const Icon(Icons.add_location_alt_outlined),
                          label: Text(t('Durak ekle', 'Add stop')),
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                  ],
                ),
    );
  }

  List<Widget> _stopCards(Map<String, dynamic> day) {
    final stops = (day['stops'] as List<dynamic>? ?? []);
    final dayNumber = day['dayNumber'] as int;
    final cards = <Widget>[];
    for (var i = 0; i < stops.length; i++) {
      final s = stops[i];
      final isFirst = i == 0;
      final isLast = i == stops.length - 1;
      cards.add(Card(
        child: ListTile(
          leading: CircleAvatar(radius: 14, child: Text('${i + 1}')),
          title: Text('${s['name']}'),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (s['note'] != null && '${s['note']}'.isNotEmpty) Text('${s['note']}'),
              OpenNowButton(
                name: s['name'],
                city: _trip!['city'],
                style: TextButton.styleFrom(padding: EdgeInsets.zero, alignment: Alignment.centerLeft),
              ),
            ],
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                tooltip: t('Yukarı', 'Up'),
                icon: const Icon(Icons.arrow_upward),
                onPressed: isFirst ? null : () => _move(s['id'], dayNumber, i),
              ),
              IconButton(
                tooltip: t('Aşağı', 'Down'),
                icon: const Icon(Icons.arrow_downward),
                onPressed: isLast ? null : () => _move(s['id'], dayNumber, i + 2),
              ),
              IconButton(
                tooltip: t('Sil', 'Delete'),
                icon: const Icon(Icons.delete_outline),
                onPressed: () => _delete(s['id']),
              ),
            ],
          ),
        ),
      ));
    }
    return cards;
  }
}

// ---------------- YAPAY ZEKÂ REHBERİ ----------------
class _GuideLine {
  final String text;
  final bool isHeader;
  final String? favType; // PLACE / FOOD
  final String? favName;
  final String? note;
  _GuideLine(this.text,
      {this.isHeader = false, this.favType, this.favName, this.note});
}

class AiGuidePage extends StatefulWidget {
  const AiGuidePage({super.key, this.initialCity, this.initialCountry});
  final String? initialCity;
  final String? initialCountry;
  @override
  State<AiGuidePage> createState() => _AiGuidePageState();
}

class _AiGuidePageState extends State<AiGuidePage> {
  final _city = TextEditingController(text: cityn('Roma'));
  final _country = TextEditingController(text: cn('İtalya'));
  List<_GuideLine>? _lines;
  String _genCity = '';
  String _genCountry = '';
  String? _error;
  bool _loading = false;
  final Map<String, dynamic> _favIds = {}; // "TYPE|ad" -> favori id

  @override
  void initState() {
    super.initState();
    if (widget.initialCity != null) {
      _city.text = widget.initialCity!;
      _country.text = widget.initialCountry ?? '';
      WidgetsBinding.instance.addPostFrameCallback((_) => _generate());
    }
  }

  String _extractText(dynamic json) {
    if (json is String) return json;
    if (json is Map) {
      for (final k in ['answer', 'text', 'content', 'response', 'reply', 'message', 'result']) {
        if (json[k] is String) return json[k] as String;
      }
      for (final v in json.values) {
        if (v is String) return v;
      }
    }
    return jsonEncode(json);
  }

  List<_GuideLine> _parse(String text) {
    final result = <_GuideLine>[];
    String section = '';
    for (final raw in text.split('\n')) {
      final line = raw.trim();
      if (line.isEmpty) continue;
      final clean = line
          .replaceAll(RegExp(r'^[#*\s]+'), '')
          .replaceAll(RegExp(r'[*\s:]+$'), '');
      final isHeader = clean.length < 40 &&
          (clean.startsWith('Kısaca') ||
              clean.startsWith('Mutlaka') ||
              clean.startsWith('Ne yenir') ||
              clean.startsWith('İpucu') ||
              clean.startsWith('Ipucu') ||
              clean.startsWith('Overview') ||
              clean.startsWith('Must') ||
              clean.startsWith('What to eat') ||
              clean.startsWith('Tips'));
      if (isHeader) {
        if (clean.startsWith('Mutlaka') || clean.startsWith('Must')) {
          section = 'PLACE';
        } else if (clean.startsWith('Ne yenir') || clean.startsWith('What to eat')) {
          section = 'FOOD';
        } else {
          section = '';
        }
        result.add(_GuideLine(clean, isHeader: true));
        continue;
      }
      final body = line.replaceAll(RegExp(r'^([-•*]|\d+[.)])\s*'), '').replaceAll('**', '');
      if (section == 'PLACE' || section == 'FOOD') {
        var name = body.split(RegExp(r'\s[-–—:]\s|:\s|\s[-–—]\s')).first.trim();
        if (name.length > 80) name = name.substring(0, 80);
        String? note;
        if (body.length > name.length) {
          var rest = body
              .substring(name.length)
              .replaceFirst(RegExp(r'^\s*[-–—:]\s*'), '')
              .trim();
          if (rest.length > 500) rest = rest.substring(0, 500);
          if (rest.isNotEmpty) note = rest;
        }
        result.add(_GuideLine(body, favType: section, favName: name, note: note));
      } else {
        result.add(_GuideLine(body));
      }
    }
    return result;
  }

  Future<void> _generate() async {
    final city = _city.text.trim();
    final country = _country.text.trim();
    if (city.isEmpty || country.isEmpty) {
      setState(() => _error = t('Nereye gidiyoruz? Şehri ve ülkeyi yaz.', 'Where to? Enter a city and a country.'));
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
      _lines = null;
      _favIds.clear();
    });
    try {
      final res = await http
          .post(
            Uri.parse('$baseUrl/api/ai'),
            headers: authHeaders(),
            body: jsonEncode({'task': 'GUIDE', 'city': city, 'country': country, 'lang': appLang.value}),
          )
          .timeout(const Duration(seconds: 90));
      if (res.statusCode == 200) {
        final body = jsonDecode(utf8.decode(res.bodyBytes));
        if (!mounted) return;
        setState(() {
          _genCity = city;
          _genCountry = country;
          _lines = _parse(_extractText(body));
        });
      } else {
        setState(() => _error = res.statusCode == 429
            ? aiLimitText()
            : t('Rehberin hazırlanamadı. Biraz sonra tekrar dene.', 'Your guide could not be prepared. Try again in a moment.'));
      }
    } catch (e) {
      setState(() => _error = t('Rehberin hazırlanamadı. Bağlantını kontrol edip tekrar dene.', 'Your guide could not be prepared. Check your connection and try again.'));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _msg(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _toggleFav(String type, String name) async {
    final key = '$type|$name';
    try {
      if (_favIds.containsKey(key)) {
        final res = await http.delete(
          Uri.parse('$baseUrl/api/favorites/${_favIds[key]}'),
          headers: authHeaders(),
        );
        if (res.statusCode == 200 || res.statusCode == 204) {
          setState(() => _favIds.remove(key));
        } else {
          _msg(t('Kaldırılamadı. Biraz sonra tekrar dene.', 'Could not remove it. Try again in a moment.'));
        }
      } else {
        final res = await http.post(
          Uri.parse('$baseUrl/api/favorites'),
          headers: authHeaders(),
          body: jsonEncode({
            'type': type,
            'name': name,
            'city': _genCity,
            'country': _genCountry,
          }),
        );
        if (res.statusCode == 200 || res.statusCode == 201) {
          final body = jsonDecode(utf8.decode(res.bodyBytes));
          setState(() => _favIds[key] = body['id']);
        } else {
          _msg(t('Favorilerine eklenemedi. Biraz sonra tekrar dene.', 'Could not add it to your favorites. Try again in a moment.'));
        }
      }
    } catch (e) {
      _msg(t("Zaino'ya ulaşılamadı. Bağlantını kontrol edip tekrar dene.", 'Could not reach Zaino. Check your connection and try again.'));
    }
  }

  Future<void> _addToTrip(String name, String? note) async {
    List<dynamic> trips;
    try {
      final res = await http.get(
        Uri.parse('$baseUrl/api/trips?_=${DateTime.now().millisecondsSinceEpoch}'),
        headers: authHeaders(),
      );
      if (res.statusCode != 200) {
        _msg(t('Gezilerin açılamadı. Biraz sonra tekrar dene.', 'Your trips could not be opened. Try again in a moment.'));
        return;
      }
      trips = jsonDecode(utf8.decode(res.bodyBytes)) as List<dynamic>;
    } catch (e) {
      _msg(t("Zaino'ya ulaşılamadı. Bağlantını kontrol edip tekrar dene.", 'Could not reach Zaino. Check your connection and try again.'));
      return;
    }
    if (trips.isEmpty) {
      _msg(t('Önce bir gezi kuralım: Seyahatlerim ekranından ekleyebilirsin.', 'You need a trip first. Add one from My trips.'));
      return;
    }
    if (!mounted) return;
    final trip = await showDialog<dynamic>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: Text(t('Hangi geziye eklensin?', 'Add to which trip?')),
        children: [
          for (final t in trips)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(ctx, t),
              child: Text('${t['title']} (${t['city']})'),
            ),
        ],
      ),
    );
    if (trip == null || !mounted) return;
    final dayCount = (trip['dayCount'] as num?)?.toInt() ?? 1;
    final day = await showDialog<int>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: Text(t('Hangi güne?', 'Which day?')),
        children: [
          for (var d = 1; d <= dayCount; d++)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(ctx, d),
              child: Text(t('$d. gün', 'Day $d')),
            ),
        ],
      ),
    );
    if (day == null) return;
    try {
      final res = await http.post(
        Uri.parse('$baseUrl/api/trips/${trip['id']}/stops'),
        headers: authHeaders(),
        body: jsonEncode({
          'dayNumber': day,
          'name': name,
          'latitude': null,
          'longitude': null,
          'note': note,
        }),
      );
      if (res.statusCode == 200 || res.statusCode == 201) {
        _msg(t('"$name" ${trip['title']} gezisinin $day. gününe eklendi.', '"$name" added to day $day of ${trip['title']}.'));
      } else {
        _msg(t('Eklenemedi. Biraz sonra tekrar dene.', 'Could not add it. Try again in a moment.'));
      }
    } catch (e) {
      _msg(t("Zaino'ya ulaşılamadı. Bağlantını kontrol edip tekrar dene.", 'Could not reach Zaino. Check your connection and try again.'));
    }
  }

  Widget _favButton(String type, String name) {
    final isFav = _favIds.containsKey('$type|$name');
    return IconButton(
      tooltip: isFav ? t('Favoriden çıkar', 'Remove from favorites') : t('Favorilere ekle', 'Add to favorites'),
      icon: Icon(isFav ? Icons.favorite : Icons.favorite_border,
          color: isFav ? Colors.red : null),
      onPressed: () => _toggleFav(type, name),
    );
  }

  Widget _form() {
    return Column(
      children: [
        TextField(
          controller: _city,
          decoration: InputDecoration(
              labelText: t('Şehir', 'City'), prefixIcon: Icon(Icons.location_city)),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _country,
          decoration: InputDecoration(
              labelText: t('Ülke', 'Country'), prefixIcon: Icon(Icons.flag_outlined)),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          height: 48,
          child: FilledButton.icon(
            onPressed: _loading ? null : _generate,
            icon: const Icon(Icons.auto_awesome),
            label: Text(_loading ? t('Rehberini yazıyorum...', 'Writing your guide...') : t('Rehber oluştur', 'Create guide')),
          ),
        ),
      ],
    );
  }

  IconData _sectionIcon(String header) {
    if (header.startsWith('Mutlaka') || header.startsWith('Must')) return Icons.place_outlined;
    if (header.startsWith('Ne yenir') || header.startsWith('What to eat')) {
      return Icons.restaurant_outlined;
    }
    if (header.startsWith('İpucu') || header.startsWith('Ipucu') || header.startsWith('Tips')) {
      return Icons.lightbulb_outline;
    }
    return Icons.info_outline;
  }

  Widget _lineRow(_GuideLine l, ColorScheme cs) {
    if (l.favType == null) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: SelectableText(l.text, style: const TextStyle(fontSize: 15, height: 1.45)),
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 8),
              child: SelectableText.rich(
                TextSpan(
                  style: const TextStyle(fontSize: 15, height: 1.45),
                  children: [
                    TextSpan(
                      text: l.favName,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    if (l.note != null) TextSpan(text: ' — ${l.note}'),
                  ],
                ),
              ),
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                tooltip: t('Gezime ekle', 'Add to my trip'),
                icon: const Icon(Icons.add_location_alt_outlined),
                onPressed: () => _addToTrip(l.favName!, l.note),
              ),
              _favButton(l.favType!, l.favName!),
            ],
          ),
        ],
      ),
    );
  }

  List<Widget> _sections(List<_GuideLine> lines, ColorScheme cs) {
    final cards = <Widget>[];
    String? header;
    var items = <_GuideLine>[];

    void flush() {
      if (header == null && items.isEmpty) return;
      cards.add(
        Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 8, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (header != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4, right: 8),
                    child: Row(
                      children: [
                        Icon(_sectionIcon(header!), color: cs.primary),
                        const SizedBox(width: 8),
                        Text(header!,
                            style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                                color: cs.primary)),
                      ],
                    ),
                  ),
                for (final l in items) _lineRow(l, cs),
              ],
            ),
          ),
        ),
      );
      header = null;
      items = <_GuideLine>[];
    }

    for (final l in lines) {
      if (l.isHeader) {
        flush();
        header = l.text;
      } else {
        items.add(l);
      }
    }
    flush();
    return cards;
  }

  @override
  Widget build(BuildContext context) {
    final lines = _lines;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: Text(t('Seyahat rehberi', 'Travel guide'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (lines != null) ...[
            CityPhotos(
              key: ValueKey('$_genCity|$_genCountry'),
              city: _genCity,
              country: _genCountry,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(_genCity,
                          style: tt.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
                      Text(_genCountry,
                          style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant)),
                    ],
                  ),
                ),
                FilledButton.tonalIcon(
                  onPressed: () => _toggleFav('CITY', _genCity),
                  icon: Icon(
                    _favIds.containsKey('CITY|$_genCity')
                        ? Icons.favorite
                        : Icons.favorite_border,
                    color: _favIds.containsKey('CITY|$_genCity') ? Colors.red : null,
                  ),
                  label: Text(_favIds.containsKey('CITY|$_genCity')
                      ? t('Favoride', 'In favorites')
                      : t('Şehri favorile', 'Favorite this city')),
                ),
              ],
            ),
            const SizedBox(height: 12),
            WeatherCard(
              key: ValueKey('w$_genCity|$_genCountry'),
              city: _genCity,
              country: _genCountry,
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: FilledButton.icon(
                onPressed: () => planTripWithAi(context, _genCity, _genCountry),
                icon: const Icon(Icons.auto_awesome_motion),
                label: Text(t('Bu şehir için gezi planı oluştur',
                    'Create a trip plan for this city')),
              ),
            ),
            const SizedBox(height: 12),
            ..._sections(lines, cs),
            Card(
              margin: EdgeInsets.zero,
              child: ExpansionTile(
                shape: const Border(),
                collapsedShape: const Border(),
                leading: const Icon(Icons.travel_explore),
                title: Text(t('Başka şehir ara', 'Search another city')),
                childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                children: [_form()],
              ),
            ),
          ] else ...[
            Card(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: _form(),
              ),
            ),
          ],
          if (_loading)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: CircularProgressIndicator()),
            ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(_error!, style: TextStyle(color: cs.error)),
            ),
        ],
      ),
    );
  }
}

// ---------------- FAVORİLER ----------------
class FavoritesPage extends StatefulWidget {
  const FavoritesPage({super.key});
  @override
  State<FavoritesPage> createState() => _FavoritesPageState();
}

class _FavoritesPageState extends State<FavoritesPage> {
  List<dynamic> _items = [];
  bool _loading = true;
  String? _error;
  String _filter = 'ALL';

  Map<String, String> get _labels => {
        'PLACE': t('Yer', 'Place'),
        'FOOD': t('Yemek', 'Food'),
        'RESTAURANT': t('Restoran', 'Restaurant'),
        'CITY': t('Şehir', 'City'),
      };

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final res = await http.get(
        Uri.parse('$baseUrl/api/favorites?_=${DateTime.now().millisecondsSinceEpoch}'),
        headers: authHeaders(),
      );
      if (res.statusCode == 200) {
        if (!mounted) return;
        setState(() {
          _items = jsonDecode(utf8.decode(res.bodyBytes)) as List<dynamic>;
          _loading = false;
          _error = null;
        });
      } else {
        if (!mounted) return;
        setState(() {
          _loading = false;
          _error = t('Listen açılamadı. Biraz sonra tekrar dene.', 'Your list could not be opened. Try again in a moment.');
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = t("Zaino'ya ulaşılamadı. Bağlantını kontrol edip tekrar dene.", 'Could not reach Zaino. Check your connection and try again.');
      });
    }
  }

  Future<void> _delete(dynamic id) async {
    try {
      await http.delete(
        Uri.parse('$baseUrl/api/favorites/$id'),
        headers: authHeaders(),
      );
    } catch (_) {}
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final shown = _filter == 'ALL'
        ? _items
        : _items.where((f) => f['type'] == _filter).toList();
    return Scaffold(
      appBar: AppBar(
        title: Text(t('Favorilerim', 'My favorites')),
        actions: [IconButton(icon: const Icon(Icons.refresh), onPressed: _load)],
      ),
      body: _loading
          ? WaitingNote(t('Sevdiklerini topluyorum...', 'Gathering your favorites...'))
          : _error != null
              ? ErrorNote(_error!, onRetry: _load)
              : Column(
                  children: [
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      child: Row(
                        children: [
                          for (final e in {
                            'ALL': t('Tümü', 'All'),
                            'PLACE': t('Yerler', 'Places'),
                            'FOOD': t('Yemekler', 'Foods'),
                            'RESTAURANT': t('Restoranlar', 'Restaurants'),
                            'CITY': t('Şehirler', 'Cities'),
                          }.entries)
                            Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: ChoiceChip(
                                label: Text(e.value),
                                selected: _filter == e.key,
                                onSelected: (_) => setState(() => _filter = e.key),
                              ),
                            ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: shown.isEmpty
                          ? Center(child: Text(t('Sevdiğin yerler burada birikecek.', 'The places you love will gather here.')))
                          : ListView.builder(
                              itemCount: shown.length,
                              itemBuilder: (context, i) {
                                final f = shown[i];
                                final label = _labels[f['type']] ?? '${f['type']}';
                                return ListTile(
                                  leading: const Icon(Icons.favorite, color: Colors.red),
                                  title: Text('${f['name']}'),
                                  subtitle: Text('$label · ${f['city']}, ${f['country']}'),
                                  trailing: IconButton(
                                    tooltip: t('Kaldır', 'Remove'),
                                    icon: const Icon(Icons.delete_outline),
                                    onPressed: () => _delete(f['id']),
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                ),
    );
  }
}
