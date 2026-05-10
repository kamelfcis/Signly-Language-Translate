import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../widgets/glass_card.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  double _confidenceThreshold = 0.55;
  int _windowSize = 3;
  bool _showRawPredictions = false;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _confidenceThreshold = prefs.getDouble('confidence_threshold') ?? 0.55;
      _windowSize = prefs.getInt('window_size') ?? 3;
      _showRawPredictions = prefs.getBool('show_raw_predictions') ?? false;
    });
  }

  Future<void> _saveSettings() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('confidence_threshold', _confidenceThreshold);
    await prefs.setInt('window_size', _windowSize);
    await prefs.setBool('show_raw_predictions', _showRawPredictions);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Settings saved!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Text(
              'Recognition Settings',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
          ),
          GlassCard(
            borderRadius: 16,
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Confidence Threshold',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Text(
                      _confidenceThreshold.toStringAsFixed(2),
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            color: Colors.cyan,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Slider(
                  value: _confidenceThreshold,
                  min: 0.3,
                  max: 0.95,
                  divisions: 13,
                  onChanged: (v) => setState(() => _confidenceThreshold = v),
                ),
                const SizedBox(height: 8),
                Text(
                  '⚠️ Lower = more lenient (0.3-0.5 for learning, 0.6-0.8 for accuracy)',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: Colors.amber,
                      ),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Stability Window Size',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Text(
                      '$_windowSize frames',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            color: Colors.cyan,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Slider(
                  value: _windowSize.toDouble(),
                  min: 1,
                  max: 10,
                  divisions: 9,
                  onChanged: (v) => setState(() => _windowSize = v.toInt()),
                ),
                const SizedBox(height: 8),
                Text(
                  '⚠️ Smaller = faster response (1-3 frames), Larger = more stable (5-10 frames)',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: Colors.amber,
                      ),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Debug Mode: Show Raw Predictions',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Switch(
                      value: _showRawPredictions,
                      onChanged: (v) => setState(() => _showRawPredictions = v),
                    ),
                  ],
                ),
                Text(
                  'Shows top 3 model predictions without filtering',
                  style: Theme.of(context).textTheme.labelSmall,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          GlassCard(
            borderRadius: 16,
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Quick Tuning Presets',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 12),
                _PresetButton(
                  label: 'Beginner (Lenient)',
                  description: 'Easy to recognize, fast feedback',
                  onTap: () => setState(() {
                    _confidenceThreshold = 0.45;
                    _windowSize = 2;
                  }),
                ),
                const SizedBox(height: 8),
                _PresetButton(
                  label: 'Balanced (Recommended)',
                  description: 'Good mix of speed and accuracy',
                  onTap: () => setState(() {
                    _confidenceThreshold = 0.55;
                    _windowSize = 3;
                  }),
                ),
                const SizedBox(height: 8),
                _PresetButton(
                  label: 'Expert (Strict)',
                  description: 'Only recognize high-confidence matches',
                  onTap: () => setState(() {
                    _confidenceThreshold = 0.75;
                    _windowSize = 5;
                  }),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: _saveSettings,
              icon: const Icon(Icons.save_rounded),
              label: const Text('Save Settings'),
            ),
          ),
          const SizedBox(height: 16),
          GlassCard(
            borderRadius: 16,
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Troubleshooting Tips',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 12),
                _TipWidget(
                  icon: Icons.lightbulb_rounded,
                  title: 'Signs not recognized?',
                  description: 'Lower confidence threshold or reduce window size',
                ),
                const SizedBox(height: 10),
                _TipWidget(
                  icon: Icons.photo_camera_rounded,
                  title: 'Wrong signs detected?',
                  description: 'Ensure good lighting and clear hand visibility',
                ),
                const SizedBox(height: 10),
                _TipWidget(
                  icon: Icons.speed_rounded,
                  title: 'Too slow to respond?',
                  description: 'Reduce window size for faster recognition',
                ),
                const SizedBox(height: 10),
                _TipWidget(
                  icon: Icons.check_circle_rounded,
                  title: 'Too many false positives?',
                  description: 'Increase confidence threshold or window size',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PresetButton extends StatelessWidget {
  const _PresetButton({
    required this.label,
    required this.description,
    required this.onTap,
  });

  final String label;
  final String description;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label),
          const SizedBox(height: 4),
          Text(
            description,
            style: Theme.of(context).textTheme.labelSmall,
          ),
        ],
      ),
    );
  }
}

class _TipWidget extends StatelessWidget {
  const _TipWidget({
    required this.icon,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: Colors.cyan),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Theme.of(context).textTheme.labelMedium),
              Text(
                description,
                style: Theme.of(context).textTheme.labelSmall,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
