// import 'package:fl_chart/fl_chart.dart';
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:patriata/controllers/graphController/graph_controller.dart';
//
//
// class TokenProgressChart extends StatelessWidget {
//   final GraphController graphController = Get.put(GraphController());
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text(
//           'Token Progress Chart',
//           style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
//         ),
//         centerTitle: true,
//         backgroundColor: Colors.green,
//       ),
//       body: Padding(
//         padding: const EdgeInsets.all(16.0),
//         child: Column(
//           children: [
//             Obx(() => Text(
//               'Total Tokens: ${graphController.totalTokens}',
//               style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//             )),
//             Obx(() => Text(
//               'Checked Tokens: ${graphController.checkedPatients}',
//               style: TextStyle(fontSize: 16, color: Colors.blue),
//             )),
//             Obx(() => Text(
//               'Unchecked Tokens: ${graphController.uncheckedPatients}',
//               style: TextStyle(fontSize: 16, color: Colors.red),
//             )),
//             Obx(() => Text(
//               'Average Time per Patient: ${graphController.averageTimePerPatient.toStringAsFixed(2)} minutes',
//               style: TextStyle(fontSize: 16, color: Colors.black),
//             )),
//             Obx(() => Text(
//               'Estimated Completion Time: ${graphController.estimatedCompletionTime.toStringAsFixed(2)} hours',
//               style: TextStyle(fontSize: 16, fontStyle: FontStyle.italic, color: Colors.black54),
//             )),
//             SizedBox(height: 16),
//             Expanded(
//               child: Obx(() {
//                 if (graphController.targetLinePoints.isEmpty || graphController.progressLinePoints.isEmpty) {
//                   return Center(child: Text("Loading data..."));
//                 }
//
//                 return LineChart(
//                   LineChartData(
//                     minX: 0,
//                     maxX: 12,
//                     minY: 0,
//                     maxY: graphController.totalTokens.toDouble(),
//                     titlesData: FlTitlesData(
//                       bottomTitles: AxisTitles(
//                         sideTitles: SideTitles(
//                           showTitles: true,
//                           interval: 1,
//                           getTitlesWidget: (value, _) {
//                             return Text('${value.toInt()}h', style: TextStyle(fontSize: 10));
//                           },
//                         ),
//                       ),
//                       leftTitles: AxisTitles(
//                         sideTitles: SideTitles(
//                           showTitles: true,
//                           interval: (graphController.totalTokens / 6) == 0
//                               ? 1
//                               : (graphController.totalTokens / 6),
//                           getTitlesWidget: (value, _) {
//                             return Text('${value.toInt()}', style: TextStyle(fontSize: 10));
//                           },
//                         ),
//                       ),
//                     ),
//                     lineBarsData: [
//                       LineChartBarData(
//                         spots: List.generate(
//                           12,
//                               (index) => FlSpot(
//                             index.toDouble(),
//                             index < graphController.targetLinePoints.length
//                                 ? graphController.targetLinePoints[index]
//                                 : 0,
//                           ),
//                         ),
//                         isCurved: true,
//                         color: Colors.grey,
//                         dotData: FlDotData(show: false),
//                         belowBarData: BarAreaData(
//                           show: true,
//                           color: Colors.grey.withOpacity(0.2),
//                         ),
//                       ),
//                       LineChartBarData(
//                         spots: List.generate(
//                           graphController.progressLinePoints.length,
//                               (index) => FlSpot(
//                             index.toDouble(),
//                             index < graphController.progressLinePoints.length
//                                 ? graphController.progressLinePoints[index]
//                                 : 0,
//                           ),
//                         ),
//                         isCurved: true,
//                         color: Colors.blue,
//                         barWidth: 3,
//                         dotData: FlDotData(show: true),
//                         belowBarData: BarAreaData(
//                           show: true,
//                           color: Colors.blue.withOpacity(0.3),
//                         ),
//                       ),
//                     ],
//                     gridData: FlGridData(
//                       show: true,
//                       horizontalInterval:
//                       (graphController.totalTokens / 6) == 0 ? 1 : (graphController.totalTokens / 6),
//                       drawVerticalLine: true,
//                       getDrawingHorizontalLine: (value) {
//                         return FlLine(
//                           color: Colors.grey.withOpacity(0.3),
//                           strokeWidth: 1,
//                         );
//                       },
//                       verticalInterval: 1,
//                       getDrawingVerticalLine: (value) {
//                         return FlLine(
//                           color: Colors.grey.withOpacity(0.3),
//                           strokeWidth: 1,
//                         );
//                       },
//                     ),
//                     borderData: FlBorderData(
//                       show: true,
//                       border: Border.all(color: Colors.black26),
//                     ),
//                   ),
//                 );
//               }),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:patriata/controllers/graphController/graph_controller.dart';

class TokenProgressChart extends StatelessWidget {
  final GraphController graphController = Get.put(GraphController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Token Progress Chart',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
        backgroundColor: Colors.green,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Obx(() => Text(
              'Total Tokens: ${graphController.totalTokens}',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            )),
            Obx(() => Text(
              'Checked Tokens: ${graphController.checkedPatients}',
              style: TextStyle(fontSize: 16, color: Colors.blue),
            )),
            Obx(() => Text(
              'Unchecked Tokens: ${graphController.uncheckedPatients}',
              style: TextStyle(fontSize: 16, color: Colors.red),
            )),
            Obx(() => Text(
              'Average Time per Patient: ${graphController.averageTimePerPatient.toStringAsFixed(2)} minutes',
              style: TextStyle(fontSize: 16, color: Colors.black),
            )),
            Obx(() => Text(
              'Estimated Completion Time: ${graphController.estimatedCompletionTime.toStringAsFixed(2)} hours',
              style: TextStyle(fontSize: 16, fontStyle: FontStyle.italic, color: Colors.black54),
            )),
            SizedBox(height: 16),
            Expanded(
              child: Obx(() {
                if (graphController.targetLinePoints.isEmpty || graphController.progressLinePoints.isEmpty) {
                  return Center(child: Text("Loading data..."));
                }

                return LineChart(
                  LineChartData(
                    minX: 0,
                    maxX: 12,
                    minY: 0,
                    maxY: graphController.totalTokens.toDouble(),
                    titlesData: FlTitlesData(
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          interval: 1,
                          getTitlesWidget: (value, _) {
                            return Text('${value.toInt()}h', style: TextStyle(fontSize: 10));
                          },
                        ),
                      ),
                      leftTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          interval: (graphController.totalTokens / 6) == 0
                              ? 1
                              : (graphController.totalTokens / 6),
                          getTitlesWidget: (value, _) {
                            return Text('${value.toInt()}', style: TextStyle(fontSize: 10));
                          },
                        ),
                      ),
                    ),
                    lineBarsData: [
                      LineChartBarData(
                        spots: List.generate(
                          12,
                              (index) => FlSpot(
                            index.toDouble(),
                            index < graphController.targetLinePoints.length
                                ? graphController.targetLinePoints[index]
                                : 0,
                          ),
                        ),
                        isCurved: true,
                        color: Colors.grey, // Target line color
                        dotData: FlDotData(show: false),
                        belowBarData: BarAreaData(
                          show: true,
                          color: Colors.grey.withOpacity(0.2),
                        ),
                      ),
                      LineChartBarData(
                        spots: List.generate(
                          graphController.progressLinePoints.length,
                              (index) => FlSpot(
                            index.toDouble(),
                            index < graphController.progressLinePoints.length
                                ? graphController.progressLinePoints[index]
                                : 0,
                          ),
                        ),
                        isCurved: true,
                        color: Colors.blue, // Progress line color
                        barWidth: 3,
                        dotData: FlDotData(show: true),
                        belowBarData: BarAreaData(
                          show: true,
                          color: Colors.blue.withOpacity(0.3),
                        ),
                      ),
                    ],
                    gridData: FlGridData(
                      show: true,
                      horizontalInterval:
                      (graphController.totalTokens / 6) == 0 ? 1 : (graphController.totalTokens / 6),
                      drawVerticalLine: true,
                      getDrawingHorizontalLine: (value) {
                        return FlLine(
                          color: Colors.grey.withOpacity(0.3),
                          strokeWidth: 1,
                        );
                      },
                      verticalInterval: 1,
                      getDrawingVerticalLine: (value) {
                        return FlLine(
                          color: Colors.grey.withOpacity(0.3),
                          strokeWidth: 1,
                        );
                      },
                    ),
                    borderData: FlBorderData(
                      show: true,
                      border: Border.all(color: Colors.black26),
                    ),
                  ),
                );
              }),
            ),
            SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                LegendItem(color: Colors.grey, text: "Target Line"), // Target color legend
                SizedBox(width: 10),
                LegendItem(color: Colors.blue, text: "Progress Line"), // Progress color legend
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class LegendItem extends StatelessWidget {
  final Color color;
  final String text;

  LegendItem({required this.color, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color,
          ),
        ),
        SizedBox(width: 4),
        Text(text, style: TextStyle(fontSize: 12)),
      ],
    );
  }
}
