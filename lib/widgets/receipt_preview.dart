import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';

/// Displays a local receipt attachment (from Base64 bytes or bundled asset)
/// with graceful fallback and tap-to-zoom support.
class ReceiptPreviewBox extends StatelessWidget {
  const ReceiptPreviewBox({
    super.key,
    this.receiptBase64,
    this.receiptAssetPath,
    this.receiptName,
    this.height = 200,
    this.onTap,
  });

  final String? receiptBase64;
  final String? receiptAssetPath;
  final String? receiptName;
  final double height;
  final VoidCallback? onTap;

  Uint8List? _decodeBytes() {
    if (receiptBase64 == null || receiptBase64!.isEmpty) return null;
    try {
      return base64Decode(receiptBase64!);
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bytes = _decodeBytes();
    final hasAsset = receiptAssetPath != null && receiptAssetPath!.isNotEmpty;

    if (bytes == null && !hasAsset) {
      return Container(
        height: height,
        width: double.infinity,
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: theme.colorScheme.outlineVariant,
            style: BorderStyle.solid,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.receipt_long_outlined,
              size: 40,
              color: theme.colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 8),
            Text(
              'No receipt attached',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      );
    }

    final Widget imageWidget = bytes != null
        ? Image.memory(
            bytes,
            fit: BoxFit.contain,
            errorBuilder: (_, _, _) => _brokenReceiptFallback(theme),
          )
        : Image.asset(
            receiptAssetPath!,
            fit: BoxFit.contain,
            errorBuilder: (_, _, _) => _brokenReceiptFallback(theme),
          );

    return InkWell(
      onTap: onTap ??
          () => showReceiptZoomDialog(
                context,
                receiptBase64: receiptBase64,
                receiptAssetPath: receiptAssetPath,
                receiptName: receiptName,
              ),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        height: height,
        width: double.infinity,
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: theme.colorScheme.outlineVariant),
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Padding(
              padding: const EdgeInsets.all(8),
              child: imageWidget,
            ),
            Positioned(
              right: 8,
              bottom: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.65),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.zoom_in_rounded,
                      size: 16,
                      color: Colors.white,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Tap to preview',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: Colors.white,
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

  Widget _brokenReceiptFallback(ThemeData theme) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.broken_image_outlined,
            size: 36,
            color: theme.colorScheme.error,
          ),
          const SizedBox(height: 6),
          Text(
            'Unable to render receipt image',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.error,
            ),
          ),
        ],
      ),
    );
  }
}

/// Opens a full-screen / modal interactive zoom viewer for a local receipt.
Future<void> showReceiptZoomDialog(
  BuildContext context, {
  String? receiptBase64,
  String? receiptAssetPath,
  String? receiptName,
}) async {
  Uint8List? bytes;
  if (receiptBase64 != null && receiptBase64.isNotEmpty) {
    try {
      bytes = base64Decode(receiptBase64);
    } catch (_) {
      bytes = null;
    }
  }

  await showDialog<void>(
    context: context,
    builder: (dialogContext) {
      return Dialog(
        insetPadding: const EdgeInsets.all(16),
        clipBehavior: Clip.antiAlias,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640, maxHeight: 720),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppBar(
                automaticallyImplyLeading: false,
                title: Text(
                  receiptName?.isNotEmpty == true
                      ? receiptName!
                      : 'Receipt Preview',
                  overflow: TextOverflow.ellipsis,
                ),
                actions: [
                  IconButton(
                    tooltip: 'Close preview',
                    onPressed: () => Navigator.of(dialogContext).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              Expanded(
                child: Container(
                  width: double.infinity,
                  color: Theme.of(dialogContext).colorScheme.surfaceContainerLow,
                  child: InteractiveViewer(
                    minScale: 0.8,
                    maxScale: 4.0,
                    child: Center(
                      child: bytes != null
                          ? Image.memory(bytes, fit: BoxFit.contain)
                          : (receiptAssetPath != null &&
                                  receiptAssetPath.isNotEmpty)
                              ? Image.asset(
                                  receiptAssetPath,
                                  fit: BoxFit.contain,
                                )
                              : const Icon(Icons.broken_image_outlined, size: 48),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                child: Row(
                  children: [
                    Icon(
                      Icons.pinch_rounded,
                      size: 16,
                      color: Theme.of(dialogContext).colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'Pinch or scroll to zoom receipt attachment',
                        style: Theme.of(dialogContext).textTheme.bodySmall,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}
