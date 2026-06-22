import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

import '../services/api_service.dart';

class NDVIHistoryScreen
    extends StatefulWidget {

  final String farmerId;

  const NDVIHistoryScreen({
    super.key,
    required this.farmerId,
  });

  @override
  State<NDVIHistoryScreen>
      createState() =>
          _NDVIHistoryScreenState();
}

class _NDVIHistoryScreenState
    extends State<NDVIHistoryScreen> {

  List<dynamic> history = [];

  String trendStatus = "";
  String trendMessage = "";

  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadHistory();
  }

  Future<void> loadHistory() async {

    try {

      final data =
          await ApiService
              .getNdviHistory(
        widget.farmerId,
      );

      setState(() {

        history =
            data["history"];

        trendStatus =
            data["trendStatus"];

        trendMessage =
            data["trendMessage"];

        loading = false;
      });

    } catch (e) {

      setState(() {
        loading = false;
      });

    }
  }

  @override
  Widget build(
      BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        title: const Text(
          "NDVI Trend",
        ),
      ),

      body: loading

          ? const Center(
              child:
                  CircularProgressIndicator(),
            )

          : SingleChildScrollView(

              padding:
                  const EdgeInsets.all(
                20,
              ),

              child: Column(

                children: [

                  const Text(
                    "Vegetation Trend",
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight:
                          FontWeight.bold,
                    ),
                  ),

                  const SizedBox(
                    height: 20,
                  ),

                  Card(
                    child: ListTile(
                      title: const Text(
                        "📈 Trend Status",
                      ),
                      subtitle: Text(
                        trendStatus,
                      ),
                    ),
                  ),

                  Card(
                    child: ListTile(
                      title: const Text(
                        "🧠 Analysis",
                      ),
                      subtitle: Text(
                        trendMessage,
                      ),
                    ),
                  ),

                  const SizedBox(
                    height: 20,
                  ),

                  SizedBox(

                    height: 300,

                    child: LineChart(

                      LineChartData(

                        minY: 0,
                        maxY: 1,

                        lineBarsData: [

                          LineChartBarData(

                            spots:

                                history
                                    .asMap()
                                    .entries
                                    .map(
                              (e) {

                                return FlSpot(

                                  e.key.toDouble(),

                                  (e.value["ndvi"]
                                          as num)
                                      .toDouble(),
                                );
                              },
                            ).toList(),

                            isCurved: true,

                            dotData:
                                const FlDotData(
                              show: true,
                            ),
                          ),
                        ],

                        titlesData:
                            FlTitlesData(

                          bottomTitles:
                              AxisTitles(

                            sideTitles:
                                SideTitles(

                              showTitles:
                                  true,

                              getTitlesWidget:
                                  (
                                value,
                                meta,
                              ) {

                                final i =
                                    value
                                        .toInt();

                                if (
                                    i < 0 ||
                                    i >=
                                        history
                                            .length) {
                                  return const SizedBox();
                                }

                                return Text(
                                  history[i]
                                      ["month"],
                                );
                              },
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}