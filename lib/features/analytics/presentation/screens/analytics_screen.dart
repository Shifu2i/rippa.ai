import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../domain/entities/delivery_analytics.dart';
import '../widgets/pitchmap_view.dart';
import '../widgets/trajectory_view.dart';
import '../widgets/analytics_summary_card.dart';
import '../../../app/theme.dart';
import '../../session/presentation/widgets/live_delivery_card.dart';

class AnalyticsScreen extends ConsumerStatefulWidget {
  final String sessionId;
  const AnalyticsScreen({super.key, required this.sessionId});

  @override
  ConsumerState<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends ConsumerState<AnalyticsScreen> with TickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Mocking for preview
    final mockAnalytics = List.generate(6, (i) => DeliveryAnalytics(
      deliveryId: 'd$i',
      speedMph: 132.0 + i,
      landingPoint: Point2D(x: (i % 3 - 1) * 0.5, y: 15.0 + i),
      trajectory: [],
      line: 'Stumps',
      length: i % 2 == 0 ? 'Good Length' : 'Yorker',
      deviationSeam: 0.2,
      deviationSwing: 2.4,
    ));

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => context.pop(),
        ),
        title: const Text('Monochrome Session Analytics', style: TextStyle(fontSize: 14)),
        actions: [
          IconButton(
            icon: const Icon(Icons.share_outlined, color: Colors.white),
            onPressed: () {},
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          children: [
            // Summary Stats
            const Row(
              children: [
                Expanded(child: AnalyticsSummaryCard(label: 'Avg Speed', value: '132', unit: 'km/h')),
                SizedBox(width: 12),
                Expanded(child: AnalyticsSummaryCard(label: 'Max Speed', value: '144', unit: 'km/h')),
                SizedBox(width: 12),
                Expanded(child: AnalyticsSummaryCard(label: 'Total Swing', value: '2.4', unit: '°')),
              ],
            ),
            const SizedBox(height: 24),

            // Visualization Tabs
            TabBar(
              controller: _tabController,
              indicatorColor: Colors.white,
              labelColor: Colors.white,
              unselectedLabelColor: Colors.white24,
              indicatorSize: TabBarIndicatorSize.label,
              labelStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
              tabs: const [
                Tab(text: 'Pitch Map'),
                Tab(text: '3D Trajectory'),
                Tab(text: 'Heatmap'),
              ],
            ),
            const SizedBox(height: 16),
            
            // Tab Content (Fixed Height for preview)
            SizedBox(
              height: 420,
              child: TabBarView(
                controller: _tabController,
                children: [
                  PitchmapView(deliveries: mockAnalytics),
                  TrajectoryView(analytics: mockAnalytics.first),
                  const Center(child: Text('Heatmap Visualization')),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // Recent Deliveries Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Recent Deliveries',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppTheme.surfaceSecondaryDark,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Text('24 TOTAL', style: TextStyle(color: Colors.white38, fontSize: 10, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Delivery List
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: 3,
              itemBuilder: (context, index) {
                return LiveDeliveryCard(
                  index: 23 - index,
                  analytics: mockAnalytics[index],
                );
              },
            ),

            const SizedBox(height: 24),

            // Start New Session Button
            ElevatedButton(
              onPressed: () => context.goNamed('calibration'),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.add_circle_outline, size: 18),
                  SizedBox(width: 8),
                  Text('START NEW SESSION'),
                ],
              ),
            ),
            const SizedBox(height: 48),
          ],
        ),
      ),
      // Navigation Bar (Simulated)
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: Colors.black,
        selectedItemColor: Colors.white,
        unselectedItemColor: Colors.white24,
        type: BottomNavigationBarType.fixed,
        currentIndex: 1,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_outlined), label: 'HOME'),
          BottomNavigationBarItem(icon: Icon(Icons.analytics_outlined), label: 'ANALYTICS'),
          BottomNavigationBarItem(icon: Icon(Icons.videocam_outlined), label: 'LIVE'),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: 'PROFILE'),
        ],
      ),
    );
  }
}
