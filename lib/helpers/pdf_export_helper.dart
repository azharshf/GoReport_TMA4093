import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'dart:typed_data';
import 'dart:convert';
import 'package:intl/intl.dart';

class PdfExportHelper {
  static Future<void> generateAndExportPdf({
    required Map<String, dynamic> reportData,
  }) async {
    final pdf = pw.Document();

    // Extract data
    final reportTitle = reportData['reportTitle'] ?? 'Untitled Report';
    final summary = reportData['summary'] ?? '';
    final objectives = reportData['objectives'] != null
        ? List<String>.from(reportData['objectives'])
        : <String>[];
    final activities = reportData['activities'] != null
        ? List<Map<String, dynamic>>.from(reportData['activities'])
        : <Map<String, dynamic>>[];
    final images = reportData['images'] != null
        ? List<Map<String, dynamic>>.from(reportData['images'])
        : <Map<String, dynamic>>[];
    // SIMULATED CR-03: header line shows category, author and created date
    final category = reportData['category'] ?? 'N/A';
    final author =
        reportData['reportAuthor'] ?? reportData['author'] ?? 'Unknown';
    final created = reportData['createdAt'];
    final createdText = created == null
        ? '-'
        : DateFormat('dd MMM yyyy').format(created.toDate());
    final headerDetails = '$category | $author | $createdText';

    // Prepare image bytes
    List<Uint8List> imageBytesList = [];
    for (var imageData in images) {
      try {
        if (imageData['imageData'] != null) {
          final bytes = base64Decode(imageData['imageData']);
          imageBytesList.add(Uint8List.fromList(bytes));
        } else {
          imageBytesList.add(Uint8List(0));
        }
      } catch (e) {
        print('Error decoding image: $e');
        imageBytesList.add(Uint8List(0));
      }
    }

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) => [
          // Header
          _buildHeader(reportTitle, headerDetails),
          pw.SizedBox(height: 10),

          // Executive Summary
          _buildSection('Executive Summary:', summary),
          pw.SizedBox(height: 20),

          // Objectives
          _buildObjectivesSection(objectives),
          pw.SizedBox(height: 20),

          // Activities Table
          _buildActivitiesSection(activities, context),
          pw.SizedBox(height: 30),

          // Images with Captions
          if (images.isNotEmpty) ..._buildImagesSection(images, imageBytesList),
        ],
      ),
    );

    // Save and share PDF
    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
    );
  }

  // SIMULATED CR-03: header shows a details line under the title
  static pw.Widget _buildHeader(String title, String details) {
    return pw.Header(
      level: 0,
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            title,
            style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 4),
          pw.Text(details, style: pw.TextStyle(fontSize: 10)),
        ],
      ),
    );
  }

  static pw.Widget _buildSection(String title, String content) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          title,
          style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 12),
        ),
        pw.SizedBox(height: 5),
        pw.Text(
          content.isNotEmpty
              ? content
              : 'No ${title.toLowerCase().replaceAll(':', '')} provided',
        ),
      ],
    );
  }

  static pw.Widget _buildObjectivesSection(List<String> objectives) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          "Objectives:",
          style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 12),
        ),
        pw.SizedBox(height: 5),
        ...objectives
            .where((o) => o.isNotEmpty)
            .map((o) => pw.Bullet(text: o))
            .toList(),
        if (objectives.isEmpty || objectives.every((o) => o.isEmpty))
          pw.Text(
            'No objectives provided',
            style: pw.TextStyle(fontStyle: pw.FontStyle.italic),
          ),
      ],
    );
  }

  static pw.Widget _buildActivitiesSection(
    List<Map<String, dynamic>> activities,
    pw.Context context,
  ) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          "Activities:",
          style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 12),
        ),
        pw.SizedBox(height: 10),
        if (activities.isNotEmpty &&
            activities.any(
              (a) =>
                  (a['name'] ?? '').isNotEmpty ||
                  (a['description'] ?? '').isNotEmpty,
            ))
          pw.Table.fromTextArray(
            context: context,
            border: pw.TableBorder.all(),
            headerStyle: pw.TextStyle(
              fontWeight: pw.FontWeight.bold,
              fontSize: 12,
            ),
            headerDecoration: const pw.BoxDecoration(color: PdfColors.grey300),
            headers: ['Activity', 'Timeline', 'Description'],
            columnWidths: {
              0: const pw.FlexColumnWidth(1.5),
              1: const pw.FlexColumnWidth(1),
              2: const pw.FlexColumnWidth(3),
            },
            data: [
              for (var a in activities)
                if ((a['name'] ?? '').isNotEmpty ||
                    (a['description'] ?? '').isNotEmpty)
                  [
                    (a['name'] ?? '').isNotEmpty ? a['name'] : 'N/A',
                    a['date'] != null
                        ? DateFormat(
                            'yyyy-MM-dd',
                          ).format(DateTime.parse(a['date']))
                        : 'Not set',
                    (a['description'] ?? '').isNotEmpty
                        ? a['description']
                        : 'No description',
                  ],
            ],
            cellStyle: const pw.TextStyle(fontSize: 12),
          )
        else
          pw.Text(
            'No activities provided',
            style: pw.TextStyle(fontStyle: pw.FontStyle.normal),
          ),
      ],
    );
  }

  static List<pw.Widget> _buildImagesSection(
    List<Map<String, dynamic>> images,
    List<Uint8List> imageBytesList,
  ) {
    return [
      pw.Text(
        "Photo & Supporting Media:",
        style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 12),
      ),
      pw.SizedBox(height: 10),
      ...images.asMap().entries.map((entry) {
        final index = entry.key;
        final imageData = entry.value;
        final caption = imageData['caption'] ?? '';
        final fileName = imageData['fileName'] ?? 'image.jpg';

        final hasBytes =
            index < imageBytesList.length && imageBytesList[index].isNotEmpty;

        return pw.Center(
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.center,
            children: [
              pw.SizedBox(height: 20),
              pw.Container(
                width: 300,
                height: 200,
                child: hasBytes
                    ? pw.Center(
                        child: pw.Image(
                          pw.MemoryImage(imageBytesList[index]),
                          fit: pw.BoxFit.contain,
                        ),
                      )
                    : pw.Center(
                        child: pw.Text(
                          'Image unavailable\n($fileName)',
                          style: pw.TextStyle(
                            fontSize: 12,
                            color: PdfColors.grey600,
                          ),
                          textAlign: pw.TextAlign.center,
                        ),
                      ),
              ),
              pw.SizedBox(height: 8),
              if (caption.isNotEmpty)
                pw.Container(
                  width: 300,
                  child: pw.Text(
                    caption,
                    style: pw.TextStyle(
                      fontSize: 10,
                      fontStyle: pw.FontStyle.italic,
                      color: PdfColors.grey700,
                    ),
                    textAlign: pw.TextAlign.center,
                  ),
                )
              else
                pw.Text(
                  'No caption',
                  style: pw.TextStyle(
                    fontSize: 10,
                    fontStyle: pw.FontStyle.italic,
                    color: PdfColors.grey500,
                  ),
                ),
            ],
          ),
        );
      }).toList(),
    ];
  }
}
