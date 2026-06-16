import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../services/supabase_service.dart';
import '../models/fixture.dart';
import '../models/prediction.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _isLoading = true;
  List<Fixture> _fixtures = [];
  Map<int, String> _userPredictions = {}; // fixture_id -> '1', 'X', '2'

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    final supabase = Provider.of<SupabaseService>(context, listen: false);
    final user = supabase.currentUser;

    try {
      final fixtures = await supabase.getUpcomingFixtures();
      
      List<Prediction> predictions = [];
      if (user != null) {
        predictions = await supabase.getUserPredictions(user.id);
      }

      final predictionsMap = {
        for (var p in predictions) p.fixtureId: p.prediction ?? ''
      };

      if (mounted) {
        setState(() {
          _fixtures = fixtures;
          _userPredictions = predictionsMap;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Maçlar yüklenirken hata oluştu: $e'), backgroundColor: Colors.red),
        );
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _makePrediction(int fixtureId, String prediction) async {
    final supabase = Provider.of<SupabaseService>(context, listen: false);
    
    // Optimistic UI update
    setState(() {
      _userPredictions[fixtureId] = prediction;
    });

    try {
      await supabase.makePrediction(fixtureId, prediction);
    } catch (e) {
      // Revert on error
      setState(() {
        _userPredictions.remove(fixtureId);
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Tahmin kaydedilemedi: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  Widget _buildPredictionButton(int fixtureId, String label, double? odd, String predictionValue) {
    final isSelected = _userPredictions[fixtureId] == predictionValue;
    final displayOdd = odd?.toStringAsFixed(2) ?? '-';

    return Expanded(
      child: GestureDetector(
        onTap: () => _makePrediction(fixtureId, predictionValue),
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 4.0),
          padding: const EdgeInsets.symmetric(vertical: 8.0),
          decoration: BoxDecoration(
            color: isSelected ? Colors.greenAccent : const Color(0xFF2D2D44),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isSelected ? Colors.greenAccent : Colors.transparent,
              width: 2,
            ),
          ),
          child: Column(
            children: [
              Text(
                label,
                style: TextStyle(
                  color: isSelected ? Colors.black : Colors.grey,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                displayOdd,
                style: TextStyle(
                  color: isSelected ? Colors.black : Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator(color: Colors.greenAccent));
    }

    if (_fixtures.isEmpty) {
      return const Center(
        child: Text("Bugün için hiç maç bulunamadı.", style: TextStyle(color: Colors.white, fontSize: 16)),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16.0),
      itemCount: _fixtures.length,
      itemBuilder: (context, index) {
        final fixture = _fixtures[index];
        final timeStr = fixture.matchTime != null 
            ? DateFormat('HH:mm').format(fixture.matchTime!.toLocal())
            : '--:--';

        return Container(
          margin: const EdgeInsets.only(bottom: 16.0),
          padding: const EdgeInsets.all(16.0),
          decoration: BoxDecoration(
            color: const Color(0xFF262638),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(fixture.leagueName ?? 'Lig', style: const TextStyle(color: Colors.grey, fontSize: 12)),
                  Text(timeStr, style: const TextStyle(color: Colors.greenAccent, fontWeight: FontWeight.bold)),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Expanded(
                    child: Text(
                      fixture.homeTeam,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 16),
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.0),
                    child: Text("vs", style: TextStyle(color: Colors.grey)),
                  ),
                  Expanded(
                    child: Text(
                      fixture.awayTeam,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 16),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  _buildPredictionButton(fixture.id, "1", fixture.homeOdd, "1"),
                  _buildPredictionButton(fixture.id, "X", fixture.drawOdd, "X"),
                  _buildPredictionButton(fixture.id, "2", fixture.awayOdd, "2"),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
