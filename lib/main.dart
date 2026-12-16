import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'database_helper.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const YallaShootAdminApp());
}

class YallaShootAdminApp extends StatelessWidget {
  const YallaShootAdminApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'يلا شوت - الرياضي المتكامل',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1B5E20),
          primary: const Color(0xFF1B5E20),
        ),
        scaffoldBackgroundColor: const Color(0xFFF4F6F8),
        useMaterial3: true,
      ),
      home: const Directionality(
        textDirection: TextDirection.rtl,
        child: MainScreen(),
      ),
    );
  }
}

// -------------------------------------------------------------
// نماذج البيانات (Data Models)
// -------------------------------------------------------------
enum MatchStatus { notStarted, live, finished }

class League {
  final String id;
  final String name;
  final String country;
  final IconData icon;

  League({
    required this.id,
    required this.name,
    required this.country,
    this.icon = Icons.emoji_events,
  });

  factory League.fromMap(Map<String, dynamic> map) {
    return League(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      country: map['country'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'country': country,
    };
  }
}

class Team {
  final String id;
  final String name;
  final String country;

  Team({required this.id, required this.name, required this.country});

  factory Team.fromMap(Map<String, dynamic> map) {
    return Team(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      country: map['country'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'country': country,
    };
  }
}

class MatchItem {
  final String id;
  final String leagueId;
  final String homeTeam;
  final String awayTeam;
  String homeScore;
  String awayScore;
  String timeOrStatus;
  String? matchStartTime;
  MatchStatus status;
  String channel;
  String commentator;

  MatchItem({
    required this.id,
    required this.leagueId,
    required this.homeTeam,
    required this.awayTeam,
    required this.homeScore,
    required this.awayScore,
    required this.timeOrStatus,
    this.matchStartTime,
    required this.status,
    required this.channel,
    required this.commentator,
  });

  factory MatchItem.fromMap(Map<String, dynamic> map) {
    int statusIdx = map['status'] ?? 0;
    if (statusIdx < 0 || statusIdx >= MatchStatus.values.length) {
      statusIdx = 0;
    }
    return MatchItem(
      id: map['id'] ?? '',
      leagueId: map['leagueId'] ?? '',
      homeTeam: map['homeTeam'] ?? '',
      awayTeam: map['awayTeam'] ?? '',
      homeScore: map['homeScore'] ?? '0',
      awayScore: map['awayScore'] ?? '0',
      timeOrStatus: map['timeOrStatus'] ?? '',
      matchStartTime: map['matchStartTime'],
      status: MatchStatus.values[statusIdx],
      channel: map['channel'] ?? '',
      commentator: map['commentator'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'leagueId': leagueId,
      'homeTeam': homeTeam,
      'awayTeam': awayTeam,
      'homeScore': homeScore,
      'awayScore': awayScore,
      'timeOrStatus': timeOrStatus,
      'matchStartTime': matchStartTime,
      'status': status.index,
      'channel': channel,
      'commentator': commentator,
    };
  }
}

class PlayerItem {
  final String id;
  final String matchId;
  final String teamName;
  final String playerName;
  final String position;
  final String? photoUrl;
  final double rating;

  PlayerItem({
    required this.id,
    required this.matchId,
    required this.teamName,
    required this.playerName,
    required this.position,
    this.photoUrl,
    required this.rating,
  });

  factory PlayerItem.fromMap(Map<String, dynamic> map) {
    return PlayerItem(
      id: map['id'] ?? '',
      matchId: map['matchId'] ?? '',
      teamName: map['teamName'] ?? '',
      playerName: map['playerName'] ?? '',
      position: map['position'] ?? 'لاعب',
      photoUrl: map['photoUrl'],
      rating: (map['rating'] as num?)?.toDouble() ?? 7.0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'matchId': matchId,
      'teamName': teamName,
      'playerName': playerName,
      'position': position,
      'photoUrl': photoUrl,
      'rating': rating,
    };
  }
}

class NewsItem {
  final String id;
  final String title;
  final String time;

  NewsItem({required this.id, required this.title, required this.time});

  factory NewsItem.fromMap(Map<String, dynamic> map) {
    return NewsItem(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      time: map['time'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'time': time,
    };
  }
}

class StandingItem {
  final String id;
  final String leagueId;
  final String teamName;
  final int played;
  final int won;
  final int draw;
  final int lost;
  final int points;

  StandingItem({
    required this.id,
    required this.leagueId,
    required this.teamName,
    required this.played,
    required this.won,
    required this.draw,
    required this.lost,
    required this.points,
  });

  factory StandingItem.fromMap(Map<String, dynamic> map) {
    return StandingItem(
      id: map['id'] ?? '',
      leagueId: map['leagueId'] ?? '',
      teamName: map['teamName'] ?? '',
      played: map['played'] ?? 0,
      won: map['won'] ?? 0,
      draw: map['draw'] ?? 0,
      lost: map['lost'] ?? 0,
      points: map['points'] ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'leagueId': leagueId,
      'teamName': teamName,
      'played': played,
      'won': won,
      'draw': draw,
      'lost': lost,
      'points': points,
    };
  }
}

class TopScorerItem {
  final String id;
  final String leagueId;
  final String playerName;
  final String teamName;
  final int goals;
  final int assists;

  TopScorerItem({
    required this.id,
    required this.leagueId,
    required this.playerName,
    required this.teamName,
    required this.goals,
    required this.assists,
  });

  factory TopScorerItem.fromMap(Map<String, dynamic> map) {
    return TopScorerItem(
      id: map['id'] ?? '',
      leagueId: map['leagueId'] ?? '',
      playerName: map['playerName'] ?? '',
      teamName: map['teamName'] ?? '',
      goals: map['goals'] ?? 0,
      assists: map['assists'] ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'leagueId': leagueId,
      'playerName': playerName,
      'teamName': teamName,
      'goals': goals,
      'assists': assists,
    };
  }
}

// -------------------------------------------------------------
// الشاشة الرئيسية
// -------------------------------------------------------------
class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;
  bool _isLoading = true;
  bool _isAdminUnlocked = false;
  static const String _adminPasscode = "716121932";
  Timer? _autoStartTimer;

