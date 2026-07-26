import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:pdfrx/pdfrx.dart' as pdfrx;
import '../../providers/pdf_provider.dart';
import '../../widgets/deckle_tools_sheet.dart';
import '../tools/split_screen.dart';
import '../tools/rotate_screen.dart';
import '../tools/watermark_screen.dart';
import '../tools/page_numbers_screen.dart';
import '../tools/crop_screen.dart';
import '../tools/reorder_screen.dart';
import '../tools/metadata_screen.dart';
import '../tools/remove_pages_screen.dart';
import '../tools/image_to_pdf_screen.dart';
import '../tools/insert_image_screen.dart';
import '../tools/scan_screen.dart';
import '../tools/ocr_screen.dart';
import '../tools/protect_screen.dart';
import '../tools/compress_screen.dart';
import '../tools/annotation_screen.dart';
import '../tools/form_fill_screen.dart';
import '../tools/signature_screen.dart';
import '../tools/export_images_screen.dart';
import '../tools/resize_screen.dart';
import '../tools/whiteout_screen.dart';
import '../tools/unlock_screen.dart';
import '../tools/batch_screen.dart';
import '../tools/bookmark_screen.dart';
import '../tools/qr_code_screen.dart';
import '../tools/flatten_screen.dart';
import '../tools/compare_screen.dart';
import '../tools/header_footer_screen.dart';
import '../tools/split_strategy_screen.dart';
import '../tools/search_screen.dart';
import '../tools/link_screen.dart';
import '../tools/stamp_screen.dart';
import '../tools/background_screen.dart';
import '../tools/overlay_screen.dart';
import '../tools/extract_text_screen.dart';
import '../tools/toc_screen.dart';
import '../tools/redact_screen.dart';
import '../tools/crop_marks_screen.dart';
import '../tools/transition_screen.dart';
import '../tools/bates_screen.dart';
import '../tools/replace_text_screen.dart';
import '../tools/form_field_screen.dart';
import '../tools/transpose_screen.dart';
import '../tools/annotation_export_screen.dart';
import '../tools/form_data_export_screen.dart';
import '../tools/dark_reading_screen.dart';
import '../tools/page_labels_screen.dart';
import '../tools/pdf_to_word_screen.dart';
import '../tools/pdf_to_excel_screen.dart';
import '../tools/pdf_to_pptx_screen.dart';
import '../tools/html_to_pdf_screen.dart';
import '../tools/zip_compress_screen.dart';
import '../tools/blank_pdf_screen.dart';
import '../tools/heic_to_pdf_screen.dart';
import '../tools/svg_to_pdf_screen.dart';
import '../tools/pdf_to_svg_screen.dart';
import '../tools/pdf_to_txt_screen.dart';
import '../tools/presentation_screen.dart';
import '../tools/facing_pages_screen.dart';
import '../tools/pdfa_screen.dart';
import '../tools/typewriter_screen.dart';
import '../tools/fingerprint_screen.dart';
import '../tools/reflow_screen.dart';
import '../tools/overlay_compare_screen.dart';
import '../tools/audio_comment_screen.dart';
import '../tools/pdf_portfolio_screen.dart';
import '../tools/batch_rename_screen.dart';
import '../tools/quick_share_screen.dart';
import '../tools/stats_screen.dart';
import '../tools/multi_page_view_screen.dart';
import '../tools/thumbnails_screen.dart';
import '../tools/edge_detection_screen.dart';
import '../video/video_export_screen.dart';

class EditorScreen extends StatefulWidget {
  const EditorScreen({super.key});

