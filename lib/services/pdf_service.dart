import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class PdfService {

  static Future<void> generateFarmReport(
    Map<String, dynamic> advisory,
  ) async {

    final pdf = pw.Document();

    pdf.addPage(

      pw.MultiPage(

        build: (context) => [

          pw.Header(
            level: 0,
            child: pw.Text(
              "AgriVision Farm Report",
            ),
          ),

          pw.Text(
            "Farmer: ${advisory["farmer"]["name"]}",
          ),

          pw.Text(
            "Location: ${advisory["farmer"]["location"]}",
          ),

          pw.Text(
            "Crop: ${advisory["farmer"]["crop"]}",
          ),

          pw.Text(
            "Farm Size: ${advisory["farmer"]["farm_size"]} acres",
          ),

          pw.Divider(),

          pw.Text(
            "NDVI: ${advisory["gis"]["ndvi"]}",
          ),

          pw.Text(
            "Health Score: ${advisory["healthScore"]}",
          ),

          pw.Text(
            "Trend: ${advisory["trend"]}",
          ),

          pw.Text(
            "Predicted Yield: ${advisory["predictedYield"]}",
          ),

          pw.Text(
            "Disease Risk: ${advisory["diseaseRisk"]}",
          ),

          pw.Text(
            "Possible Disease: ${advisory["possibleDisease"]}",
          ),

          pw.Divider(),

          pw.Text(
            "AI Status",
          ),

          pw.Text(
            advisory["aiStatus"] ?? "",
          ),

          pw.SizedBox(
            height: 10,
          ),

          pw.Text(
            "AI Risk",
          ),

          pw.Text(
            advisory["aiRisk"] ?? "",
          ),

          pw.SizedBox(
            height: 10,
          ),

          pw.Text(
            "Recommended Actions",
          ),

          ...(advisory["aiActions"] as List)
              .map(
                (e) => pw.Bullet(
                  text: e.toString(),
                ),
              ),
        ],
      ),
    );

    await Printing.layoutPdf(
      onLayout: (format) async =>
          pdf.save(),
    );
  }
}