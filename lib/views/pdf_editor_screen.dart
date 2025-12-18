import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../viewmodels/pdf_editor_viewmodel.dart';
import '../widgets/draggable_item_widget.dart';

class PdfEditorScreen extends StatelessWidget {
  const PdfEditorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = Provider.of<PdfEditorViewModel>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text("PDF Editor"),
        actions: [
          IconButton(
            icon: const Icon(Icons.folder_open),
            onPressed: vm.pickPdfFile,
          ),
          IconButton(icon: const Icon(Icons.save), onPressed: vm.exportPdf),
        ],
      ),

      body: vm.pdfLoaded
          ? Column(
              children: [
                Expanded(
                  child: Stack(
                    children: [
                      vm.pdfViewer(),

                      // Overlay items
                      ...vm.items
                          .map((item) => DraggableItemWidget(item: item))
                          .toList(),
                    ],
                  ),
                ),

                // Toolbar
                SizedBox(
                  height: 80,
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _btn("Text", Icons.text_fields, vm.addText),
                        _btn("Ảnh", Icons.image, vm.addImage),
                      ],
                    ),
                  ),
                ),
              ],
            )
          : const Center(child: Text("Chọn file PDF để bắt đầu")),
    );
  }

  Widget _btn(String label, IconData icon, Function() onTap) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: ElevatedButton.icon(
        icon: Icon(icon),
        label: Text(label),
        onPressed: onTap,
      ),
    );
  }
}