  @override
  State<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends State<EditorScreen> {
  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PdfProvider>();
    final doc = provider.current;

    if (doc == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('No document')),
        body: const Center(child: Text('Open a PDF to begin')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          doc.fileName,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.share_outlined),
            onPressed: () => Share.shareXFiles([XFile(doc.filePath)]),
          ),
          PopupMenuButton<String>(
            onSelected: _handleMenuAction,
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'video', child: Text('Export as Video')),
              const PopupMenuDivider(),
              const PopupMenuItem(value: 'close', child: Text('Close')),
            ],
          ),
        ],
      ),
      body: pdfrx.PdfViewer.file(
        doc.filePath,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _openTools,
        tooltip: 'Tools',
        child: const Icon(Icons.build),
      ),
    );
  }

  void _openTools() {
    showModalBottomSheet(
      context: context,
      builder: (_) => DeckleToolsSheet(onToolSelected: _handleTool),
    );
  }

  void _handleTool(String action) {
    final screen = switch (action) {
      'reorder' => const ReorderScreen(),
      'split' => const SplitScreen(),
      'merge' => null,
      'rotate' => const RotateScreen(),
      'numbers' => const PageNumbersScreen(),
      'watermark' => const WatermarkScreen(),
      'crop' => const CropScreen(),
      'metadata' => const MetadataScreen(),
      'remove' => const RemovePagesScreen(),
      'image_to_pdf' => const ImageToPdfScreen(),
      'insert_image' => const InsertImageScreen(),
      'scan' => const ScanScreen(),
      'ocr' => const OcrScreen(),
      'protect' => const ProtectScreen(),
      'compress' => const CompressScreen(),
      'annotate' => const AnnotationScreen(),
      'form_fill' => const FormFillScreen(),
      'signature' => const SignatureScreen(),
      'export_images' => const ExportImagesScreen(),
      'resize' => const ResizeScreen(),
      'whiteout' => const WhiteoutScreen(),
      'unlock' => const UnlockScreen(),
      'batch' => const BatchScreen(),
      'bookmark' => const BookmarkScreen(),
      'qr_code' => const QrCodeScreen(),
      'flatten' => const FlattenScreen(),
      'compare' => const CompareScreen(),
      'header_footer' => const HeaderFooterScreen(),
      'split_strategy' => const SplitStrategyScreen(),
      'search_text' => const SearchScreen(),
      'add_link' => const LinkScreen(),
      'stamp' => const StampScreen(),
      'background' => const BackgroundScreen(),
      'overlay' => const OverlayScreen(),
      'extract_text' => const ExtractTextScreen(),
      'toc' => const TocScreen(),
      'redact' => const RedactScreen(),
      'crop_marks' => const CropMarksScreen(),
      'page_transition' => const TransitionScreen(),
      'bates' => const BatesScreen(),
      'replace_text' => const ReplaceTextScreen(),
      'create_field' => const FormFieldScreen(),
      'transpose' => const TransposeScreen(),
      'export_annotations' => const AnnotationExportScreen(),
      'export_form_data' => const FormDataExportScreen(),
      'dark_reading' => const DarkReadingScreen(),
      'page_labels' => const PageLabelsScreen(),
      'pdf_to_word' => const PdfToWordScreen(),
      'pdf_to_excel' => const PdfToExcelScreen(),
      'pdf_to_pptx' => const PdfToPptxScreen(),
      'html_to_pdf' => const HtmlToPdfScreen(),
      'zip_share' => const ZipCompressScreen(),
      'blank_pdf' => const BlankPdfScreen(),
      'heic_to_pdf' => const HeicToPdfScreen(),
      'svg_to_pdf' => const SvgToPdfScreen(),
      'pdf_to_svg' => const PdfToSvgScreen(),
      'pdf_to_txt' => const PdfToTxtScreen(),
      'presentation' => const PresentationScreen(),
      'facing_pages' => const FacingPagesScreen(),
      'pdfa' => const PdfaScreen(),
      'typewriter' => const TypewriterScreen(),
      'fingerprint' => const FingerprintScreen(),
      'reflow' => const ReflowScreen(),
      'overlay_compare' => const OverlayCompareScreen(),
      'audio_comments' => const AudioCommentScreen(),
      'portfolio' => const PdfPortfolioScreen(),
      'batch_rename' => const BatchRenameScreen(),
      'quick_share' => const QuickShareScreen(),
      'stats' => const StatsScreen(),
      'multi_page' => const MultiPageViewScreen(),
      'thumbnails' => const ThumbnailsScreen(),
      'edge_detection' => const EdgeDetectionScreen(),
      _ => null,
    };
    if (screen != null) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => screen),
      );
    }
  }

  void _handleMenuAction(String action) {
    switch (action) {
      case 'video':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const VideoExportScreen()),
        );
        break;
      case 'close':
        context.read<PdfProvider>().clear();
        Navigator.pop(context);
        break;
    }
  }
}
