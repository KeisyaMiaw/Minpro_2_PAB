import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../models/frozen_food.dart';
import '../providers/theme_provider.dart';
import '../services/supabase_service.dart';
import '../utils/app_theme.dart';
import 'login_screen.dart';
import 'food_form_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<FrozenFood> _foods = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final data = await SupabaseService.getAll();
      if (mounted) setState(() => _foods = data);
    } catch (e) {
      if (mounted) _showSnack('Gagal memuat data', isError: true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _showSnack(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: isError ? AppTheme.error : AppTheme.success,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ));
  }

  // Dialog konfirmasi hapus
  Future<void> _confirmDelete(FrozenFood food) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            const Icon(Icons.warning_amber_rounded,
                color: AppTheme.error, size: 24),
            const SizedBox(width: 8),
            Text('Hapus Produk',
                style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 16)),
          ],
        ),
        content: RichText(
          text: TextSpan(
            style: GoogleFonts.nunito(
                fontSize: 14,
                color: Theme.of(context).textTheme.bodyMedium?.color),
            children: [
              const TextSpan(text: 'Yakin ingin menghapus '),
              TextSpan(
                  text: '"${food.name}"',
                  style: const TextStyle(fontWeight: FontWeight.w700)),
              const TextSpan(text: '?\n\nData yang dihapus tidak bisa dikembalikan.'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('Batal',
                style: GoogleFonts.nunito(color: Colors.grey, fontWeight: FontWeight.w600)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.error,
                minimumSize: const Size(80, 40)),
            child: Text('Hapus', style: GoogleFonts.nunito(fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );

    if (ok == true && mounted) {
      try {
        await SupabaseService.delete(food.id!);
        setState(() => _foods.removeWhere((f) => f.id == food.id));
        _showSnack('${food.name} berhasil dihapus');
      } catch (_) {
        _showSnack('Gagal menghapus data', isError: true);
      }
    }
  }

  // Navigasi ke form tambah/edit, refresh setelah kembali
  Future<void> _goToForm({FrozenFood? food}) async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => FoodFormScreen(food: food)),
    );
    if (changed == true) _load();
  }

  Future<void> _logout() async {
    await SupabaseService.signOut();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const LoginScreen()), (_) => false);
  }

  String _emoji(String cat) {
    switch (cat) {
      case 'Daging & Unggas': return '🥩';
      case 'Seafood': return '🦐';
      case 'Sayuran': return '🥦';
      case 'Makanan Siap Saji': return '🍱';
      case 'Dessert & Es Krim': return '🍦';
      case 'Dimsum & Snack': return '🥟';
      default: return '❄️';
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeProvider>();
    final isDark = theme.isDark;
    final user = SupabaseService.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                    colors: [AppTheme.primaryDark, AppTheme.primary]),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.ac_unit_rounded, size: 17, color: Colors.white),
            ),
            const SizedBox(width: 8),
            Text('Frozly', style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
          ],
        ),
        actions: [
          // Toggle dark/light
          IconButton(
            icon: Icon(isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined),
            onPressed: () => context.read<ThemeProvider>().toggle(),
            tooltip: isDark ? 'Mode Terang' : 'Mode Gelap',
          ),
          // Logout
          PopupMenuButton<String>(
            icon: CircleAvatar(
              radius: 15,
              backgroundColor: AppTheme.primary.withOpacity(0.15),
              child: Text(
                (user?.userMetadata?['full_name'] ?? user?.email ?? 'U')
                    .toString()
                    .substring(0, 1)
                    .toUpperCase(),
                style: GoogleFonts.poppins(
                    color: AppTheme.primary,
                    fontWeight: FontWeight.w700,
                    fontSize: 13),
              ),
            ),
            onSelected: (v) { if (v == 'logout') _logout(); },
            itemBuilder: (_) => [
              PopupMenuItem(
                enabled: false,
                child: Text(
                  user?.email ?? '',
                  style: GoogleFonts.nunito(fontSize: 12, color: Colors.grey),
                ),
              ),
              const PopupMenuDivider(),
              PopupMenuItem(
                value: 'logout',
                child: Row(children: [
                  const Icon(Icons.logout, color: AppTheme.error, size: 18),
                  const SizedBox(width: 8),
                  Text('Keluar',
                      style: GoogleFonts.nunito(color: AppTheme.error, fontWeight: FontWeight.w600)),
                ]),
              ),
            ],
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        color: AppTheme.primary,
        child: _loading
            ? const Center(child: CircularProgressIndicator(color: AppTheme.primary))
            : _foods.isEmpty
                ? _buildEmpty()
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 90),
                    itemCount: _foods.length,
                    itemBuilder: (ctx, i) => _buildCard(_foods[i], isDark),
                  ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _goToForm(),
        backgroundColor: AppTheme.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: Text('Tambah', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
      ),
    );
  }

  Widget _buildCard(FrozenFood food, bool isDark) {
    final fmt = 'Rp ${food.price.toStringAsFixed(0).replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (m) => '${m[1]}.',
        )}';

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => _goToForm(food: food),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              // Emoji kategori
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppTheme.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                    child: Text(_emoji(food.category),
                        style: const TextStyle(fontSize: 22))),
              ),
              const SizedBox(width: 12),
              // Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(food.name,
                        style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w600, fontSize: 14),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 2),
                    Text(food.category,
                        style: GoogleFonts.nunito(
                            fontSize: 12, color: Colors.grey)),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        _badge(
                          '${food.stock} stok',
                          food.stock <= 5 ? AppTheme.warning : AppTheme.success,
                        ),
                        const SizedBox(width: 6),
                        _badge(fmt, AppTheme.primary),
                      ],
                    ),
                  ],
                ),
              ),
              // Action buttons
              Column(
                children: [
                  // Edit
                  IconButton(
                    icon: const Icon(Icons.edit_outlined,
                        size: 20, color: AppTheme.primary),
                    onPressed: () => _goToForm(food: food),
                    tooltip: 'Edit',
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                  const SizedBox(height: 8),
                  // Delete
                  IconButton(
                    icon: const Icon(Icons.delete_outline,
                        size: 20, color: AppTheme.error),
                    onPressed: () => _confirmDelete(food),
                    tooltip: 'Hapus',
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _badge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(text,
          style: GoogleFonts.nunito(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: color)),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.kitchen_outlined, size: 72, color: Colors.grey.shade400),
          const SizedBox(height: 16),
          Text('Belum ada produk',
              style: GoogleFonts.poppins(
                  fontSize: 18, fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          Text('Tap tombol + untuk menambahkan produk',
              style: GoogleFonts.nunito(color: Colors.grey)),
        ],
      ),
    );
  }
}