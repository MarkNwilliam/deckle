import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

class DeckleToolsSheet extends StatelessWidget {
  final Function(String) onToolSelected;

  const DeckleToolsSheet({super.key, required this.onToolSelected});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final items = [
      _ToolItem(Icons.reorder, 'Reorder', 'reorder'),
      _ToolItem(Icons.content_cut, 'Split', 'split'),
      _ToolItem(Icons.merge_type, 'Merge', 'merge'),
      _ToolItem(Icons.rotate_right, 'Rotate', 'rotate'),
      _ToolItem(Icons.delete_outline, 'Remove', 'remove'),
      _ToolItem(Icons.text_fields, 'Page Numbers', 'numbers'),
      _ToolItem(Icons.water_drop_outlined, 'Watermark', 'watermark'),
      _ToolItem(Icons.crop, 'Crop', 'crop'),
      _ToolItem(Icons.info_outline, 'Metadata', 'metadata'),
      _ToolItem(Icons.photo_library_outlined, 'Images to PDF', 'image_to_pdf'),
      _ToolItem(Icons.add_photo_alternate_outlined, 'Insert Image', 'insert_image'),
      _ToolItem(Icons.document_scanner, 'Scan', 'scan'),
      _ToolItem(Icons.text_snippet_outlined, 'OCR', 'ocr'),
      _ToolItem(Icons.lock_outline, 'Protect', 'protect'),
      _ToolItem(Icons.compress, 'Compress', 'compress'),
      _ToolItem(Icons.highlight, 'Annotate', 'annotate'),
      _ToolItem(Icons.edit_note, 'Form Fill', 'form_fill'),
      _ToolItem(Icons.draw, 'Signature', 'signature'),
      _ToolItem(Icons.photo_library, 'Export Images', 'export_images'),
      _ToolItem(Icons.aspect_ratio, 'Resize', 'resize'),
      _ToolItem(Icons.rectangle, 'Whiteout', 'whiteout'),
      _ToolItem(Icons.lock_open, 'Unlock', 'unlock'),
      _ToolItem(Icons.batch_prediction, 'Batch', 'batch'),
      _ToolItem(Icons.bookmark_add, 'Bookmark', 'bookmark'),
      _ToolItem(Icons.qr_code, 'QR Code', 'qr_code'),
      _ToolItem(Icons.flutter_dash, 'Flatten', 'flatten'),
      _ToolItem(Icons.compare, 'Compare', 'compare'),
      _ToolItem(Icons.title, 'Header/Footer', 'header_footer'),
      _ToolItem(Icons.call_split, 'Split Strategy', 'split_strategy'),
      _ToolItem(Icons.search, 'Search Text', 'search_text'),
      _ToolItem(Icons.link, 'Add Link', 'add_link'),
      _ToolItem(Icons.label, 'Stamp', 'stamp'),
      _ToolItem(Icons.format_color_fill, 'Background', 'background'),
      _ToolItem(Icons.layers, 'Overlay', 'overlay'),
      _ToolItem(Icons.text_snippet, 'Extract Text', 'extract_text'),
      _ToolItem(Icons.table_chart, 'Table of Contents', 'toc'),
      _ToolItem(Icons.rectangle_outlined, 'Redact', 'redact'),
      _ToolItem(Icons.crop_free, 'Crop Marks', 'crop_marks'),
      _ToolItem(Icons.slideshow, 'Transition', 'page_transition'),
      _ToolItem(Icons.onetwothree, 'Bates Number', 'bates'),
      _ToolItem(Icons.find_replace, 'Replace Text', 'replace_text'),
      _ToolItem(Icons.text_fields, 'Form Field', 'create_field'),
      _ToolItem(Icons.flip, 'Transpose', 'transpose'),
      _ToolItem(Icons.output, 'Export Annotations', 'export_annotations'),
      _ToolItem(Icons.data_object, 'Export Form Data', 'export_form_data'),
      _ToolItem(Icons.dark_mode, 'Dark Reading', 'dark_reading'),
      _ToolItem(Icons.label_important, 'Page Labels', 'page_labels'),
      _ToolItem(Icons.description, 'PDF → Word', 'pdf_to_word'),
      _ToolItem(Icons.table_chart_outlined, 'PDF → Excel', 'pdf_to_excel'),
      _ToolItem(Icons.slideshow_outlined, 'PDF → PPTX', 'pdf_to_pptx'),
      _ToolItem(Icons.html, 'HTML → PDF', 'html_to_pdf'),
      _ToolItem(Icons.archive, 'ZIP & Share', 'zip_share'),
      _ToolItem(Icons.note_add_outlined, 'Blank PDF', 'blank_pdf'),
      _ToolItem(Icons.image_outlined, 'HEIC → PDF', 'heic_to_pdf'),
      _ToolItem(Icons.code, 'SVG → PDF', 'svg_to_pdf'),
      _ToolItem(Icons.picture_as_pdf, 'PDF → SVG', 'pdf_to_svg'),
      _ToolItem(Icons.text_snippet, 'PDF → TXT', 'pdf_to_txt'),
      _ToolItem(Icons.slideshow, 'Present', 'presentation'),
      _ToolItem(Icons.menu_book, 'Book Spread', 'facing_pages'),
      _ToolItem(Icons.archive_outlined, 'PDF/A', 'pdfa'),
      _ToolItem(Icons.keyboard, 'Typewriter', 'typewriter'),
      _ToolItem(Icons.fingerprint, 'Fingerprint', 'fingerprint'),
      _ToolItem(Icons.view_stream, 'Reflow', 'reflow'),
      _ToolItem(Icons.layers_outlined, 'Overlay Compare', 'overlay_compare'),
      _ToolItem(Icons.mic, 'Audio Comments', 'audio_comments'),
      _ToolItem(Icons.folder_special, 'Portfolio', 'portfolio'),
      _ToolItem(Icons.badge, 'Batch Rename', 'batch_rename'),
      _ToolItem(Icons.share, 'Quick Share', 'quick_share'),
      _ToolItem(Icons.analytics, 'Statistics', 'stats'),
      _ToolItem(Icons.grid_view, 'Multi-Page View', 'multi_page'),
      _ToolItem(Icons.dashboard_outlined, 'Thumbnails', 'thumbnails'),
      _ToolItem(Icons.crop_free_outlined, 'Smart Scan', 'edge_detection'),
    ];

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: theme.dividerColor,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const Gap(16),
          Text('Tools', style: theme.textTheme.headlineMedium),
          const Gap(16),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 0.85,
            ),
            itemCount: items.length,
            itemBuilder: (context, i) {
              final item = items[i];
              return InkWell(
                onTap: () {
                  Navigator.pop(context);
                  onToolSelected(item.action);
                },
                borderRadius: BorderRadius.circular(12),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        item.icon,
                        color: theme.colorScheme.primary,
                        size: 22,
                      ),
                    ),
                    const Gap(6),
                    Text(
                      item.label,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _ToolItem {
  final IconData icon;
  final String label;
  final String action;
  _ToolItem(this.icon, this.label, this.action);
}
