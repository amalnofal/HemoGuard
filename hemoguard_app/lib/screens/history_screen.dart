import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:device_info_plus/device_info_plus.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  Future<String> _getDeviceId() async {
    DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();
    if (Platform.isAndroid) return (await deviceInfo.androidInfo).id;
    return (await deviceInfo.iosInfo).identifierForVendor ?? "unknown";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("لوحة المتابعة الذكية"),
        centerTitle: true,
        backgroundColor: Colors.red.shade700,
        foregroundColor: Colors.white,
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white.withValues(alpha: 0.6),
          tabs: const [
            Tab(text: "الملخص", icon: Icon(Icons.dashboard)),
            Tab(text: "HGB", icon: Icon(Icons.bloodtype)),
            Tab(text: "MCV", icon: Icon(Icons.analytics)),
            Tab(text: "MCH", icon: Icon(Icons.science)),
          ],
        ),
      ),
      body: FutureBuilder<String>(
        future: _getDeviceId(),
        builder: (context, idSnapshot) {
          if (!idSnapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          return StreamBuilder<DocumentSnapshot>(
            stream: FirebaseFirestore.instance
                .collection('users')
                .doc(idSnapshot.data)
                .snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              if (!snapshot.hasData || !snapshot.data!.exists) {
                return const Center(child: Text("لا توجد تحاليل مسجلة"));
              }

              final data = snapshot.data!.data() as Map<String, dynamic>;
              final List<dynamic> allTests = data['all_tests'] ?? [];

              if (allTests.isEmpty) {
                return const Center(child: Text("قائمة التحاليل فارغة"));
              }

              return TabBarView(
                controller: _tabController,
                children: [
                  _buildSummaryTab(allTests),
                  _buildChartTab(
                    allTests,
                    'hgb',
                    "الهيموجلوبين",
                    Colors.red,
                    20,
                    true,
                  ),
                  _buildChartTab(
                    allTests,
                    'mcv',
                    "حجم الكريات",
                    Colors.blue,
                    120,
                    false,
                  ),
                  _buildChartTab(
                    allTests,
                    'mch',
                    "هيموجلوبين الكرية",
                    Colors.green,
                    40,
                    false,
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildSummaryTab(List<dynamic> tests) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          "مؤشر الحالة العامة (مستوى الخطورة):",
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),

        SizedBox(
          height: 220,
          child: Padding(
            padding: const EdgeInsets.only(right: 25, left: 10, top: 10),
            child: LineChart(
              LineChartData(
                minY: 0.5,
                maxY: 4.5,
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  getDrawingHorizontalLine: (value) => FlLine(
                    color: Colors.grey.withValues(alpha: 0.2),
                    strokeWidth: 1,
                    dashArray: [5, 5],
                  ),
                  checkToShowHorizontalLine: (value) =>
                      value == 1 || value == 2 || value == 3 || value == 4,
                ),
                titlesData: FlTitlesData(
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 65,
                      interval: 1,
                      getTitlesWidget: (value, meta) {
                        String text = '';
                        if (value == 1) {
                          text = "منخفض";
                        } else if (value == 2) {
                          text = "متوسط";
                        } else if (value == 3) {
                          text = "مرتفع";
                        } else if (value == 4) {
                          text = "حرج جداً";
                        }

                        return SideTitleWidget(
                          meta: meta,
                          space: 10,
                          child: Text(
                            text,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  bottomTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                ),
                borderData: FlBorderData(show: false),
                lineBarsData: [
                  LineChartBarData(
                    spots: tests.asMap().entries.map((e) {
                      double val;
                      String risk = e.value['risk_level'] ?? 'Low Risk';

                      if (risk == 'Critical Risk') {
                        val = 4;
                      } else if (risk == 'High Risk') {
                        val = 3;
                      } else if (risk == 'Moderate Risk') {
                        val = 2;
                      } else {
                        val = 1; // Low Risk
                      }
                      return FlSpot(e.key.toDouble(), val);
                    }).toList(),
                    isCurved: true,
                    color: Colors.red.shade700,
                    barWidth: 4,
                    dotData: FlDotData(
                      show: true,
                      getDotPainter: (spot, percent, barData, index) {
                        Color dotColor;
                        if (spot.y == 4) {
                          dotColor = Colors.purple.shade900;
                        } else if (spot.y == 3) {
                          dotColor = Colors.red;
                        } else if (spot.y == 2) {
                          dotColor = Colors.orange;
                        } else {
                          dotColor = Colors.green;
                        }

                        return FlDotCirclePainter(
                          radius: 6,
                          color: dotColor,
                          strokeWidth: 2,
                          strokeColor: Colors.white,
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const Divider(height: 40),

        const Text(
          "سجل التحاليل الأخير:",
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        ...tests.reversed.map(
          (test) => Card(
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: test['risk_level'] == 'High Risk'
                    ? Colors.red
                    : Colors.green,
                child: const Icon(Icons.history, color: Colors.white, size: 18),
              ),
              title: Text(test['diagnosis']),
              subtitle: Text(test['timestamp'].toString().split('T')[0]),
              trailing: Text(
                "HGB: ${test['hgb']}",
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        _buildStatCard("إجمالي التحاليل", tests.length.toString(), Colors.blue),
      ],
    );
  }

  Widget _buildChartTab(
    List<dynamic> tests,
    String key,
    String title,
    Color color,
    double max,
    bool isHgb,
  ) {
    double normalMin = isHgb ? 12.0 : (key == 'mcv' ? 80.0 : 27.0);
    double normalMax = isHgb ? 18.0 : (key == 'mcv' ? 100.0 : 33.0);

    return Column(
      children: [
        const SizedBox(height: 20),
        Text(
          "منحنى $title",
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const SizedBox(height: 20),
        SizedBox(
          height: 280,
          child: Padding(
            padding: const EdgeInsets.only(right: 20, left: 10),
            child: LineChart(
              LineChartData(
                minY: 0,
                maxY: max,
                rangeAnnotations: RangeAnnotations(
                  horizontalRangeAnnotations: [
                    HorizontalRangeAnnotation(
                      y1: normalMin,
                      y2: normalMax,
                      color: Colors.green.withValues(alpha: 0.15),
                    ),
                  ],
                ),
                // تظبيط شكل شبكة الرسم البياني (إخفاء المربعات)
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  getDrawingHorizontalLine: (value) => FlLine(
                    color: Colors.grey.withValues(alpha: 0.2),
                    strokeWidth: 1,
                    dashArray: [5, 5],
                  ),
                ),
                extraLinesData: ExtraLinesData(
                  horizontalLines: [
                    HorizontalLine(
                      y: normalMin,
                      color: Colors.green.withValues(alpha: 0.3),
                      strokeWidth: 1,
                      dashArray: [5, 5],
                    ),
                    HorizontalLine(
                      y: normalMax,
                      color: Colors.green.withValues(alpha: 0.3),
                      strokeWidth: 1,
                      dashArray: [5, 5],
                    ),
                  ],
                ),
                // إضافة العناوين والمحاور (التواريخ بدل الأرقام)
                titlesData: FlTitlesData(
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 30,
                      interval: 1,
                      getTitlesWidget: (value, meta) {
                        int index = value.toInt();

                        if (index >= 0 && index < tests.length) {
                          try {
                            String fullDate = tests[index]['timestamp']
                                .toString();
                            DateTime date = DateTime.parse(fullDate);
                            String shortDate = "${date.day}/${date.month}";

                            return SideTitleWidget(
                              meta: meta,
                              space: 8,
                              child: Text(
                                shortDate,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.grey,
                                ),
                              ),
                            );
                          } catch (e) {
                            return const SizedBox.shrink();
                          }
                        }
                        return const SizedBox.shrink();
                      },
                    ),
                  ),
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                ),
                lineBarsData: [
                  LineChartBarData(
                    spots: tests
                        .asMap()
                        .entries
                        .map(
                          (e) => FlSpot(
                            e.key.toDouble(),
                            (e.value[key] as num).toDouble(),
                          ),
                        )
                        .toList(),
                    isCurved: true,
                    color: color,
                    barWidth: 4,
                    dotData: FlDotData(
                      show: true,

                      getDotPainter: (spot, percent, barData, index) =>
                          FlDotCirclePainter(
                            radius: 4,
                            color: (spot.y >= normalMin && spot.y <= normalMax)
                                ? Colors.green
                                : Colors.red,
                            strokeWidth: 2,
                            strokeColor: Colors.white,
                          ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        // شرح بسيط لليوزر
        Padding(
          padding: const EdgeInsets.all(20),
          child: Text(
            "المنطقة الخضراء تمثل المدى الطبيعي لهذا العنصر ($normalMin - $normalMax)",
            style: const TextStyle(
              fontSize: 16,
              color: Colors.grey,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard(String title, String value, Color color) {
    return Card(
      elevation: 4,
      child: ListTile(
        title: Text(title),
        trailing: Text(
          value,
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.bold,
            fontSize: 24,
          ),
        ),
      ),
    );
  }
}