  List<League> _leagues = [];
  List<Team> _teams = [];
  List<MatchItem> _matches = [];
  List<PlayerItem> _players = [];
  List<NewsItem> _news = [];
  List<StandingItem> _standings = [];
  List<TopScorerItem> _topScorers = [];

  @override
  void initState() {
    super.initState();
    _loadAllDataFromDatabase();
    _startMatchTimeChecker();
  }

  @override
  void dispose() {
    _autoStartTimer?.cancel();
    super.dispose();
  }

  void _startMatchTimeChecker() {
    _autoStartTimer = Timer.periodic(const Duration(seconds: 10), (timer) {
      _checkAndStartMatchesAutomatically();
    });
  }

  void _checkAndStartMatchesAutomatically() {
    if (_matches.isEmpty) return;

    final now = DateTime.now();
    bool hasUpdates = false;

    for (var match in _matches) {
      if (match.status == MatchStatus.finished) continue;

      final startTimeStr = match.matchStartTime ?? match.timeOrStatus;
      if (startTimeStr.contains(':')) {
        final parts = startTimeStr.split(':');
        if (parts.length == 2) {
          final hour = int.tryParse(parts[0].trim());
          final minute = int.tryParse(parts[1].trim());

          if (hour != null && minute != null) {
            final matchStartTime = DateTime(now.year, now.month, now.day, hour, minute);

            if (now.isAfter(matchStartTime) || now.isAtSameMomentAs(matchStartTime)) {
              final diffMinutes = now.difference(matchStartTime).inMinutes;

              if (diffMinutes >= 0 && diffMinutes <= 105) {
                final displayStatus = diffMinutes == 0 ? 'مباشر الآن' : "$diffMinutes'";
                if (match.status != MatchStatus.live || match.timeOrStatus != displayStatus) {
                  match.status = MatchStatus.live;
                  match.timeOrStatus = displayStatus;
                  DatabaseHelper.instance.updateMatch(match.id, match.toMap());
                  hasUpdates = true;
                }
              } else if (diffMinutes > 105) {
                if (match.status != MatchStatus.finished) {
                  match.status = MatchStatus.finished;
                  match.timeOrStatus = 'انتهت';
                  DatabaseHelper.instance.updateMatch(match.id, match.toMap());
                  hasUpdates = true;
                }
              }
            }
          }
        }
      }
    }

    if (hasUpdates) {
      _loadAllDataFromDatabase();
    }
  }

  void _showAdminPasswordDialog() {
    final passwordController = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.lock, color: Color(0xFF1B5E20)),
            SizedBox(width: 8),
            Text('رمز دخول الإدارة'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('لوحة الإدارة محمية. يرجى إدخال الرمز السرّي للدخول:'),
            const SizedBox(height: 12),
            TextField(
              controller: passwordController,
              obscureText: true,
              keyboardType: TextInputType.number,
              autofocus: true,
              decoration: const InputDecoration(
                labelText: 'رمز الدخول (PIN)',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.key),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1B5E20)),
            onPressed: () {
              if (passwordController.text.trim() == _adminPasscode) {
                Navigator.pop(ctx);
                setState(() {
                  _isAdminUnlocked = true;
                  _currentIndex = 4;
                });
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('تم الدخول كأدمن بنجاح!'),
                    backgroundColor: Color(0xFF1B5E20),
                  ),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('رمز الدخول غير صحيح!'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            child: const Text('دخول', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _lockAdminPanel() {
    setState(() {
      _isAdminUnlocked = false;
      _currentIndex = 0;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('تم قفل لوحة الإدارة!'),
        backgroundColor: Colors.orange,
      ),
    );
  }

  Future<void> _loadAllDataFromDatabase() async {
    final leaguesMap = await DatabaseHelper.instance.getLeagues();
    final teamsMap = await DatabaseHelper.instance.getTeams();
    final matchesMap = await DatabaseHelper.instance.getMatches();
    final playersMap = await DatabaseHelper.instance.getPlayers();
    final newsMap = await DatabaseHelper.instance.getNews();
    final standingsMap = await DatabaseHelper.instance.getStandings();
    final scorersMap = await DatabaseHelper.instance.getTopScorers();

    if (mounted) {
      setState(() {
        _leagues = leaguesMap.map((map) => League.fromMap(map)).toList();
        _teams = teamsMap.map((map) => Team.fromMap(map)).toList();
        _matches = matchesMap.map((map) => MatchItem.fromMap(map)).toList();
        _players = playersMap.map((map) => PlayerItem.fromMap(map)).toList();
        _news = newsMap.map((map) => NewsItem.fromMap(map)).toList();
        _standings = standingsMap.map((map) => StandingItem.fromMap(map)).toList();
        _topScorers = scorersMap.map((map) => TopScorerItem.fromMap(map)).toList();
        _isLoading = false;
      });
    }
  }

  // --- CRUD DB Operations ---
  Future<void> _addLeague(League league) async {
    await DatabaseHelper.instance.insertLeague(league.toMap());
    await _loadAllDataFromDatabase();
  }

  Future<void> _deleteLeague(String id) async {
    await DatabaseHelper.instance.deleteLeague(id);
    await _loadAllDataFromDatabase();
  }

  Future<void> _addTeam(Team team) async {
    await DatabaseHelper.instance.insertTeam(team.toMap());
    await _loadAllDataFromDatabase();
  }

  Future<void> _deleteTeam(String id) async {
    await DatabaseHelper.instance.deleteTeam(id);
    await _loadAllDataFromDatabase();
  }

  Future<void> _addMatch(MatchItem match) async {
    await DatabaseHelper.instance.insertMatch(match.toMap());
    await _loadAllDataFromDatabase();
    _checkAndStartMatchesAutomatically();
  }

  Future<void> _deleteMatch(String matchId) async {
    await DatabaseHelper.instance.deleteMatch(matchId);
    await _loadAllDataFromDatabase();
  }

  Future<void> _addPlayer(PlayerItem player) async {
    await DatabaseHelper.instance.insertPlayer(player.toMap());
    await _loadAllDataFromDatabase();
  }

  Future<void> _deletePlayer(String playerId) async {
    await DatabaseHelper.instance.deletePlayer(playerId);
    await _loadAllDataFromDatabase();
  }

  Future<void> _updateScore(String matchId, String homeScore, String awayScore, MatchStatus status) async {
    final index = _matches.indexWhere((m) => m.id == matchId);
    if (index != -1) {
      final updatedMatch = _matches[index];
      updatedMatch.homeScore = homeScore;
      updatedMatch.awayScore = awayScore;
      updatedMatch.status = status;
      if (status == MatchStatus.finished) {
        updatedMatch.timeOrStatus = 'انتهت';
      }
      await DatabaseHelper.instance.updateMatch(matchId, updatedMatch.toMap());
      await _loadAllDataFromDatabase();
    }
  }

  Future<void> _addNews(NewsItem news) async {
    await DatabaseHelper.instance.insertNews(news.toMap());
    await _loadAllDataFromDatabase();
  }

  Future<void> _addStanding(StandingItem item) async {
    await DatabaseHelper.instance.insertStanding(item.toMap());
    await _loadAllDataFromDatabase();
  }

  Future<void> _deleteStanding(String id) async {
    await DatabaseHelper.instance.deleteStanding(id);
    await _loadAllDataFromDatabase();
  }

  Future<void> _addTopScorer(TopScorerItem item) async {
    await DatabaseHelper.instance.insertTopScorer(item.toMap());
    await _loadAllDataFromDatabase();
  }

  Future<void> _deleteTopScorer(String id) async {
    await DatabaseHelper.instance.deleteTopScorer(id);
    await _loadAllDataFromDatabase();
  }

  Future<void> _clearAllData() async {
    await DatabaseHelper.instance.clearAllData();
    await _loadAllDataFromDatabase();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(color: Color(0xFF1B5E20)),
        ),
      );
    }

    final List<Widget> screens = [
      MatchesAndResultsView(leagues: _leagues, matches: _matches, players: _players),
      StandingsView(leagues: _leagues, standings: _standings),
      TopScorersView(leagues: _leagues, topScorers: _topScorers),
      NewsView(newsList: _news),
      AdminDashboardView(
        leagues: _leagues,
        teams: _teams,
        matches: _matches,
        newsList: _news,
        standings: _standings,
        topScorers: _topScorers,
        players: _players,
        onAddLeague: _addLeague,
        onDeleteLeague: _deleteLeague,
        onAddTeam: _addTeam,
        onDeleteTeam: _deleteTeam,
        onAddMatch: _addMatch,
        onDeleteMatch: _deleteMatch,
        onAddPlayer: _addPlayer,
        onDeletePlayer: _deletePlayer,
        onUpdateScore: _updateScore,
        onAddNews: _addNews,
        onAddStanding: _addStanding,
        onDeleteStanding: _deleteStanding,
        onAddTopScorer: _addTopScorer,
        onDeleteTopScorer: _deleteTopScorer,
        onClearAllData: _clearAllData,
        onLockAdmin: _lockAdminPanel,
      ),
    ];

    return Scaffold(
      body: screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          if (index == 4 && !_isAdminUnlocked) {
            _showAdminPasswordDialog();
          } else {
            setState(() {
              _currentIndex = index;
            });
          }
        },
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFF1B5E20),
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.sports_soccer),
            label: 'المباريات والنتائج',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.leaderboard),
            label: 'الترتيب',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.sports),
            label: 'الهدافين',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.newspaper),
            label: 'الأخبار',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.admin_panel_settings),
            label: 'لوحة الإدارة 🔒',
          ),
        ],
      ),
    );
  }
}

