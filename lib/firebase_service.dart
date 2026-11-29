import 'package:cloud_firestore/cloud_firestore.dart';

class FirebaseService {
  static final FirebaseFirestore _db = FirebaseFirestore.instance;

  // --- LEAGUES ---
  static Stream<List<Map<String, dynamic>>> getLeaguesStream() {
    return _db.collection('leagues').snapshots().map(
      (snapshot) => snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return data;
      }).toList(),
    );
  }

  static Future<void> addLeague(Map<String, dynamic> data) async {
    final docRef = _db.collection('leagues').doc(data['id']);
    await docRef.set(data);
  }

  static Future<void> deleteLeague(String id) async {
    await _db.collection('leagues').doc(id).delete();
  }

  // --- TEAMS ---
  static Stream<List<Map<String, dynamic>>> getTeamsStream() {
    return _db.collection('teams').snapshots().map(
      (snapshot) => snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return data;
      }).toList(),
    );
  }

  static Future<void> addTeam(Map<String, dynamic> data) async {
    final docRef = _db.collection('teams').doc(data['id']);
    await docRef.set(data);
  }

  static Future<void> deleteTeam(String id) async {
    await _db.collection('teams').doc(id).delete();
  }

  // --- MATCHES ---
  static Stream<List<Map<String, dynamic>>> getMatchesStream() {
    return _db.collection('matches').snapshots().map(
      (snapshot) => snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return data;
      }).toList(),
    );
  }

  static Future<void> addMatch(Map<String, dynamic> data) async {
    final docRef = _db.collection('matches').doc(data['id']);
    await docRef.set(data);
  }

  static Future<void> updateMatch(String id, Map<String, dynamic> data) async {
    await _db.collection('matches').doc(id).update(data);
  }

  static Future<void> deleteMatch(String id) async {
    await _db.collection('matches').doc(id).delete();
  }

  // --- NEWS ---
  static Stream<List<Map<String, dynamic>>> getNewsStream() {
    return _db.collection('news').snapshots().map(
      (snapshot) => snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return data;
      }).toList(),
    );
  }

  static Future<void> addNews(Map<String, dynamic> data) async {
    final docRef = _db.collection('news').doc(data['id']);
    await docRef.set(data);
  }

  static Future<void> deleteNews(String id) async {
    await _db.collection('news').doc(id).delete();
  }

  // --- STANDINGS ---
  static Stream<List<Map<String, dynamic>>> getStandingsStream() {
    return _db.collection('standings').orderBy('points', descending: true).snapshots().map(
      (snapshot) => snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return data;
      }).toList(),
    );
  }

  static Future<void> addStanding(Map<String, dynamic> data) async {
    final docRef = _db.collection('standings').doc(data['id']);
    await docRef.set(data);
  }

  static Future<void> deleteStanding(String id) async {
    await _db.collection('standings').doc(id).delete();
  }

  // --- TOP SCORERS ---
  static Stream<List<Map<String, dynamic>>> getTopScorersStream() {
    return _db.collection('top_scorers').orderBy('goals', descending: true).snapshots().map(
      (snapshot) => snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return data;
      }).toList(),
    );
  }

  static Future<void> addTopScorer(Map<String, dynamic> data) async {
    final docRef = _db.collection('top_scorers').doc(data['id']);
    await docRef.set(data);
  }

  static Future<void> deleteTopScorer(String id) async {
    await _db.collection('top_scorers').doc(id).delete();
  }
}
