import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/frozen_food.dart';

class SupabaseService {
  static final _db = Supabase.instance.client;

  // AUTH
  static User? get currentUser => _db.auth.currentUser;

  static Stream<AuthState> get authStream => _db.auth.onAuthStateChange;

  static Future<AuthResponse> signUp(String email, String password, String name) =>
      _db.auth.signUp(email: email, password: password, data: {'full_name': name});

  static Future<AuthResponse> signIn(String email, String password) =>
      _db.auth.signInWithPassword(email: email, password: password);

  static Future<void> signOut() => _db.auth.signOut();

  // CRUD
  static Future<List<FrozenFood>> getAll() async {
    final res = await _db
        .from('frozen_foods')
        .select()
        .eq('user_id', currentUser!.id)
        .order('created_at', ascending: false);
    return (res as List).map((e) => FrozenFood.fromJson(e)).toList();
  }

  static Future<FrozenFood> create(FrozenFood food) async {
    final data = food.toJson();
    data['user_id'] = currentUser!.id;
    final res = await _db.from('frozen_foods').insert(data).select().single();
    return FrozenFood.fromJson(res);
  }

  static Future<FrozenFood> update(FrozenFood food) async {
    final res = await _db
        .from('frozen_foods')
        .update(food.toJson())
        .eq('id', food.id!)
        .select()
        .single();
    return FrozenFood.fromJson(res);
  }

  static Future<void> delete(String id) async {
    await _db.from('frozen_foods').delete().eq('id', id);
  }
}