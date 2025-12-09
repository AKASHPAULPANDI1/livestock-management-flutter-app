import 'package:flutter/material.dart';
import 'dart:typed_data';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';
import 'package:flutter/services.dart' show rootBundle;

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Malvi Cattle Breed Standards from PDF
    final Map<String, dynamic> breedStandards = {
      'breed': 'Malvi',
      'origin': 'Malwa region, Madhya Pradesh',
      'utility': 'Work - Draught and Transport',
      'male_height': 134.0,
      'female_height': 120.0,
      'male_body_length': 132.0,
      'female_body_length': 118.0,
      'male_heart_girth': 175.0,
      'female_heart_girth': 152.0,
      'male_weight': 499.0,
      'female_weight': 340.0,
      'color': 'White or white greyish (darker in males)',
      'horns': 'Curved, lyre-shaped, 20-25 cm',
    };

    // Analysis Results (mock data from current analysis)
    final Map<String, dynamic> analysisResults = {
      'animal_id': 'CATTLE-2024',
      'rear_score': 78,
      'side_score': 81,
      'top_score': 84,
      'overall_score': 81,
      'date': '9/15/2025',
      'measured_height': 132.0,
      'measured_body_length': 130.0,
      'measured_heart_girth': 172.0,
    };

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF1B5E6F),
        title: const Text('Classification Reports'),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'Download PDF',
            icon: const Icon(Icons.picture_as_pdf),
            onPressed: () =>
                _exportPdf(context, breedStandards, analysisResults),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Animal Photo Placeholder
            Container(
              width: double.infinity,
              height: 250,
              margin: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFF3F6F8),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE2E8F0), width: 2),
              ),
              child: const Center(
                child: Icon(
                  Icons.image_not_supported,
                  size: 80,
                  color: Color(0xFFCBD5E1),
                ),
              ),
            ),

            // Report Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Animal ID: ${analysisResults['animal_id']}',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1B5E6F),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Breed: ${breedStandards['breed']} Cattle',
                    style: const TextStyle(
                      fontSize: 14,
                      color: Color(0xFF64748B),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Overall Score: ${analysisResults['overall_score']}/100',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1B5E6F),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Analysis Results Summary
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Analysis Results',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1B5E6F),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildComparisonRow(
                      'Rear View', analysisResults['rear_score'], 78),
                  _buildComparisonRow(
                      'Side View', analysisResults['side_score'], 81),
                  _buildComparisonRow(
                      'Top View', analysisResults['top_score'], 84),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Breed Standards vs Measurements
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Breed Standards Comparison',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1B5E6F),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildMetricCard(
                    'Height',
                    '${analysisResults['measured_height']} cm',
                    '134 cm (Male) / 120 cm (Female)',
                  ),
                  _buildMetricCard(
                    'Body Length',
                    '${analysisResults['measured_body_length']} cm',
                    '132 cm (Male) / 118 cm (Female)',
                  ),
                  _buildMetricCard(
                    'Heart Girth',
                    '${analysisResults['measured_heart_girth']} cm',
                    '175 cm (Male) / 152 cm (Female)',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Breed Information
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Breed Information',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1B5E6F),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildInfoCard('Origin', breedStandards['origin']),
                  _buildInfoCard('Utility', breedStandards['utility']),
                  _buildInfoCard('Color', breedStandards['color']),
                  _buildInfoCard('Horns', breedStandards['horns']),
                ],
              ),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  static Future<void> _exportPdf(
      BuildContext context,
      Map<String, dynamic> breedStandards,
      Map<String, dynamic> analysisResults) async {
    // Prepare multiple reports (in a real app this would come from your data source)
    final List<Map<String, dynamic>> reports = [
      analysisResults,
      {
        'animal_id': 'CATTLE-2025',
        'front_score': 78,
        'rear_score': 80,
        'side_score': 75,
        'udder_score': 70,
        'top_score': 79,
        'overall_score': 76,
        'date': '10/02/2025',
        'measured_height': 128.0,
        'measured_body_length': 126.0,
        'measured_heart_girth': 168.0,
      }
    ];

    // Selection state inside the dialog
    List<bool> selected = List<bool>.filled(reports.length, true);

    final scaffold = ScaffoldMessenger.of(context);
    final choice = await showDialog<String?>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(builder: (context, setState) {
          return AlertDialog(
            title: const Text('Export Reports to PDF'),
            content: SizedBox(
              width: double.maxFinite,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Select reports to include and choose an action.'),
                  const SizedBox(height: 12),
                  Flexible(
                    child: ListView.builder(
                      shrinkWrap: true,
                      itemCount: reports.length,
                      itemBuilder: (context, index) {
                        final r = reports[index];
                        return CheckboxListTile(
                          title: Text('${r['animal_id']} — ${r['date'] ?? ''}'),
                          value: selected[index],
                          onChanged: (v) =>
                              setState(() => selected[index] = v ?? false),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(null),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop('preview'),
                child: const Text('Preview'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.of(dialogContext).pop('share'),
                child: const Text('Share/Download'),
              ),
            ],
          );
        });
      },
    );

    // Determine which reports were selected
    final List<Map<String, dynamic>> selectedReports = [];
    for (int i = 0; i < reports.length; i++) {
      if (selected[i]) selectedReports.add(reports[i]);
    }

    if (selectedReports.isEmpty) {
      scaffold.showSnackBar(
        const SnackBar(content: Text('No reports selected for export.')),
      );
      return;
    }

    try {
      final Uint8List bytes =
          await _generatePdfBytes(selectedReports, breedStandards);

      if (choice == 'preview') {
        await Printing.layoutPdf(
            onLayout: (PdfPageFormat format) async => bytes);
      } else if (choice == 'share') {
        final String fileName =
            'reports_${DateTime.now().millisecondsSinceEpoch}.pdf';
        await Printing.sharePdf(bytes: bytes, filename: fileName);
        scaffold.showSnackBar(
            const SnackBar(content: Text('Report downloaded/shared as PDF')));
      }
    } catch (e) {
      scaffold
          .showSnackBar(SnackBar(content: Text('Failed to generate PDF: $e')));
    }
  }

  static Future<Uint8List> _generatePdfBytes(List<Map<String, dynamic>> reports,
      Map<String, dynamic> breedStandards) async {
    final pw.Document pdf = pw.Document();

    // Load a placeholder image from assets to include when no photo is available
    Uint8List placeholder;
    try {
      final data = await rootBundle.load('assets/images/favicon.png');
      placeholder = data.buffer.asUint8List();
    } catch (_) {
      placeholder = Uint8List(0);
    }

    for (final r in reports) {
      final imageBytes = r['photo'] as Uint8List? ?? placeholder;

      pdf.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          build: (pw.Context pwContext) => [
            pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                if (imageBytes.isNotEmpty)
                  pw.Container(
                    width: 140,
                    height: 100,
                    decoration: pw.BoxDecoration(border: pw.Border.all()),
                    child: pw.Image(pw.MemoryImage(imageBytes),
                        fit: pw.BoxFit.cover),
                  ),
                pw.SizedBox(width: 12),
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text('Classification Report',
                        style: pw.TextStyle(
                            fontSize: 18, fontWeight: pw.FontWeight.bold)),
                    pw.SizedBox(height: 6),
                    pw.Text('Animal ID: ${r['animal_id'] ?? ''}'),
                    pw.Text('Breed: ${breedStandards['breed'] ?? ''}'),
                    pw.Text('Date: ${r['date'] ?? ''}'),
                    pw.SizedBox(height: 6),
                    pw.Text('Overall Score: ${r['overall_score'] ?? ''}/100',
                        style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                  ],
                ),
              ],
            ),
            pw.SizedBox(height: 12),
            pw.Header(level: 2, child: pw.Text('Analysis Scores')),
            pw.TableHelper.fromTextArray(
              context: pwContext,
              data: <List<String>>[
                <String>['View', 'Score', 'Standard'],
                <String>['Rear View', '${r['rear_score']}', '78'],
                <String>['Side View', '${r['side_score']}', '81'],
                <String>['Top View', '${r['top_score']}', '84'],
              ],
            ),
            pw.SizedBox(height: 12),
            pw.Header(level: 2, child: pw.Text('Measurements')),
            pw.TableHelper.fromTextArray(
              context: pwContext,
              data: <List<String>>[
                <String>['Metric', 'Measured', 'Breed Standard'],
                <String>[
                  'Height',
                  '${r['measured_height']} cm',
                  '134 cm (M) / 120 cm (F)'
                ],
                <String>[
                  'Body Length',
                  '${r['measured_body_length']} cm',
                  '132 cm (M) / 118 cm (F)'
                ],
                <String>[
                  'Heart Girth',
                  '${r['measured_heart_girth']} cm',
                  '175 cm (M) / 152 cm (F)'
                ],
              ],
            ),
            pw.SizedBox(height: 12),
            pw.Header(level: 2, child: pw.Text('Breed Information')),
            pw.Bullet(text: 'Origin: ${breedStandards['origin'] ?? ''}'),
            pw.Bullet(text: 'Utility: ${breedStandards['utility'] ?? ''}'),
            pw.Bullet(text: 'Color: ${breedStandards['color'] ?? ''}'),
            pw.Bullet(text: 'Horns: ${breedStandards['horns'] ?? ''}'),
            if (reports.last != r) pw.Divider(),
          ],
        ),
      );
    }

    return pdf.save();
  }

  static Widget _buildComparisonRow(
      String label, dynamic score, dynamic standard) {
    final int scoreInt = (score is int) ? score : (score as double).toInt();
    final bool isGood = scoreInt >= standard - 5;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
            ),
          ),
          Expanded(
            flex: 1,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color:
                    isGood ? const Color(0xFFE8F5E9) : const Color(0xFFFEF3C7),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                '$scoreInt/100',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: isGood
                      ? const Color(0xFF16A34A)
                      : const Color(0xFFF59E0B),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  static Widget _buildMetricCard(
      String metric, String measured, String standard) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    metric,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF64748B),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    measured,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1B5E6F),
                    ),
                  ),
                ],
              ),
            ),
            Container(
              height: 60,
              width: 1,
              color: const Color(0xFFE2E8F0),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(left: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Breed Standard',
                      style: TextStyle(
                        fontSize: 12,
                        color: Color(0xFF64748B),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      standard,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF2563EB),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Widget _buildInfoCard(String label, String value) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Color(0xFF64748B),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                color: Color(0xFF1E293B),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
