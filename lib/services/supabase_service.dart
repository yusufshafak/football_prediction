import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/fixture.dart';
import '../models/prediction.dart';
import '../models/profile.dart';

class SupabaseService {
  final SupabaseClient _supabase = Supabase.instance.client;

  // Auth Methods
  Future<AuthResponse> signUp(String email, String password, String username) async {
    return await _supabase.auth.signUp(
      email: email,
      password: password,
      data: {'username': username},
    );
  }

  Future<AuthResponse> signIn(String email, String password) async {
    return await _supabase.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  Future<void> signOut() async {
    await _supabase.auth.signOut();
  }

  User? get currentUser => _supabase.auth.currentUser;

  // Profile Methods
  Future<Profile?> getProfile(String userId) async {
    final data = await _supabase.from('profiles').select().eq('id', userId).single();
    if (data != null) {
      return Profile.fromJson(data);
    }
    return null;
  }

  Future<List<Profile>> getLeaderboard() async {
    final data = await _supabase.from('profiles').select().order('total_points', ascending: false).limit(100);
    return (data as List).map((json) => Profile.fromJson(json)).toList();
  }

  // Fixture Methods
  Future<List<Fixture>> getUpcomingFixtures() async {
    final data = await _supabase
        .from('fixtures')
        .select()
        .inFilter('status', ['notstarted', 'inprogress']) // Durumları API dönüşüne göre ayarlayacağız
        .order('match_time', ascending: true);
    return (data as List).map((json) => Fixture.fromJson(json)).toList();
  }

  // Prediction Methods
  Future<void> makePrediction(int fixtureId, String predictionStr) async {
    final userId = currentUser?.id;
    if (userId == null) return;

    await _supabase.from('predictions').upsert({
      'user_id': userId,
      'fixture_id': fixtureId,
      'prediction': predictionStr,
    }, onConflict: 'user_id, fixture_id');
  }

  Future<List<Prediction>> getUserPredictions(String userId) async {
    final data = await _supabase.from('predictions').select().eq('user_id', userId);
    return (data as List).map((json) => Prediction.fromJson(json)).toList();
  }
}