// -------------------------------------------------------------
// 1. عرض المباريات والنتائج (مع فتح التشكيلة والتقييمات عند الضغط)
// -------------------------------------------------------------
class MatchesAndResultsView extends StatefulWidget {
  final List<League> leagues;
  final List<MatchItem> matches;
  final List<PlayerItem> players;

  const MatchesAndResultsView({
    super.key,
    required this.leagues,
    required this.matches,
    required this.players,
  });

  @override
  State<MatchesAndResultsView> createState() => _MatchesAndResultsViewState();
}

class _MatchesAndResultsViewState extends State<MatchesAndResultsView> {
  String _selectedFilter = 'الكل';
  final List<String> _filters = ['الكل', 'مباشر', 'نتائج انتهت', 'لم تبدأ بعد'];

  void _openMatchDetails(BuildContext context, MatchItem match) {
    final matchPlayers = widget.players.where((p) => p.matchId == match.id).toList();
    final homePlayers = matchPlayers.where((p) => p.teamName == match.homeTeam).toList();
    final awayPlayers = matchPlayers.where((p) => p.teamName == match.awayTeam).toList();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.85,
        maxChildSize: 0.95,
        minChildSize: 0.5,
        expand: false,
        builder: (context, scrollController) => Directionality(
          textDirection: TextDirection.rtl,
          child: Column(
            children: [
              Container(
                margin: const EdgeInsets.symmetric(vertical: 8),
                width: 40,
                height: 5,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              Container(
                padding: const EdgeInsets.all(16),
                color: const Color(0xFF1B5E20),
                child: Column(
                  children: [
                    Text(
                      '${match.homeTeam}  ${match.homeScore} - ${match.awayScore}  ${match.awayTeam}',
                      style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'الحالة: ${match.status == MatchStatus.live ? "🔴 مباشر" : match.timeOrStatus} | القناة: ${match.channel}',
                      style: const TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                  ],
                ),
              ),
              const Padding(
                padding: EdgeInsets.all(12.0),
                child: Text('👕 تشكيلة الفريقين وتقييمات اللاعبين ⭐', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              ),
              Expanded(
                child: matchPlayers.isEmpty
                    ? const Center(child: Text('لم يتم إدخال تشكيلة أو تقييمات لهذه المباراة بعد.'))
                    : ListView(
                        controller: scrollController,
                        padding: const EdgeInsets.all(12),
                        children: [
                          if (homePlayers.isNotEmpty) ...[
                            Text('تشكيلة ${match.homeTeam}:', style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1B5E20))),
                            const SizedBox(height: 8),
                            ...homePlayers.map((p) => _buildPlayerTile(p)),
                            const Divider(),
                          ],
                          if (awayPlayers.isNotEmpty) ...[
                            Text('تشكيلة ${match.awayTeam}:', style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1B5E20))),
                            const SizedBox(height: 8),
                            ...awayPlayers.map((p) => _buildPlayerTile(p)),
                          ],
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPlayerTile(PlayerItem player) {
    ImageProvider? imageProvider;
    if (player.photoUrl != null && player.photoUrl!.isNotEmpty) {
      if (player.photoUrl!.startsWith('http://') || player.photoUrl!.startsWith('https://') || player.photoUrl!.startsWith('data:')) {
        imageProvider = NetworkImage(player.photoUrl!);
      } else {
        imageProvider = FileImage(File(player.photoUrl!));
      }
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: const Color(0xFFE0E0E0),
          backgroundImage: imageProvider,
          child: imageProvider == null
              ? const Icon(Icons.person, color: Colors.grey)
              : null,
        ),
        title: Text(player.playerName, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text('المركز: ${player.position}'),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: player.rating >= 8.0 ? Colors.green.shade100 : Colors.amber.shade100,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: player.rating >= 8.0 ? Colors.green : Colors.amber),
          ),
          child: Text(
            '⭐ ${player.rating}',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF1B5E20),
        title: const Text(
          'يلا شوت - المباريات والنتائج',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      body: Column(
        children: [
          Container(
            color: Colors.white,
            height: 50,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              itemCount: _filters.length,
              itemBuilder: (context, index) {
                final filter = _filters[index];
                final isSelected = _selectedFilter == filter;
                return Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: FilterChip(
                    label: Text(filter),
                    selected: isSelected,
                    selectedColor: const Color(0xFFE8F5E9),
                    checkmarkColor: const Color(0xFF1B5E20),
                    labelStyle: TextStyle(
                      color: isSelected ? const Color(0xFF1B5E20) : Colors.black87,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                    onSelected: (selected) {
                      setState(() {
                        _selectedFilter = filter;
                      });
                    },
                  ),
                );
              },
            ),
          ),
          const Divider(height: 1),

          Expanded(
            child: widget.matches.isEmpty
                ? const Center(child: Text('لا توجد مباريات بعد! أضفها من لوحة الإدارة.'))
                : ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: widget.leagues.length,
                    itemBuilder: (context, index) {
                      final league = widget.leagues[index];
                      final leagueMatches = widget.matches.where((m) {
                        if (m.leagueId != league.id) return false;
                        if (_selectedFilter == 'مباشر') return m.status == MatchStatus.live;
                        if (_selectedFilter == 'نتائج انتهت') return m.status == MatchStatus.finished;
                        if (_selectedFilter == 'لم تبدأ بعد') return m.status == MatchStatus.notStarted;
                        return true;
                      }).toList();

                      if (leagueMatches.isEmpty) return const SizedBox.shrink();

                      return Card(
                        margin: const EdgeInsets.only(bottom: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        child: Column(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                              decoration: const BoxDecoration(
                                color: Color(0xFF1B5E20),
                                borderRadius: BorderRadius.only(
                                  topLeft: Radius.circular(12),
                                  topRight: Radius.circular(12),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Icon(league.icon, color: Colors.amber, size: 20),
                                  const SizedBox(width: 8),
                                  Text(
                                    league.name,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const Spacer(),
                                  Text(
                                    league.country,
                                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                                  ),
                                ],
                              ),
                            ),
                            ListView.separated(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: leagueMatches.length,
                              separatorBuilder: (context, index) => const Divider(height: 1),
                              itemBuilder: (context, mIndex) {
                                final match = leagueMatches[mIndex];
                                return InkWell(
                                  onTap: () => _openMatchDetails(context, match),
                                  child: Container(
                                    padding: const EdgeInsets.all(12),
                                    child: Column(
                                      children: [
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Expanded(
                                              child: Text(
                                                match.homeTeam,
                                                textAlign: TextAlign.end,
                                                style: const TextStyle(fontWeight: FontWeight.bold),
                                              ),
                                            ),
                                            Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                                              margin: const EdgeInsets.symmetric(horizontal: 8),
                                              decoration: BoxDecoration(
                                                color: match.status == MatchStatus.live
                                                    ? Colors.red.shade50
                                                    : (match.status == MatchStatus.finished ? Colors.green.shade50 : Colors.grey.shade100),
                                                borderRadius: BorderRadius.circular(20),
                                                border: Border.all(
                                                  color: match.status == MatchStatus.live
                                                      ? Colors.red
                                                      : (match.status == MatchStatus.finished ? Colors.green : Colors.grey.shade300),
                                                ),
                                              ),
                                              child: Column(
                                                children: [
                                                  Text(
                                                    '${match.homeScore} - ${match.awayScore}',
                                                    style: TextStyle(
                                                      fontWeight: FontWeight.bold,
                                                      fontSize: 16,
                                                      color: match.status == MatchStatus.live
                                                          ? Colors.red
                                                          : (match.status == MatchStatus.finished ? const Color(0xFF1B5E20) : Colors.black),
                                                    ),
                                                  ),
                                                  Text(
                                                    match.status == MatchStatus.live ? '🔴 ${match.timeOrStatus}' : match.timeOrStatus,
                                                    style: TextStyle(
                                                      fontSize: 11,
                                                      color: match.status == MatchStatus.live ? Colors.red : Colors.grey,
                                                      fontWeight: match.status == MatchStatus.live ? FontWeight.bold : FontWeight.normal,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            Expanded(
                                              child: Text(
                                                match.awayTeam,
                                                textAlign: TextAlign.start,
                                                style: const TextStyle(fontWeight: FontWeight.bold),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 6),
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            const Icon(Icons.tv, size: 12, color: Colors.grey),
                                            const SizedBox(width: 4),
                                            Text(match.channel, style: const TextStyle(fontSize: 11, color: Colors.grey)),
                                            const SizedBox(width: 12),
                                            const Icon(Icons.sports, size: 12, color: Color(0xFF1B5E20)),
                                            const SizedBox(width: 4),
                                            const Text('اضغط لعرض التشكيلة والتقييمات', style: TextStyle(fontSize: 11, color: Color(0xFF1B5E20), fontWeight: FontWeight.bold)),
                                          ],
                                        )
                                      ],
                                    ),
                                  ),
                                );
                              },
                            )
                          ],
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

// -------------------------------------------------------------
// 2. صفحة الترتيب (Standings View)
// -------------------------------------------------------------
class StandingsView extends StatelessWidget {
  final List<League> leagues;
  final List<StandingItem> standings;

  const StandingsView({super.key, required this.leagues, required this.standings});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF1B5E20),
        title: const Text('جدول ترتيب الفرق', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      body: standings.isEmpty
          ? const Center(child: Text('لا يوجد ترتيب مضاف بعد! أضفه من لوحة الإدارة.'))
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: leagues.length,
              itemBuilder: (context, index) {
                final league = leagues[index];
                final leagueStandings = standings.where((s) => s.leagueId == league.id).toList();

                if (leagueStandings.isEmpty) return const SizedBox.shrink();

                return Card(
                  margin: const EdgeInsets.only(bottom: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        decoration: const BoxDecoration(
                          color: Color(0xFF1B5E20),
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(12),
                            topRight: Radius.circular(12),
                          ),
                        ),
                        child: Text(
                          'ترتيب ${league.name}',
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                      ),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: DataTable(
                          columnSpacing: 18,
                          columns: const [
                            DataColumn(label: Text('#')),
                            DataColumn(label: Text('الفريق')),
                            DataColumn(label: Text('لعب')),
                            DataColumn(label: Text('فوز')),
                            DataColumn(label: Text('تعادل')),
                            DataColumn(label: Text('خسارة')),
                            DataColumn(label: Text('النقاط')),
                          ],
                          rows: List.generate(leagueStandings.length, (rank) {
                            final item = leagueStandings[rank];
                            return DataRow(
                              cells: [
                                DataCell(Text('${rank + 1}', style: const TextStyle(fontWeight: FontWeight.bold))),
                                DataCell(Text(item.teamName, style: const TextStyle(fontWeight: FontWeight.bold))),
                                DataCell(Text('${item.played}')),
                                DataCell(Text('${item.won}', style: const TextStyle(color: Colors.green))),
                                DataCell(Text('${item.draw}', style: const TextStyle(color: Colors.orange))),
                                DataCell(Text('${item.lost}', style: const TextStyle(color: Colors.red))),
                                DataCell(Text('${item.points}', style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1B5E20)))),
                              ],
                            );
                          }),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}

// -------------------------------------------------------------
// 3. صفحة الهدافين (Top Scorers View)
// -------------------------------------------------------------
class TopScorersView extends StatelessWidget {
  final List<League> leagues;
  final List<TopScorerItem> topScorers;

  const TopScorersView({super.key, required this.leagues, required this.topScorers});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF1B5E20),
        title: const Text('قائمة الهدافين', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      body: topScorers.isEmpty
          ? const Center(child: Text('لا يوجد هدافون مضافون بعد!'))
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: leagues.length,
              itemBuilder: (context, index) {
                final league = leagues[index];
                final leagueScorers = topScorers.where((s) => s.leagueId == league.id).toList();

                if (leagueScorers.isEmpty) return const SizedBox.shrink();

                return Card(
                  margin: const EdgeInsets.only(bottom: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        decoration: const BoxDecoration(
                          color: Color(0xFF1B5E20),
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(12),
                            topRight: Radius.circular(12),
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.sports, color: Colors.amber, size: 20),
                            const SizedBox(width: 8),
                            Text(
                              'هدافوا ${league.name}',
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
                      ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: leagueScorers.length,
                        separatorBuilder: (context, index) => const Divider(height: 1),
                        itemBuilder: (context, sIndex) {
                          final scorer = leagueScorers[sIndex];
                          return ListTile(
                            leading: CircleAvatar(
                              backgroundColor: const Color(0xFF1B5E20),
                              child: Text(
                                '${sIndex + 1}',
                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                              ),
                            ),
                            title: Text(scorer.playerName, style: const TextStyle(fontWeight: FontWeight.bold)),
                            subtitle: Text('الفريق: ${scorer.teamName} | صناعة: ${scorer.assists}'),
                            trailing: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: Colors.amber.shade100,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                '${scorer.goals} أهداف',
                                style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black87),
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}

// -------------------------------------------------------------
// 4. عرض الأخبار (News View)
// -------------------------------------------------------------
class NewsView extends StatelessWidget {
  final List<NewsItem> newsList;

  const NewsView({super.key, required this.newsList});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF1B5E20),
        title: const Text('الأخبار الرياضية', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      body: newsList.isEmpty
          ? const Center(child: Text('لا توجد أخبار محفوظة'))
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: newsList.length,
              itemBuilder: (context, index) {
                final news = newsList[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: Color(0xFFC8E6C9),
                      child: Icon(Icons.newspaper, color: Color(0xFF1B5E20)),
                    ),
                    title: Text(news.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text(news.time),
                  ),
                );
              },
            ),
    );
  }
}

// -------------------------------------------------------------
// 5. لوحة الإدارة المحميّة برمز سرّي (Admin Dashboard)
// -------------------------------------------------------------
class AdminDashboardView extends StatelessWidget {
  final List<League> leagues;
  final List<Team> teams;
  final List<MatchItem> matches;
  final List<NewsItem> newsList;
  final List<StandingItem> standings;
  final List<TopScorerItem> topScorers;
  final List<PlayerItem> players;

  final Function(League) onAddLeague;
  final Function(String) onDeleteLeague;
  final Function(Team) onAddTeam;
  final Function(String) onDeleteTeam;
  final Function(MatchItem) onAddMatch;
  final Function(String) onDeleteMatch;
  final Function(PlayerItem) onAddPlayer;
  final Function(String) onDeletePlayer;
  final Function(String, String, String, MatchStatus) onUpdateScore;
  final Function(NewsItem) onAddNews;
  final Function(StandingItem) onAddStanding;
  final Function(String) onDeleteStanding;
  final Function(TopScorerItem) onAddTopScorer;
  final Function(String) onDeleteTopScorer;
  final VoidCallback onClearAllData;
  final VoidCallback onLockAdmin;

  const AdminDashboardView({
    super.key,
    required this.leagues,
    required this.teams,
    required this.matches,
    required this.newsList,
    required this.standings,
    required this.topScorers,
    required this.players,
    required this.onAddLeague,
    required this.onDeleteLeague,
    required this.onAddTeam,
    required this.onDeleteTeam,
    required this.onAddMatch,
    required this.onDeleteMatch,
    required this.onAddPlayer,
    required this.onDeletePlayer,
    required this.onUpdateScore,
    required this.onAddNews,
    required this.onAddStanding,
    required this.onDeleteStanding,
    required this.onAddTopScorer,
    required this.onDeleteTopScorer,
    required this.onClearAllData,
    required this.onLockAdmin,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF1B5E20),
        title: const Text('لوحة التحكم والإدارة', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.lock, color: Colors.amber),
            tooltip: 'قفل الإدارة',
            onPressed: onLockAdmin,
          ),
          IconButton(
            icon: const Icon(Icons.delete_forever, color: Colors.white),
            tooltip: 'تفريغ البيانات',
            onPressed: () {
              showDialog(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('تفريغ قاعدة البيانات'),
                  content: const Text('هل أنت متأكد من مسح كافة الفرق والمباريات والدوريات؟'),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                      onPressed: () {
                        onClearAllData();
                        Navigator.pop(ctx);
                      },
                      child: const Text('مسح الكل', style: TextStyle(color: Colors.white)),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.green.shade50,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.green.shade300),
            ),
            child: const Row(
              children: [
                Icon(Icons.verified_user, color: Color(0xFF1B5E20)),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'أهلاً بك! يمكنك اختيار صورة اللاعب مباشرة من المعرض 🖼️ عند إضافة التشكيلة.',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // 1. إضافة دوري
          Card(
            child: ListTile(
              leading: const Icon(Icons.emoji_events, color: Color(0xFF1B5E20)),
              title: const Text('1. إضافة دوري / بطولة جديدة', style: TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text('عدد الدوريات: ${leagues.length}'),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () => _showAddLeagueDialog(context),
            ),
          ),

          // 2. إضافة فريق
          Card(
            child: ListTile(
              leading: const Icon(Icons.add_circle, color: Color(0xFF1B5E20)),
              title: const Text('2. إضافة فريق جديد', style: TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text('عدد الفرق: ${teams.length}'),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () => _showAddTeamDialog(context),
            ),
          ),

          // 3. إضافة مباراة
          Card(
            child: ListTile(
              leading: const Icon(Icons.sports, color: Color(0xFF1B5E20)),
              title: const Text('3. إضافة مباراة جديدة', style: TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text('عدد المباريات: ${matches.length}'),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () => _showAddMatchDialog(context),
            ),
          ),

          // 4. إضافة لاعب بالتشكيلة
          Card(
            child: ListTile(
              leading: const Icon(Icons.photo_library, color: Color(0xFF1B5E20)),
              title: const Text('4. إضافة لاعب وصورته من المعرض 🖼️⭐', style: TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text('عدد اللاعبين المضافين: ${players.length}'),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () => _showAddPlayerDialog(context),
            ),
          ),

          // 5. إضافة ترتيب
          Card(
            child: ListTile(
              leading: const Icon(Icons.leaderboard, color: Color(0xFF1B5E20)),
              title: const Text('5. إضافة ترتيب فريق في الجدول', style: TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text('صفوف الترتيب: ${standings.length}'),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () => _showAddStandingDialog(context),
            ),
          ),

          // 6. إضافة هداف
          Card(
            child: ListTile(
              leading: const Icon(Icons.person_add, color: Color(0xFF1B5E20)),
              title: const Text('6. إضافة هداف في القائمة', style: TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text('عدد الهدافين: ${topScorers.length}'),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () => _showAddTopScorerDialog(context),
            ),
          ),

          const SizedBox(height: 20),
          const Text('قائمة المباريات المضافة (تعديل النتيجة أو الحذف):', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
          const SizedBox(height: 10),

          if (matches.isEmpty)
            const Padding(
              padding: EdgeInsets.all(12.0),
              child: Text('لا توجد مباريات مضافة بعد.', style: TextStyle(color: Colors.grey)),
            ),

          ...matches.map((m) {
            return Card(
              child: ListTile(
                title: Text('${m.homeTeam} VS ${m.awayTeam}'),
                subtitle: Text('الوقت: ${m.matchStartTime ?? m.timeOrStatus} | النتيجة: ${m.homeScore}-${m.awayScore} (${m.status == MatchStatus.live ? "مباشر 🔴" : m.timeOrStatus})'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit, color: Colors.blue),
                      onPressed: () => _showUpdateScoreDialog(context, m),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => onDeleteMatch(m.id),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  void _showAddPlayerDialog(BuildContext context) {
    if (matches.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('قم بإضافة مباراة أولاً لإضافة تشكيلتها!'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    String selectedMatchId = matches.first.id;
    MatchItem currentMatch = matches.firstWhere(
      (m) => m.id == selectedMatchId,
      orElse: () => matches.first,
    );
    String selectedTeam = currentMatch.homeTeam;
    String? selectedPhotoPath;

    final nameCtrl = TextEditingController();
    final posCtrl = TextEditingController(text: 'مهاجم');
    final photoCtrl = TextEditingController();
    final ratingCtrl = TextEditingController(text: '8.5');

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setState) {
          final activeMatch = matches.firstWhere(
            (m) => m.id == selectedMatchId,
            orElse: () => matches.first,
          );

          final teamList = {activeMatch.homeTeam, activeMatch.awayTeam}.toList();
          if (!teamList.contains(selectedTeam)) {
            selectedTeam = teamList.first;
          }

          ImageProvider? avatarImage;
          if (selectedPhotoPath != null && selectedPhotoPath!.isNotEmpty) {
            if (selectedPhotoPath!.startsWith('http')) {
              avatarImage = NetworkImage(selectedPhotoPath!);
            } else {
              avatarImage = FileImage(File(selectedPhotoPath!));
            }
          }

          return AlertDialog(
            title: const Text('إضافة لاعب للتشكيلة وتقييمه'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  GestureDetector(
                    onTap: () async {
                      final picker = ImagePicker();
                      final XFile? image = await picker.pickImage(source: ImageSource.gallery);
                      if (image != null) {
                        setState(() {
                          selectedPhotoPath = image.path;
                          photoCtrl.text = image.path;
                        });
                      }
                    },
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 36,
                          backgroundColor: const Color(0xFFC8E6C9),
                          backgroundImage: avatarImage,
                          child: avatarImage == null
                              ? const Icon(Icons.add_a_photo, size: 30, color: Color(0xFF1B5E20))
                              : null,
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'اضغط لاختيار صورة للاعب من المعرض 🖼️ (اختياري)',
                          style: TextStyle(fontSize: 11, color: Color(0xFF1B5E20), fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: selectedMatchId,
                    decoration: const InputDecoration(labelText: 'اختر المباراة'),
                    items: matches.map((m) {
                      return DropdownMenuItem<String>(
                        value: m.id,
                        child: Text('${m.homeTeam} ضد ${m.awayTeam}'),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setState(() {
                          selectedMatchId = val;
                          final match = matches.firstWhere((m) => m.id == val);
                          selectedTeam = match.homeTeam;
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    key: ValueKey('team_dropdown_$selectedMatchId'),
                    initialValue: selectedTeam,
                    decoration: const InputDecoration(labelText: 'اختر الفريق'),
                    items: teamList.map((tName) {
                      return DropdownMenuItem<String>(
                        value: tName,
                        child: Text(tName),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setState(() {
                          selectedTeam = val;
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(labelText: 'اسم اللاعب'),
                  ),
                  TextField(
                    controller: posCtrl,
                    decoration: const InputDecoration(labelText: 'المركز (حارس/مدافع/وسط/مهاجم)'),
                  ),
                  TextField(
                    controller: photoCtrl,
                    decoration: const InputDecoration(labelText: 'أو أدخل رابط صورة (URL) اختياري'),
                    onChanged: (val) {
                      setState(() {
                        selectedPhotoPath = val.trim();
                      });
                    },
                  ),
                  TextField(
                    controller: ratingCtrl,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(labelText: 'تقييم اللاعب من 10 (مثل 8.7)'),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('إلغاء'),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1B5E20)),
                onPressed: () {
                  if (nameCtrl.text.isNotEmpty) {
                    final finalPhoto = selectedPhotoPath ?? photoCtrl.text.trim();
                    onAddPlayer(PlayerItem(
                      id: DateTime.now().millisecondsSinceEpoch.toString(),
                      matchId: selectedMatchId,
                      teamName: selectedTeam,
                      playerName: nameCtrl.text.trim(),
                      position: posCtrl.text.trim(),
                      photoUrl: finalPhoto.isEmpty ? null : finalPhoto,
                      rating: double.tryParse(ratingCtrl.text.trim()) ?? 7.5,
                    ));
                    Navigator.pop(ctx);
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('يرجى إدخال اسم اللاعب!')),
                    );
                  }
                },
                child: const Text('حفظ اللاعب', style: TextStyle(color: Colors.white)),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showAddTeamDialog(BuildContext context) {
    final nameController = TextEditingController();
    final countryController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('إضافة فريق جديد'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameController, decoration: const InputDecoration(labelText: 'اسم الفريق')),
            TextField(controller: countryController, decoration: const InputDecoration(labelText: 'الدولة')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
          ElevatedButton(
            onPressed: () {
              if (nameController.text.isNotEmpty) {
                onAddTeam(Team(
                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                  name: nameController.text,
                  country: countryController.text.isEmpty ? 'عام' : countryController.text,
                ));
                Navigator.pop(ctx);
              }
            },
            child: const Text('حفظ الفريق'),
          ),
        ],
      ),
    );
  }

  void _showAddLeagueDialog(BuildContext context) {
    final nameController = TextEditingController();
    final countryController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('إضافة دوري جديد'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameController, decoration: const InputDecoration(labelText: 'اسم الدوري')),
            TextField(controller: countryController, decoration: const InputDecoration(labelText: 'البلد')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
          ElevatedButton(
            onPressed: () {
              if (nameController.text.isNotEmpty) {
                onAddLeague(League(
                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                  name: nameController.text,
                  country: countryController.text.isEmpty ? 'دولي' : countryController.text,
                ));
                Navigator.pop(ctx);
              }
            },
            child: const Text('حفظ الدوري'),
          ),
        ],
      ),
    );
  }

  void _showAddMatchDialog(BuildContext context) {
    if (teams.length < 2 || leagues.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('يجب إضافة دوري وفريقين على الأقل أولاً!'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    String selectedLeagueId = leagues.first.id;
    String homeTeam = teams[0].name;
    String awayTeam = teams.length > 1 ? teams[1].name : teams[0].name;
    final channelController = TextEditingController(text: 'beIN Sports');
    final commentatorController = TextEditingController(text: 'معلق الرياضة');

    final now = DateTime.now();
    final defaultHour = now.hour.toString().padLeft(2, '0');
    final defaultMinute = now.minute.toString().padLeft(2, '0');
    final timeController = TextEditingController(text: '$defaultHour:$defaultMinute');

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('إضافة مباراة جديدة وتحديد الوقت'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: selectedLeagueId,
                  decoration: const InputDecoration(labelText: 'اختر الدوري'),
                  items: leagues.map((l) => DropdownMenuItem(value: l.id, child: Text(l.name))).toList(),
                  onChanged: (val) => setState(() => selectedLeagueId = val!),
                ),
                DropdownButtonFormField<String>(
                  initialValue: homeTeam,
                  decoration: const InputDecoration(labelText: 'الفريق المستضيف'),
                  items: teams.map((t) => DropdownMenuItem(value: t.name, child: Text(t.name))).toList(),
                  onChanged: (val) => setState(() => homeTeam = val!),
                ),
                DropdownButtonFormField<String>(
                  initialValue: awayTeam,
                  decoration: const InputDecoration(labelText: 'الفريق الضيف'),
                  items: teams.map((t) => DropdownMenuItem(value: t.name, child: Text(t.name))).toList(),
                  onChanged: (val) => setState(() => awayTeam = val!),
                ),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: timeController,
                        decoration: const InputDecoration(
                          labelText: 'وقت المباراة (HH:mm)',
                          hintText: 'مثلاً 15:30',
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.access_time, color: Color(0xFF1B5E20)),
                      onPressed: () async {
                        final picked = await showTimePicker(
                          context: context,
                          initialTime: TimeOfDay.now(),
                        );
                        if (picked != null) {
                          final h = picked.hour.toString().padLeft(2, '0');
                          final m = picked.minute.toString().padLeft(2, '0');
                          setState(() {
                            timeController.text = '$h:$m';
                          });
                        }
                      },
                    ),
                  ],
                ),
                TextField(controller: channelController, decoration: const InputDecoration(labelText: 'القناة')),
                TextField(controller: commentatorController, decoration: const InputDecoration(labelText: 'المعلق')),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
            ElevatedButton(
              onPressed: () {
                onAddMatch(MatchItem(
                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                  leagueId: selectedLeagueId,
                  homeTeam: homeTeam,
                  awayTeam: awayTeam,
                  homeScore: '0',
                  awayScore: '0',
                  timeOrStatus: timeController.text,
                  matchStartTime: timeController.text,
                  status: MatchStatus.notStarted,
                  channel: channelController.text,
                  commentator: commentatorController.text,
                ));
                Navigator.pop(ctx);
              },
              child: const Text('حفظ المباراة'),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddStandingDialog(BuildContext context) {
    if (teams.isEmpty || leagues.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('أضف دوري وفريق أولاً!'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    String selectedLeagueId = leagues.first.id;
    String selectedTeam = teams.first.name;
    final playedCtrl = TextEditingController(text: '10');
    final wonCtrl = TextEditingController(text: '7');
    final drawCtrl = TextEditingController(text: '2');
    final lostCtrl = TextEditingController(text: '1');
    final pointsCtrl = TextEditingController(text: '23');

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('إضافة ترتيب فريق في الدوري'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: selectedLeagueId,
                  decoration: const InputDecoration(labelText: 'الدوري'),
                  items: leagues.map((l) => DropdownMenuItem(value: l.id, child: Text(l.name))).toList(),
                  onChanged: (val) => setState(() => selectedLeagueId = val!),
                ),
                DropdownButtonFormField<String>(
                  initialValue: selectedTeam,
                  decoration: const InputDecoration(labelText: 'الفريق'),
                  items: teams.map((t) => DropdownMenuItem(value: t.name, child: Text(t.name))).toList(),
                  onChanged: (val) => setState(() => selectedTeam = val!),
                ),
                TextField(controller: playedCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'عدد المباريات')),
                TextField(controller: wonCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'فوز')),
                TextField(controller: drawCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'تعادل')),
                TextField(controller: lostCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'خسارة')),
                TextField(controller: pointsCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'النقاط')),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
            ElevatedButton(
              onPressed: () {
                onAddStanding(StandingItem(
                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                  leagueId: selectedLeagueId,
                  teamName: selectedTeam,
                  played: int.tryParse(playedCtrl.text) ?? 0,
                  won: int.tryParse(wonCtrl.text) ?? 0,
                  draw: int.tryParse(drawCtrl.text) ?? 0,
                  lost: int.tryParse(lostCtrl.text) ?? 0,
                  points: int.tryParse(pointsCtrl.text) ?? 0,
                ));
                Navigator.pop(ctx);
              },
              child: const Text('حفظ الترتيب'),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddTopScorerDialog(BuildContext context) {
    if (leagues.isEmpty || teams.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('أضف دوري وفريق أولاً!'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    String selectedLeagueId = leagues.first.id;
    String selectedTeam = teams.first.name;
    final playerCtrl = TextEditingController();
    final goalsCtrl = TextEditingController(text: '5');
    final assistsCtrl = TextEditingController(text: '2');

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('إضافة هداف جديد'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: selectedLeagueId,
                  decoration: const InputDecoration(labelText: 'الدوري'),
                  items: leagues.map((l) => DropdownMenuItem(value: l.id, child: Text(l.name))).toList(),
                  onChanged: (val) => setState(() => selectedLeagueId = val!),
                ),
                TextField(controller: playerCtrl, decoration: const InputDecoration(labelText: 'اسم اللاعب')),
                DropdownButtonFormField<String>(
                  initialValue: selectedTeam,
                  decoration: const InputDecoration(labelText: 'الفريق'),
                  items: teams.map((t) => DropdownMenuItem(value: t.name, child: Text(t.name))).toList(),
                  onChanged: (val) => setState(() => selectedTeam = val!),
                ),
                TextField(controller: goalsCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'عدد الأهداف')),
                TextField(controller: assistsCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'الصناعة (Assists)')),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
            ElevatedButton(
              onPressed: () {
                if (playerCtrl.text.isNotEmpty) {
                  onAddTopScorer(TopScorerItem(
                    id: DateTime.now().millisecondsSinceEpoch.toString(),
                    leagueId: selectedLeagueId,
                    playerName: playerCtrl.text,
                    teamName: selectedTeam,
                    goals: int.tryParse(goalsCtrl.text) ?? 0,
                    assists: int.tryParse(assistsCtrl.text) ?? 0,
                  ));
                  Navigator.pop(ctx);
                }
              },
              child: const Text('حفظ الهداف'),
            ),
          ],
        ),
      ),
    );
  }

  void _showUpdateScoreDialog(BuildContext context, MatchItem match) {
    final homeScoreController = TextEditingController(text: match.homeScore);
    final awayScoreController = TextEditingController(text: match.awayScore);
    MatchStatus selectedStatus = match.status;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text('تعديل نتيجة: ${match.homeTeam} ضد ${match.awayTeam}'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: homeScoreController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(labelText: 'أهداف ${match.homeTeam}'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: awayScoreController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(labelText: 'أهداف ${match.awayTeam}'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<MatchStatus>(
                initialValue: selectedStatus,
                decoration: const InputDecoration(labelText: 'حالة المباراة'),
                items: const [
                  DropdownMenuItem(value: MatchStatus.notStarted, child: Text('لم تبدأ بعد')),
                  DropdownMenuItem(value: MatchStatus.live, child: Text('مباشر (جارية الآن)')),
                  DropdownMenuItem(value: MatchStatus.finished, child: Text('انتهت المباراة (النتيجة النهائية)')),
                ],
                onChanged: (val) => setState(() => selectedStatus = val!),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
            ElevatedButton(
              onPressed: () {
                onUpdateScore(
                  match.id,
                  homeScoreController.text,
                  awayScoreController.text,
                  selectedStatus,
                );
                Navigator.pop(ctx);
              },
              child: const Text('تحديث'),
            ),
          ],
        ),
      ),
    );
  }
}
