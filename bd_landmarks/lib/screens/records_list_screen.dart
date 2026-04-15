import 'package:flutter/material.dart';
import '../models/landmark.dart';
import '../services/api_service.dart';
import '../widgets/landmark_card.dart';

class RecordsListScreen extends StatefulWidget {
  const RecordsListScreen({super.key});

  @override
  State<RecordsListScreen> createState() => _RecordsListScreenState();
}

class _RecordsListScreenState extends State<RecordsListScreen> {
  final ApiService _apiService = ApiService();
  List<Landmark> _allLandmarks = [];
  List<Landmark> _filteredLandmarks = [];
  bool _isLoading = true;
  String? _error;

  // Filter and Sort states
  double _minScore = 0.0;
  bool _sortByScore = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final landmarks = await _apiService.fetchLandmarks();
      setState(() {
        _allLandmarks = landmarks;
        _applyFiltersAndSort();
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  void _applyFiltersAndSort() {
    setState(() {
      // 1. Filter by minimum score
      _filteredLandmarks = _allLandmarks
          .where((l) => l.score >= _minScore)
          .toList();

      // 2. Sort by score if enabled
      if (_sortByScore) {
        _filteredLandmarks.sort((a, b) => b.score.compareTo(a.score));
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Landmarks'),
        actions: [
          IconButton(
            icon: Icon(_sortByScore ? Icons.sort : Icons.filter_list),
            onPressed: () {
              setState(() => _sortByScore = !_sortByScore);
              _applyFiltersAndSort();
            },
            tooltip: 'Toggle Score Sort',
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadData,
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                const Text('Min Score:'),
                Expanded(
                  child: Slider(
                    value: _minScore,
                    min: 0,
                    max: 100,
                    divisions: 10,
                    label: _minScore.round().toString(),
                    onChanged: (value) {
                      setState(() => _minScore = value);
                      _applyFiltersAndSort();
                    },
                  ),
                ),
                Text(_minScore.round().toString()),
              ],
            ),
          ),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? _buildErrorWidget()
              : _filteredLandmarks.isEmpty
                  ? const Center(child: Text('No landmarks match your criteria'))
                  : ListView.builder(
                      itemCount: _filteredLandmarks.length,
                      itemBuilder: (context, index) {
                        final landmark = _filteredLandmarks[index];
                        return LandmarkCard(landmark: landmark);
                      },
                    ),
    );
  }

  Widget _buildErrorWidget() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, color: Colors.red, size: 60),
          const SizedBox(height: 16),
          Text('Error: $_error'),
          const SizedBox(height: 16),
          ElevatedButton(onPressed: _loadData, child: const Text('Retry')),
        ],
      ),
    );
  }
}
