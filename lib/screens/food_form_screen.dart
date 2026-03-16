import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/frozen_food.dart';
import '../services/supabase_service.dart';
import '../utils/app_theme.dart';

class FoodFormScreen extends StatefulWidget {
  final FrozenFood? food;
  const FoodFormScreen({super.key, this.food});
  bool get isEdit => food != null;
  @override
  State<FoodFormScreen> createState() => _FoodFormScreenState();
}

class _FoodFormScreenState extends State<FoodFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _stockCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  String _category = FrozenFood.categories.first;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    if (widget.isEdit) {
      final f = widget.food!;
      _nameCtrl.text = f.name;
      _stockCtrl.text = f.stock.toString();
      _priceCtrl.text = f.price.toStringAsFixed(0);
      _notesCtrl.text = f.notes ?? '';
      _category = f.category;
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _stockCtrl.dispose();
    _priceCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  // Dialog konfirmasi sebelum update
  Future<bool> _confirmUpdate() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            const Icon(Icons.info_outline, color: AppTheme.primary, size: 24),
            const SizedBox(width: 8),
            Text('Konfirmasi Update',
                style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w600, fontSize: 16)),
          ],
        ),
        content: Text(
          'Yakin ingin menyimpan perubahan pada\n"${_nameCtrl.text.trim()}"?',
          style: GoogleFonts.nunito(fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('Batal',
                style: GoogleFonts.nunito(
                    color: Colors.grey, fontWeight: FontWeight.w600)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(minimumSize: const Size(80, 40)),
            child: Text('Simpan', style: GoogleFonts.nunito(fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
    return ok == true;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    // Kalau edit, tampilkan dialog konfirmasi dulu
    if (widget.isEdit) {
      final confirmed = await _confirmUpdate();
      if (!confirmed) return;
    }

    setState(() => _loading = true);
    try {
      final food = FrozenFood(
        id: widget.food?.id,
        userId: SupabaseService.currentUser!.id,
        name: _nameCtrl.text.trim(),
        category: _category,
        stock: int.parse(_stockCtrl.text),
        price: double.parse(_priceCtrl.text),
        notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
      );

      if (widget.isEdit) {
        await SupabaseService.update(food);
      } else {
        await SupabaseService.create(food);
      }

      if (!mounted) return;
      _showSnack(widget.isEdit ? 'Produk berhasil diperbarui!' : 'Produk berhasil ditambahkan!');
      Navigator.of(context).pop(true);
    } catch (_) {
      if (mounted) _showSnack('Gagal menyimpan data', isError: true);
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEdit ? 'Edit Produk' : 'Tambah Produk'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Nama
                TextFormField(
                  controller: _nameCtrl,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Nama Produk *',
                    prefixIcon: Icon(Icons.inventory_2_outlined),
                  ),
                  validator: (v) =>
                      (v == null || v.isEmpty) ? 'Nama produk wajib diisi' : null,
                ),
                const SizedBox(height: 14),

                // Kategori
                DropdownButtonFormField<String>(
                  value: _category,
                  decoration: const InputDecoration(
                    labelText: 'Kategori *',
                    prefixIcon: Icon(Icons.category_outlined),
                  ),
                  items: FrozenFood.categories
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (v) => setState(() => _category = v!),
                ),
                const SizedBox(height: 14),

                // Stok
                TextFormField(
                  controller: _stockCtrl,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: const InputDecoration(
                    labelText: 'Jumlah Stok *',
                    prefixIcon: Icon(Icons.numbers),
                    hintText: 'Contoh: 10',
                  ),
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'Stok wajib diisi';
                    if (int.tryParse(v) == null) return 'Stok tidak valid';
                    return null;
                  },
                ),
                const SizedBox(height: 14),

                // Harga
                TextFormField(
                  controller: _priceCtrl,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: const InputDecoration(
                    labelText: 'Harga (Rp) *',
                    prefixIcon: Icon(Icons.payments_outlined),
                    hintText: 'Contoh: 25000',
                  ),
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'Harga wajib diisi';
                    if (double.tryParse(v) == null) return 'Harga tidak valid';
                    return null;
                  },
                ),
                const SizedBox(height: 14),

                // Catatan
                TextFormField(
                  controller: _notesCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Catatan (Opsional)',
                    prefixIcon: Padding(
                      padding: EdgeInsets.only(bottom: 44),
                      child: Icon(Icons.notes_outlined),
                    ),
                    alignLabelWithHint: true,
                    hintText: 'Tambahkan catatan...',
                  ),
                ),
                const SizedBox(height: 28),

                ElevatedButton(
                  onPressed: _loading ? null : _submit,
                  child: _loading
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 2))
                      : Text(widget.isEdit ? 'Simpan Perubahan' : 'Tambah Produk'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}