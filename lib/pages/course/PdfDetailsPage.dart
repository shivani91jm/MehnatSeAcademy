import 'package:flutter/material.dart';
import 'package:pdfrx/pdfrx.dart';
import 'package:public_file_saver/public_file_saver.dart';

/// In-app viewer for the PDF attached to a purchased course lecture.
class PdfDetailsPage extends StatefulWidget {
  final String title;
  final String pdfUrl;

  const PdfDetailsPage({
    super.key,
    required this.title,
    required this.pdfUrl,
  });

  @override
  State<PdfDetailsPage> createState() => _PdfDetailsPageState();
}

class _PdfDetailsPageState extends State<PdfDetailsPage> {
  bool _isOpeningDownload = false;

  Uri? get _pdfUri {
    final uri = Uri.tryParse(widget.pdfUrl.trim());
    if (uri == null ||
        (uri.scheme != 'https' && uri.scheme != 'http') ||
        uri.host.isEmpty) {
      return null;
    }
    return uri;
  }

  Future<void> _downloadPdf() async {
    final uri = _pdfUri;
    if (uri == null || _isOpeningDownload) return;

    setState(() => _isOpeningDownload = true);
    try {
      final fileName = PublicFileSaver.sanitizeFileName(
        '${widget.title.isEmpty ? 'lecture_notes' : widget.title}.pdf',
      );
      final savedFile = await PublicFileSaver().save(
        url: uri.toString(),
        fileName: fileName,
        useDialog: true,
        timeout: const Duration(minutes: 2),
      );

      if (!mounted) return;
      if (savedFile != null && savedFile.isSuccess) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('PDF saved: ${savedFile.fileName}')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('PDF download was cancelled or could not be saved.')),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('PDF download failed: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _isOpeningDownload = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final uri = _pdfUri;

    return Scaffold(
      backgroundColor: dark ? const Color(0xff06152d) : const Color(0xfff1f5fb),
      appBar: AppBar(
        title: Text(
          widget.title.isEmpty ? 'Lecture PDF' : widget.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 10),
            child: FilledButton.icon(
              onPressed: uri == null || _isOpeningDownload ? null : _downloadPdf,
              icon: _isOpeningDownload
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.download_rounded, size: 18),
              label: const Text('Download'),
            ),
          ),
        ],
      ),
      body: uri == null
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'This lecture does not have a valid PDF URL.',
                  textAlign: TextAlign.center,
                ),
              ),
            )
          : Column(
              children: [
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.fromLTRB(14, 12, 14, 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: dark ? const Color(0xff102b4b) : Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: dark
                          ? const Color(0xff42658b)
                          : const Color(0xffdbe7f5),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.picture_as_pdf_rounded,
                        color: Color(0xffdc2626),
                        size: 30,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Lecture study material',
                              style: TextStyle(
                                color: dark ? Colors.white : const Color(0xff172554),
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              'Read the PDF here or use Download to save it to your device.',
                              style: TextStyle(
                                color: dark
                                    ? const Color(0xffcad8ee)
                                    : const Color(0xff64748b),
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Container(
                    margin: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: PdfViewer.uri(uri),
                  ),
                ),
              ],
            ),
    );
  }
}
