import 'package:app_carefacility/database/database_helper.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class GraphScreen extends StatefulWidget {
  const GraphScreen({super.key});

  @override
  State<GraphScreen> createState() => _GraphScreenState();
}

class _GraphScreenState extends State<GraphScreen> {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  late Future<Map<String, dynamic>> _statsFuture;

  @override
  void initState() {
    super.initState();
    _fetchStats();
  }

  void _fetchStats() {
    setState(() {
      // Panggil metode API yang baru
      _statsFuture = _dbHelper.reportService.getDashboardStats();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Statistik Laporan')),
      body: RefreshIndicator(
        onRefresh: () async => _fetchStats(),
        child: FutureBuilder<Map<String, dynamic>>(
          future: _statsFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return Center(child: Text('Error: ${snapshot.error}'));
            }
            final statsData = snapshot.data;
            if (statsData == null || statsData.isEmpty) {
              return const Center(child: Text('Tidak ada data statistik.'));
            }

            // Ekstrak data dari respons API yang terstruktur
            final kpiData = statsData['kpi'] as Map<String, dynamic>;
            final dailyData = statsData['reports_by_day'] as Map<String, dynamic>;
            final locationData = statsData['reports_by_location'] as Map<String, dynamic>;

            return ListView(
              padding: const EdgeInsets.all(16.0),
              children: [
                _buildKpiSection(kpiData),
                const SizedBox(height: 24),
                _buildBarChartSection(context, dailyData),
                const SizedBox(height: 24),
                _buildPieChartSection(context, locationData),
              ],
            );
          },
        ),
      ),
    );
  }

  // --- WIDGET HELPER UNTUK SETIAP BAGIAN ---

  Widget _buildKpiSection(Map<String, dynamic> kpiData) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Ringkasan', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: _StatCard(title: 'Total Laporan', value: kpiData['total_reports'].toString(), icon: Icons.assignment, color: Colors.blue)),
            const SizedBox(width: 16),
            Expanded(child: _StatCard(title: 'Pending', value: kpiData['pending_reports'].toString(), icon: Icons.hourglass_top, color: Colors.orange)),
          ],
        ),
      ],
    );
  }

  Widget _buildBarChartSection(BuildContext context, Map<String, dynamic> dailyData) {
    // Siapkan data untuk 7 hari, isi 0 jika tidak ada laporan
    final List<BarChartGroupData> barGroups = [];
    for (int i = 6; i >= 0; i--) {
      final date = DateTime.now().subtract(Duration(days: i));
      final dateString = DateFormat('yyyy-MM-dd').format(date);
      final count = dailyData[dateString] ?? 0;
      barGroups.add(
          BarChartGroupData(
            x: 6-i, // 0 = 6 hari lalu, 6 = hari ini
            barRods: [BarChartRodData(toY: count.toDouble(), color: Theme.of(context).primaryColor, width: 16)],
          )
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Laporan per Minggu Ini', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        SizedBox(
          height: 200,
          child: BarChart(
              BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  barGroups: barGroups,
                  titlesData: FlTitlesData(
                      leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            getTitlesWidget: (value, meta) {
                              final day = DateTime.now().subtract(Duration(days: 6 - value.toInt()));
                              return Text(DateFormat('E').format(day)); // 'E' untuk nama hari (Sen, Sel, ...)
                            },
                            reservedSize: 24,
                          )
                      )
                  )
              )
          ),
        ),
      ],
    );
  }

  Widget _buildPieChartSection(BuildContext context, Map<String, dynamic> locationData) {
    final List<PieChartSectionData> sections = [];
    int i = 0;
    final List<Color> colors = [Colors.white, Colors.red, Colors.green, Colors.amber, Colors.cyan];

    if (locationData.isEmpty) return const SizedBox.shrink();

    locationData.forEach((key, value) {
      final color = colors[i % colors.length];
      sections.add(
        PieChartSectionData(
          color: color,
          value: value.toDouble(),
          title: '$value',
          radius: 80,
          titleStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
        ),
      );
      i++;
    });

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Laporan per Lokasi', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        SizedBox(
          height: 200,
          child: PieChart(
            PieChartData(
              sections: sections,
              borderData: FlBorderData(show: false),
              sectionsSpace: 2,
              centerSpaceRadius: 40,
            ),
          ),
        ),
        const SizedBox(height: 16),
        // Legenda untuk Pie Chart
        Wrap(
          spacing: 16.0,
          children: locationData.keys.map((key) {
            final color = colors[locationData.keys.toList().indexOf(key) % colors.length];
            return _Indicator(color: color, text: key);
          }).toList(),
        )
      ],
    );
  }
}

// Widget untuk menampilkan kartu statistik KPI
class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({required this.title, required this.value, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 32, color: color),
            const SizedBox(height: 12),
            Text(value, style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold)),
            Text(title, style: Theme.of(context).textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }
}

// Widget untuk legenda pie chart
class _Indicator extends StatelessWidget {
  const _Indicator({required this.color, required this.text});
  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(width: 16, height: 16, color: color),
        const SizedBox(width: 8),
        Text(text)
      ],
    );
  }
}
