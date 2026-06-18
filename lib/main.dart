import 'dart:async';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';

void main() {
  runApp(const PDFApp());
}

class PDFApp extends StatelessWidget {
  const PDFApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true),
      home: const FilePickerPage(),
    );
  }
}

class FilePickerPage extends StatefulWidget {
  const FilePickerPage({super.key});

  @override
  State<FilePickerPage> createState() => _FilePickerPageState();
}

class _FilePickerPageState extends State<FilePickerPage> {
  String? _filePath;

  Future<void> _pickFile() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );

    if (result != null && result.files.single.path != null) {
      setState(() {
        _filePath = result.files.single.path;
      });

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => PDFViewPage(filePath: _filePath!),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        //title: const Text("PDFビューア"),
        actions: [
          IconButton(
            icon: const Icon(Icons.folder_open),
            onPressed: _pickFile,
          ),
        ],
      ),
      body: const Center(
        child: Text("==>📂"),
      ),
    );
  }
}

class PDFViewPage extends StatefulWidget {
  final String filePath;
  const PDFViewPage({super.key, required this.filePath});

  @override
  State<PDFViewPage> createState() => _PDFViewPageState();
}

class _PDFViewPageState extends State<PDFViewPage> {
  final pdfViewController = Completer<PDFViewController>();
  int totalPages = 0;
  int currentPage = 0;
  bool isReady = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          PDFView(
            filePath: widget.filePath,
            enableSwipe: true,
            swipeHorizontal: false,
            autoSpacing: true,
            pageFling: false, // ✅ ページスナップ無効（途中で止められる）
            onRender: (pages) {
              setState(() {
                totalPages = pages!;
                isReady = true;
              });
            },
            onViewCreated: (controller) {
              pdfViewController.complete(controller);
            },
            onPageChanged: (page, total) {
              setState(() {
                currentPage = page ?? 0;
              });
            },
          ),
          if (isReady)
            Positioned(
              bottom: 20,
              left: 0,
              right: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // 先頭へ（既存）
                  FloatingActionButton.small(
                    heroTag: "toStart",
                    backgroundColor: Colors.black45,
                    onPressed: () async {
                      final controller = await pdfViewController.future;
                      controller.setPage(0);
                    },
                    child: const Icon(Icons.keyboard_double_arrow_up, color: Colors.white),
                  ),
                  const SizedBox(width: 12),

                  // ✅ 1つ戻る（追加：矢印1つ）
                  FloatingActionButton.small(
                    heroTag: "prevPage",
                    backgroundColor: Colors.black45,
                    onPressed: currentPage > 0
                        ? () async {
                            final controller = await pdfViewController.future;
                            controller.setPage(currentPage - 1);
                          }
                        : null,
                    child: const Icon(Icons.keyboard_arrow_up, color: Colors.white),
                  ),
                  const SizedBox(width: 12),

                  // ✅ 1つ進む（追加：矢印1つ）
                  FloatingActionButton.small(
                    heroTag: "nextPage",
                    backgroundColor: Colors.black45,
                    onPressed: currentPage < totalPages - 1
                        ? () async {
                            final controller = await pdfViewController.future;
                            controller.setPage(currentPage + 1);
                          }
                        : null,
                    child: const Icon(Icons.keyboard_arrow_down, color: Colors.white),
                  ),
                  const SizedBox(width: 12),

                  // 最後へ（既存）
                  FloatingActionButton.small(
                    heroTag: "toEnd",
                    backgroundColor: Colors.black45,
                    onPressed: () async {
                      final controller = await pdfViewController.future;
                      controller.setPage(totalPages - 1);
                    },
                    child: const Icon(Icons.keyboard_double_arrow_down, color: Colors.white),
                  ),
                ],
              ),
            ),
          if (!isReady)
            const Center(child: CircularProgressIndicator()),
        ],
      ),
    );
  }
}
