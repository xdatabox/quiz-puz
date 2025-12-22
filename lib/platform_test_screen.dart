import 'package:flutter/material.dart';
import 'utils/platform_utils.dart';
import 'services/notification_service.dart';

class PlatformTestScreen extends StatefulWidget {
  const PlatformTestScreen({Key? key}) : super(key: key);

  @override
  State<PlatformTestScreen> createState() => _PlatformTestScreenState();
}

class _PlatformTestScreenState extends State<PlatformTestScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Platform Test ${PlatformUtils.platformEmoji}'),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildPlatformInfo(),
            const SizedBox(height: 24),
            _buildFeatureSupport(),
            const SizedBox(height: 24),
            _buildTestButtons(),
          ],
        ),
      ),
    );
  }

  Widget _buildPlatformInfo() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Platform Information',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 16),
            _buildInfoRow('Platform', '${PlatformUtils.platformName} ${PlatformUtils.platformEmoji}'),
            _buildInfoRow('Type', PlatformUtils.isMobile ? 'Mobile' : PlatformUtils.isDesktop ? 'Desktop' : 'Web'),
            _buildInfoRow('Mobile Features', PlatformUtils.isMobile ? 'Available' : 'Limited'),
            _buildInfoRow('Desktop Features', PlatformUtils.isDesktop ? 'Available' : 'N/A'),
          ],
        ),
      ),
    );
  }

  Widget _buildFeatureSupport() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Feature Support',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 16),
            ...PlatformUtils.featureSupport.entries.map(
              (entry) => _buildFeatureRow(entry.key, entry.value),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTestButtons() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Test Features',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _testNotifications,
                icon: const Icon(Icons.notifications),
                label: const Text('Test Notifications'),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _showPlatformDialog,
                icon: const Icon(Icons.info),
                label: const Text('Show Debug Info'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          SizedBox(
            width: 120,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  Widget _buildFeatureRow(String feature, bool supported) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          SizedBox(
            width: 150,
            child: Text(
              feature.replaceAll('_', ' ').toUpperCase(),
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
          Icon(
            supported ? Icons.check_circle : Icons.cancel,
            color: supported ? Colors.green : Colors.red,
            size: 20,
          ),
          const SizedBox(width: 8),
          Text(
            supported ? 'Supported' : 'Not Supported',
            style: TextStyle(
              color: supported ? Colors.green : Colors.red,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  void _testNotifications() async {
    if (NotificationService().isSupported) {
      await NotificationService().showNotification(
        id: 1,
        title: 'Test Notification',
        body: 'This is a test notification from ${PlatformUtils.platformName} ${PlatformUtils.platformEmoji}',
      );
      
      if (!mounted) return;
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Notification sent for ${PlatformUtils.platformName}!'),
          backgroundColor: Colors.green,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Notifications not supported on this platform'),
          backgroundColor: Colors.orange,
        ),
      );
    }
  }

  void _showPlatformDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Platform Debug Info'),
        content: SingleChildScrollView(
          child: Text(
            PlatformUtils.debugInfo.entries
                .map((e) => '${e.key}: ${e.value}')
                .join('\n'),
            style: const TextStyle(fontFamily: 'monospace'),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}