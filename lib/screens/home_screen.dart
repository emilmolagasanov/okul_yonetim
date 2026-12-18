import 'package:material_ui/material_ui.dart';
import '../database/db_helper.dart';
import '../models/kisi.dart';
import 'login_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final DbHelper _dbHelper = DbHelper();

  List<Kisi> ogretmenler = [];
  List<Kisi> ogrenciler = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _verileriYukle();
  }

  // SQLite'dan güncel verileri çekip ekranı yeniler
  Future<void> _verileriYukle() async {
    final gelenOgretmenler = await _dbHelper.kisileriGetir('Ogretmen');
    final gelenOgrenciler = await _dbHelper.kisileriGetir('Ogrenci');
    setState(() {
      ogretmenler = gelenOgretmenler;
      ogrenciler = gelenOgrenciler;
    });
  }

  // Yeni Öğretmen veya Öğrenci Ekleme Penceresi (AlertDialog)
  void _eklemeDialogGoster() {
    String aktifRol = _tabController.index == 0 ? 'Ogretmen' : 'Ogrenci';
    String baslik = aktifRol == 'Ogretmen' ? 'Yeni Öğretmen Ekle' : 'Yeni Öğrenci Ekle';
    String alanEtiketi = aktifRol == 'Ogretmen' ? 'Ünvan (Örn: Doç. Dr.)' : 'Bölüm / Sınıf';

    TextEditingController adCtrl = TextEditingController();
    TextEditingController soyadCtrl = TextEditingController();
    TextEditingController detayCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(baslik),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: adCtrl, decoration: const InputDecoration(labelText: "Ad")),
            TextField(controller: soyadCtrl, decoration: const InputDecoration(labelText: "Soyad")),
            TextField(controller: detayCtrl, decoration: InputDecoration(labelText: alanEtiketi)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("İptal"),
          ),
          ElevatedButton(
            onPressed: () async {
              if (adCtrl.text.isNotEmpty && soyadCtrl.text.isNotEmpty) {
                Kisi yeniKisi = Kisi(
                  ad: adCtrl.text,
                  soyad: soyadCtrl.text,
                  unvanVeyaBolum: detayCtrl.text,
                  rol: aktifRol,
                );
                await _dbHelper.kisiEkle(yeniKisi);
                if (mounted) Navigator.pop(context);
                _verileriYukle();
              }
            },
            child: const Text("Kaydet"),
          ),
        ],
      ),
    );
  }

  // Kaydırarak Silme (Dismissible) destekli Liste Oluşturucu
  Widget _listeOlustur(List<Kisi> liste) {
    if (liste.isEmpty) {
      return const Center(child: Text("Henüz kayıt bulunmuyor."));
    }
    return ListView.builder(
      itemCount: liste.length,
      itemBuilder: (context, index) {
        final kisi = liste[index];
        return Dismissible(
          key: Key(kisi.id.toString()),
          direction: DismissDirection.endToStart, // Sağdan sola kaydırma
          background: Container(
            color: Colors.red,
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: const Icon(Icons.delete, color: Colors.white),
          ),
          onDismissed: (direction) async {
            await _dbHelper.kisiSil(kisi.id!);
            setState(() {
              liste.removeAt(index);
            });
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text("${kisi.ad} ${kisi.soyad} silindi")),
              );
            }
          },
          child: Card(
            margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            child: ListTile(
              leading: CircleAvatar(
                child: Icon(kisi.rol == 'Ogretmen' ? Icons.person : Icons.school),
              ),
              title: Text("${kisi.unvanVeyaBolum} ${kisi.ad} ${kisi.soyad}"),
              subtitle: Text("Rol: ${kisi.rol} (Silmek için sola kaydırın)"),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Öğretmen & Öğrenci Yönetimi"),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const LoginScreen()),
              );
            },
          )
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(icon: Icon(Icons.person), text: "Öğretmenler"),
            Tab(icon: Icon(Icons.school), text: "Öğrenciler"),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _listeOlustur(ogretmenler),
          _listeOlustur(ogrenciler),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _eklemeDialogGoster,
        child: const Icon(Icons.add),
      ),
    );
  }
}