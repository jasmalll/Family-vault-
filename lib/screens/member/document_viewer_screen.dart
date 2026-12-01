import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import '../../models/member_document.dart';
import '../../services/local_db_service.dart';

class DocumentViewerScreen extends StatelessWidget {
  final MemberDocument document;
  const DocumentViewerScreen({super.key, required this.document});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(document.title),
      ),
      body: Column(
        children: [
          if (document.textData != null)
            Container(
              width: double.infinity,
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: SelectableText(
                      document.textData!,
                      style: const TextStyle(fontSize: 16),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Copy',
                    icon: const Icon(Icons.copy),
                    onPressed: () {
                      Clipboard.setData(
                          ClipboardData(text: document.textData!));
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Copied to clipboard')),
                      );
                    },
                  ),
                ],
              ),
            ),
          if (document.fileName != null)
            Expanded(
              child: FutureBuilder<File>(
                future: LocalDbService.getLocalFile(document.fileName!),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (!snapshot.hasData || !snapshot.data!.existsSync()) {
                    return const Center(child: Text('File not found on device.'));
                  }

                  final file = snapshot.data!;
                  if (document.fileType == 'pdf') {
                    return SfPdfViewer.file(file);
                  } else {
                    return InteractiveViewer(
                      minScale: 0.5,
                      maxScale: 4.0,
                      child: Center(
                        child: Image.file(file, fit: BoxFit.contain),
                      ),
                    );
                  }
                },
              ),
            ),
        ],
      ),
    );
  }
}
