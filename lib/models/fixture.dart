class Fixture {
  final int id;
  final String homeTeam;
  final String awayTeam;
  final String? homeLogo;
  final String? awayLogo;
  final String? leagueName;
  final DateTime? matchTime;
  final String? status;
  final int? homeScore;
  final int? awayScore;
  final double? homeOdd;
  final double? drawOdd;
  final double? awayOdd;

  Fixture({
    required this.id,
    required this.homeTeam,
    required this.awayTeam,
    this.homeLogo,
    this.awayLogo,
    this.leagueName,
    this.matchTime,
    this.status,
    this.homeScore,
    this.awayScore,
    this.homeOdd,
    this.drawOdd,
    this.awayOdd,
  });

  factory Fixture.fromJson(Map<String, dynamic> json) {
    return Fixture(
      id: json['id'],
      homeTeam: json['home_team'],
      awayTeam: json['away_team'],
      homeLogo: json['home_logo'],
      awayLogo: json['away_logo'],
      leagueName: json['league_name'],
      matchTime: json['match_time'] != null ? DateTime.parse(json['match_time']) : null,
      status: json['status'],
      homeScore: json['home_score'],
      awayScore: json['away_score'],
      homeOdd: json['home_odd']?.toDouble(),
      drawOdd: json['draw_odd']?.toDouble(),
      awayOdd: json['away_odd']?.toDouble(),
    );
  }
}
