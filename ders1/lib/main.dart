import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Şifreli Uygulama',
      theme: ThemeData(primarySwatch: Colors.deepPurple),
      home: const SifreSayfasi(),
    );
  }
}

// ─── Şifre Sayfası ───────────────────────────────────────────
class SifreSayfasi extends StatefulWidget {
  const SifreSayfasi({super.key});

  @override
  State<SifreSayfasi> createState() => _SifreSayfasiState();
}

class _SifreSayfasiState extends State<SifreSayfasi> {
  final TextEditingController _controller = TextEditingController();
  bool _sifreVarMi = false;
  bool _yuklendi = false;

  @override
  void initState() {
    super.initState();
    _sifreyiKontrolEt();
  }

  // SharedPreferences'tan şifre kayıtlı mı diye bak
  Future<void> _sifreyiKontrolEt() async {
    final prefs = await SharedPreferences.getInstance();
    final kayitliSifre = prefs.getString('sifre');
    setState(() {
      _sifreVarMi = kayitliSifre != null && kayitliSifre.isNotEmpty;
      _yuklendi = true;
    });
  }

  // Şifreyi kaydet (ilk defa)
  Future<void> _sifreyiKaydet() async {
    final girilenSifre = _controller.text.trim();
    if (girilenSifre.isEmpty) {
      _mesajGoster('Lütfen bir şifre girin!', Colors.red);
      return;
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('sifre', girilenSifre);
    _mesajGoster('Şifre kaydedildi! Giriş yapabilirsiniz.', Colors.green);
    setState(() {
      _sifreVarMi = true;
    });
    _controller.clear();
  }

  // Şifreyi kontrol et (giriş)
  Future<void> _girisYap() async {
    final girilenSifre = _controller.text.trim();
    final prefs = await SharedPreferences.getInstance();
    final kayitliSifre = prefs.getString('sifre');

    if (girilenSifre == kayitliSifre) {
      _mesajGoster('Giriş başarılı! Hoş geldiniz 🎉', Colors.green);
      _controller.clear();
      // Kısa bekleyip ana sayfaya geç
      await Future.delayed(const Duration(milliseconds: 800));
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const AnaSayfa()),
        );
      }
    } else {
      _mesajGoster('Yanlış şifre! Tekrar deneyin.', Colors.red);
      _controller.clear();
    }
  }

  // SnackBar bildirimi
  void _mesajGoster(String mesaj, Color renk) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mesaj),
        backgroundColor: renk,
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!_yuklendi) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_sifreVarMi ? 'Giriş Yap' : 'Şifre Belirle'),
        backgroundColor: Colors.deepPurpleAccent,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                _sifreVarMi
                    ? 'Şifrenizi giriniz'
                    : 'Şifre belirleyiniz',
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 24),
              TextField(
                controller: _controller,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: _sifreVarMi ? 'Şifre' : 'Yeni Şifre',
                  border: const OutlineInputBorder(),
                  prefixIcon: const Icon(Icons.lock),
                ),
                onSubmitted: (_) => _sifreVarMi ? _girisYap() : _sifreyiKaydet(),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _sifreVarMi ? _girisYap : _sifreyiKaydet,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepPurpleAccent,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: Text(
                    _sifreVarMi ? 'Giriş Yap' : 'Kaydet',
                    style: const TextStyle(fontSize: 16),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Ana Sayfa (giriş sonrası) ────────────────────────────────
class AnaSayfa extends StatefulWidget {
  const AnaSayfa({super.key});

  @override
  State<AnaSayfa> createState() => _AnaSayfaState();
}

class _AnaSayfaState extends State<AnaSayfa> {
  Color _arkaPlan = Colors.yellow;

  void _degistir() {
    setState(() {
      _arkaPlan = Colors.greenAccent;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _arkaPlan,
      appBar: AppBar(
        title: const Text('Kitaplarım'),
        backgroundColor: Colors.deepPurpleAccent,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: ElevatedButton(
          onPressed: _degistir,
          child: const Text('Tıkla'),
        ),
      ),
    );
  }
}