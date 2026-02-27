import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: PostsPdfScreen(),
    );
  }
}

class PostsPdfScreen extends StatelessWidget {
  const PostsPdfScreen({super.key});

  // 🔹 Fetch API Data
  Future<List<Map<String, dynamic>>> fetchPosts() async {
    final response = await http.get(
      Uri.parse("https://jsonplaceholder.typicode.com/posts"),
      headers: {
        'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64)',
        'Accept': 'application/json',
      },
    );

    print("STATUS CODE: ${response.statusCode}");
    print("BODY: ${response.body.substring(0, 200)}..."); // short preview

    if (response.statusCode == 200) {
      return List<Map<String, dynamic>>.from(
        json.decode(response.body),
      );
    } else {
      throw Exception(
          "Failed to load posts. Code: ${response.statusCode}");
    }
  }

  Future<Uint8List> generatePdf(
      List<Map<String, dynamic>> posts) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (context) => [
          pw.Text(
            "Posts Report",
            style: pw.TextStyle(
              fontSize: 24,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
          pw.SizedBox(height: 20),

          pw.Table(
            border: pw.TableBorder.all(),
            columnWidths: {
              0: const pw.FixedColumnWidth(40),
              1: const pw.FixedColumnWidth(40),
              2: const pw.FlexColumnWidth(),
              3: const pw.FlexColumnWidth(),
            },
            children: [

              // Header Row
              pw.TableRow(
                decoration: const pw.BoxDecoration(
                  color: PdfColors.grey300,
                ),
                children: [
                  pw.Padding(
                    padding: const pw.EdgeInsets.all(5),
                    child: pw.Text("User"),
                  ),
                  pw.Padding(
                    padding: const pw.EdgeInsets.all(5),
                    child: pw.Text("ID"),
                  ),
                  pw.Padding(
                    padding: const pw.EdgeInsets.all(5),
                    child: pw.Text("Title"),
                  ),
                  pw.Padding(
                    padding: const pw.EdgeInsets.all(5),
                    child: pw.Text("Body"),
                  ),
                ],
              ),

              // 🔥 Dynamic Rows (100 auto handled)
              ...posts.map((post) => pw.TableRow(
                children: [
                  pw.Padding(
                    padding: const pw.EdgeInsets.all(5),
                    child:
                    pw.Text(post['userId'].toString()),
                  ),
                  pw.Padding(
                    padding: const pw.EdgeInsets.all(5),
                    child: pw.Text(post['id'].toString()),
                  ),
                  pw.Padding(
                    padding: const pw.EdgeInsets.all(5),
                    child: pw.Text(post['title']),
                  ),
                  pw.Padding(
                    padding: const pw.EdgeInsets.all(5),
                    child: pw.Text(post['body']),
                  ),
                ],
              )),
            ],
          ),
        ],
      ),
    );

    return pdf.save();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Posts PDF Example")),
      body: Center(
        child: ElevatedButton(
          onPressed: () async {
            try {
              final posts = await fetchPosts();

              await Printing.layoutPdf(
                onLayout: (format) async =>
                    generatePdf(posts),
              );
            } catch (e) {
              ScaffoldMessenger.of(context)
                  .showSnackBar(
                SnackBar(content: Text(e.toString())),
              );
            }
          },
          child: const Text("Generate Posts PDF"),
        ),
      ),
    );
  }
}