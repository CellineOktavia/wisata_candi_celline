import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:encrypt/encrypt.dart' as encrypt;
import 'package:wisata_candi_celline/widgets/profile_info_item.dart';
import 'package:wisata_candi_celline/providers/favorite_provider.dart';
import 'package:wisata_candi_celline/providers/auth_provider.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  // 1. Deklarasi variabel state
  String fullName = '';
  String userName = '';
  int favoriteCandiCount = 0;
  final counter = ValueNotifier<int>(0);

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  // Tugas 1: Memuat dan mendekripsi data pengguna dari SharedPreferences
  Future<void> _loadUserData() async {
    final prefs = await SharedPreferences.getInstance();
    final isSignedIn = prefs.getBool('isSignedIn') ?? false;

    if (!isSignedIn) {
      setState(() {
        fullName = '';
        userName = '';
      });
      return;
    }

    final encryptedFullName = prefs.getString('fullname') ?? '';
    final encryptedUsername = prefs.getString('username') ?? '';
    final keyString = prefs.getString('key') ?? '';
    final ivString = prefs.getString('iv') ?? '';

    if (encryptedFullName.isNotEmpty &&
        encryptedUsername.isNotEmpty &&
        keyString.isNotEmpty &&
        ivString.isNotEmpty) {
      final key = encrypt.Key.fromBase64(keyString);
      final iv = encrypt.IV.fromBase64(ivString);
      final encrypter = encrypt.Encrypter(encrypt.AES(key));

      setState(() {
        fullName = encrypter.decrypt64(encryptedFullName, iv: iv);
        userName = encrypter.decrypt64(encryptedUsername, iv: iv);
      });
    }
  }

  // TODO: 5. Implementasi fungsi signIn
  void _signIn() async {
    await Navigator.pushNamed(context, '/signin');
    _loadUserData();
  }

  // Tugas 2: Implementasi fungsi signOut
  Future<void> signOut() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isSignedIn', false);
    await prefs.setString('fullname', '');
    await prefs.setString('username', '');
    await prefs.setString('password', '');

    if (!mounted) return;
    context.read<AuthProvider>().signOut();

    setState(() {
      fullName = '';
      userName = '';
    });
  }

  // Tugas 3: Implementasi fungsi editFullName dengan enkripsi
  Future<void> editFullName() async {
    final TextEditingController editNameController =
        TextEditingController(text: fullName);

    final String? newName = await showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Ubah Nama Lengkap'),
          content: TextField(
            controller: editNameController,
            decoration: const InputDecoration(
              labelText: 'Nama Lengkap Baru',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context, editNameController.text.trim());
              },
              child: const Text('Simpan'),
            ),
          ],
        );
      },
    );

    if (newName != null && newName.isNotEmpty) {
      final prefs = await SharedPreferences.getInstance();
      final keyString = prefs.getString('key') ?? '';
      final ivString = prefs.getString('iv') ?? '';

      if (keyString.isNotEmpty && ivString.isNotEmpty) {
        final key = encrypt.Key.fromBase64(keyString);
        final iv = encrypt.IV.fromBase64(ivString);
        final encrypter = encrypt.Encrypter(encrypt.AES(key));

        final encryptedNewName = encrypter.encrypt(newName, iv: iv);
        await prefs.setString('fullname', encryptedNewName.base64);

        setState(() {
          fullName = newName;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Mengambil jumlah favorit secara real-time menggunakan Provider di dalam build()
    final favoriteCount = context.watch<FavoriteProvider>().count;

    // ProfileScreen, di dalam build()
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      body: Stack(
        children: [
          // 1. Latar belakang header atas
          Container(
            height: 200,
            width: double.infinity,
            color: Colors.deepPurple,
          ),

          // 2. Konten utama yang bisa di-scroll
          SingleChildScrollView(
            child: Column(
              children: [
                // ProfileHeader (Foto Profil)
                Padding(
                  padding: const EdgeInsets.only(top: 130),
                  child: Align(
                    alignment: Alignment.center,
                    child: Stack(
                      alignment: Alignment.bottomRight,
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: Colors.deepPurple,
                              width: 2,
                            ),
                            shape: BoxShape.circle,
                          ),
                          child: const CircleAvatar(
                            radius: 50,
                            backgroundImage: AssetImage(
                              'images/placeholder_image.png',
                            ),
                          ),
                        ),
                        if (auth.isSignedIn)
                          IconButton(
                            onPressed: () {},
                            icon: const Icon(
                              Icons.camera_alt,
                              color: Colors.deepPurple,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // ProfileInfo (Info Pengguna)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    children: [
                      // Baris Pengguna / Username
                      ProfileInfoItem(
                        icon: Icons.lock,
                        label: 'Pengguna',
                        value: auth.isSignedIn ? userName : '',
                        iconColor: Colors.amber,
                      ),

                      const SizedBox(height: 10),
                      Divider(color: Colors.deepPurple[100]),
                      const SizedBox(height: 10),

                      ProfileInfoItem(
                        icon: Icons.person,
                        label: 'Nama',
                        value: auth.isSignedIn ? fullName : '',
                        showEditIcon: auth.isSignedIn,
                        onEditPressed: editFullName,
                        iconColor: Colors.blue,
                      ),

                      const SizedBox(height: 10),
                      Divider(color: Colors.deepPurple[100]),
                      const SizedBox(height: 10),

                      // Baris Favorit menggunakan data dari Provider
                      ProfileInfoItem(
                        icon: Icons.favorite,
                        label: 'Favorit',
                        value: favoriteCount > 0 ? '$favoriteCount' : '0',
                        iconColor: Colors.red,
                      ),

                      const SizedBox(height: 24),

                      // ProfileActions (tombol sign in/out)
                      Divider(color: Colors.deepPurple[100]),
                      const SizedBox(height: 20),
                      auth.isSignedIn
                          ? TextButton(
                              onPressed: signOut,
                              child: const Text(
                                'Sign Out',
                                style: TextStyle(color: Colors.red),
                              ),
                            )
                          : TextButton(
                              onPressed: _signIn,
                              child: const Text(
                                'Sign In',
                                style: TextStyle(color: Colors.green),
                              ),
                            ),
                    ],
                  ),
                ),
                const SizedBox(
                  height: 40,
                ), // Jarak bawah agar tidak terlalu mepet
              ],
            ),
          ),

          // 3. Tombol Panah Kembali (Back Arrow) dengan tema ungu transparan
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.deepPurple[100]?.withValues(alpha: 0.8),
                  shape: BoxShape.circle,
                ),
                child: IconButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  icon: const Icon(
                    Icons.arrow_back,
                    color:
                        Colors.deepPurple, // Warna ikon disesuaikan dengan tema
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}