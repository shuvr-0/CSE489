import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../models/landmark.dart';
import '../services/api_service.dart';

class LandmarkBottomSheet extends StatefulWidget {
  final Landmark landmark;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final VoidCallback? onVisit;

  const LandmarkBottomSheet({
    super.key,
    required this.landmark,
    this.onEdit,
    this.onDelete,
    this.onVisit,
  });

  @override
  State<LandmarkBottomSheet> createState() => _LandmarkBottomSheetState();
}

class _LandmarkBottomSheetState extends State<LandmarkBottomSheet> {
  bool _isVisiting = false;

  Future<void> _handleVisit() async {
    setState(() => _isVisiting = true);
    try {
      // 1. Check/Request Permissions
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.always || permission == LocationPermission.whileInUse) {
        // 2. Get Current Location
        Position position = await Geolocator.getCurrentPosition();

        // 3. Call API
        final result = await ApiService().visitLandmark(
          widget.landmark.id,
          widget.landmark.title,
          position.latitude,
          position.longitude,
        );

        if (mounted) {
          final distance = result['distance'] ?? 'unknown';
          final message = result['message'] ?? 'Visit recorded!';
          
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('$message. Distance: $distance km'),
              backgroundColor: Colors.green,
            ),
          );
          
          if (widget.onVisit != null) widget.onVisit!();
          Navigator.pop(context);
        }
      } else {
        throw Exception('Location permission denied');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isVisiting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  widget.landmark.title,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: _getScoreColor(widget.landmark.score).withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: _getScoreColor(widget.landmark.score)),
                ),
                child: Text(
                  'Score: ${widget.landmark.score}',
                  style: TextStyle(
                    color: _getScoreColor(widget.landmark.score),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (widget.landmark.imageUrl.isNotEmpty)
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                widget.landmark.imageUrl,
                height: 200,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(
                  height: 200,
                  color: Colors.grey[200],
                  child: const Icon(Icons.broken_image, size: 50, color: Colors.grey),
                ),
              ),
            ),
          const SizedBox(height: 16),
          Text('Visits: ${widget.landmark.visitCount} | Avg Distance: ${widget.landmark.avgDistance.toStringAsFixed(2)} km',
              style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _isVisiting ? null : _handleVisit,
                  icon: _isVisiting 
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.directions_run),
                  label: const Text('VISIT'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              TextButton.icon(
                onPressed: () {
                  // Implement edit or navigate to edit
                },
                icon: const Icon(Icons.edit),
                label: const Text('Edit'),
              ),
              TextButton.icon(
                onPressed: () async {
                   final confirmed = await showDialog<bool>(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('Delete Landmark'),
                      content: const Text('Are you sure you want to delete this?'),
                      actions: [
                        TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
                        TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Delete', style: TextStyle(color: Colors.red))),
                      ],
                    ),
                  );
                  if (confirmed == true) {
                    await ApiService().deleteLandmark(widget.landmark.id);
                    if (mounted) {
                      widget.onDelete?.call();
                      Navigator.pop(context);
                    }
                  }
                },
                icon: const Icon(Icons.delete, color: Colors.red),
                label: const Text('Delete', style: TextStyle(color: Colors.red)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Color _getScoreColor(double score) {
    if (score < 30) return Colors.red;
    if (score < 70) return Colors.orange;
    return Colors.green;
  }
}
