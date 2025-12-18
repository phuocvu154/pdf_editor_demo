import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/pdf_editor_viewmodel.dart';
import '../models/overlay_item.dart';

class DraggableItemWidget extends StatelessWidget {
  final OverlayItem item;

  const DraggableItemWidget({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final vm = Provider.of<PdfEditorViewModel>(context);

    return Positioned(
      left: item.position.dx,
      top: item.position.dy,
      child: GestureDetector(
        onTap: () => vm.selectItem(item),
        onScaleUpdate: (details) {
          if (details.scale == 1.0) {
            vm.moveSelectedItem(details.focalPointDelta);
          } else {
            vm.scaleSelectedItem(details.scale);
          }
        },
        child: Transform.scale(scale: item.scale, child: _buildWidget(item)),
      ),
    );
  }

  Widget _buildWidget(OverlayItem item) {
    switch (item.type) {
      case OverlayType.text:
        return Container(
          padding: const EdgeInsets.all(4),
          color: Colors.white60,
          child: Text(
            item.data,
            style: TextStyle(fontSize: item.fontSize, color: item.textColor),
          ),
        );

      case OverlayType.image:
        return Image.memory(item.data);

      case OverlayType.signature:
        return Image.memory(item.data);

      default:
        return const SizedBox();
    }
  }
}
