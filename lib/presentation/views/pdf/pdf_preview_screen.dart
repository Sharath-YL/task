import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';

import '../../viewmodels/home_view_model.dart';

class PdfPreviewArgs {
  const PdfPreviewArgs({required this.url});
  final String url;
}

class PdfPreviewScreen extends StatelessWidget {
  PdfPreviewScreen({super.key, required this.args});

  static const routeName = '/pdf';

  final PdfPreviewArgs args;
  final PdfViewerController _controller = PdfViewerController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Preview'),
        actions: [
          IconButton(
            icon: const Icon(Icons.zoom_out),
            onPressed: () => _controller.zoomLevel -= 0.5,
          ),
          IconButton(
            icon: const Icon(Icons.zoom_in),
            onPressed: () => _controller.zoomLevel += 0.5,
          ),
          IconButton(
            icon: const Icon(Icons.download),
            onPressed: () async {
              final result = await context
                  .read<HomeViewModel>()
                  .downloadPresentation();
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    result.isSuccess
                        ? 'Saved to ${result.data!.path}'
                        : 'Download failed: ${result.error}',
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: SfPdfViewer.network(args.url, controller: _controller),
    );
  }
}
