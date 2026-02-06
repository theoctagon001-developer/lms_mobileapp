import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:open_filex/open_filex.dart';
import 'package:pdfx/pdfx.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

class PdfViewerScreen extends StatefulWidget {
  final String fileUrl;
  final String? filename;

  const PdfViewerScreen({
    required this.fileUrl,
    Key? key,
    this.filename,
  }) : super(key: key);

  @override
  _PdfViewerScreenState createState() => _PdfViewerScreenState();
}

class _PdfViewerScreenState extends State<PdfViewerScreen> {
  // Theme Colors
  static const Color primaryColor = Color(0xFF4361EE);
  static const Color activeColor = Color(0xFF4CC9F0);
  static const Color previousColor = Color(0xFF6C757D);
  static const Color lightBackground = Color(0xFFF8F9FA);
  static const Color textPrimary = Color(0xFF212529);
  static const Color textSecondary = Color(0xFF6C757D);
  static const Color successColor = Color(0xFF28A745);
  static const Color warningColor = Color(0xFFFFC107);
  static const Color dangerColor = Color(0xFFDC3545);
  static const Color cardBackground = Colors.white;

  // Text Styles
  TextStyle get headingStyle => const TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: textPrimary,
  );

  TextStyle get bodyStyle => const TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.normal,
    color: textPrimary,
  );

  TextStyle get captionStyle => const TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.normal,
    color: textSecondary,
  );

  TextStyle get buttonStyle => const TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: Colors.white,
  );

  late PdfController _pdfController;
  bool _isLoading = true;
  int? _totalPages;
  int _currentPage = 1;
  bool _showControls = true;
  double _currentScale = 1.0;
  String? _errorMessage;
  bool _isDownloading = false;
  double _downloadProgress = 0.0;
  File? _localFile;

  @override
  void initState() {
    super.initState();
    _loadPdf();
  }

  Future<void> _loadPdf() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      setState(() => _isDownloading = true);

      final tempDir = await getTemporaryDirectory();
      final filePath = '${tempDir.path}/${widget.filename ?? 'document.pdf'}';
      _localFile = File(filePath);

      await Dio().download(
        widget.fileUrl,
        filePath,
        onReceiveProgress: (received, total) {
          if (total != -1) {
            setState(() {
              _downloadProgress = received / total;
            });
          }
        },
      );

      _pdfController = PdfController(
        document: PdfDocument.openFile(filePath),
      );
      _pdfController.loadingState.addListener(() {
        if (_pdfController.loadingState.value == PdfLoadingState.success) {
          _totalPages = _pdfController.pagesCount;
        }
      });
      _totalPages = _pdfController.pagesCount;

      setState(() {
        _isLoading = false;
        _isDownloading = false;
      });
    } catch (e) {
      debugPrint('PDF Error: $e');
      setState(() {
        _isLoading = false;
        _isDownloading = false;
        _errorMessage = 'Failed to load PDF: ${e.toString()}';
      });
    }
  }

  void _zoomIn() {
    setState(() {
      _currentScale = (_currentScale + 0.1).clamp(0.5, 3.0);
    });
  }

  void _zoomOut() {
    setState(() {
      _currentScale = (_currentScale - 0.1).clamp(0.5, 3.0);
    });
  }

  void _goToPage(int page) {
    if (page >= 1 && page <= (_totalPages ?? 1)) {
      _pdfController.animateToPage(
        page,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
      );
    }
  }

  void _toggleControls() {
    setState(() => _showControls = !_showControls);
  }

  Future<void> _openWithExternalApp() async {
    try {
      setState(() => _isDownloading = true);

      final tempDir = await getTemporaryDirectory();
      final file = File('${tempDir.path}/${widget.filename ?? 'document.pdf'}');

      await Dio().download(
        widget.fileUrl,
        file.path,
        onReceiveProgress: (received, total) {
          if (total != -1) {
            setState(() {
              _downloadProgress = received / total;
            });
          }
        },
      );

      setState(() => _isDownloading = false);
      await OpenFilex.open(file.path);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Failed to open file: ${e.toString()}',
              style: bodyStyle.copyWith(color: Colors.white),
            ),
            backgroundColor: dangerColor,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        );
      }
    }
  }

  Future<void> _sharePdf() async {
    try {
      setState(() => _isDownloading = true);

      final tempDir = await getTemporaryDirectory();
      final file = File('${tempDir.path}/${widget.filename ?? 'document.pdf'}');

      await Dio().download(
        widget.fileUrl,
        file.path,
        onReceiveProgress: (received, total) {
          if (total != -1) {
            setState(() {
              _downloadProgress = received / total;
            });
          }
        },
      );

      setState(() => _isDownloading = false);
      await Share.shareXFiles([XFile(file.path)], text: 'Sharing PDF: ${widget.filename ?? 'Document'}');
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Failed to share file: ${e.toString()}',
              style: bodyStyle.copyWith(color: Colors.white),
            ),
            backgroundColor: dangerColor,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        );
      }
    }
  }

  void _scrollToTop() {
    _goToPage(1);
  }

  void _scrollDown() {
    if (_currentPage < (_totalPages ?? 1)) {
      _goToPage(_currentPage + 1);
    }
  }

  @override
  void dispose() {
    _pdfController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: lightBackground,
      appBar: AppBar(
        title: Text(
          widget.filename ?? 'PDF Viewer',
          overflow: TextOverflow.ellipsis,
          style: headingStyle.copyWith(
            color: Colors.white,
          ),
        ),
        backgroundColor: primaryColor,
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
        centerTitle: true,
        actions: [
          if (_totalPages != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '$_currentPage/${_totalPages ?? "?"}',
                    style: captionStyle.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, color: Colors.white),
            onSelected: (value) {
              switch (value) {
                case 'open':
                  _openWithExternalApp();
                  break;
                case 'share':
                  _sharePdf();
                  break;
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'open',
                child: Row(
                  children: [
                    Icon(Icons.open_in_new, color: primaryColor),
                    const SizedBox(width: 8),
                    Text(
                      'Open with...',
                      style: bodyStyle,
                    ),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'share',
                child: Row(
                  children: [
                    Icon(Icons.share, color: primaryColor),
                    const SizedBox(width: 8),
                    Text(
                      'Share',
                      style: bodyStyle,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: _isLoading || _isDownloading
          ? Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: 48,
              height: 48,
              child: CircularProgressIndicator(
                strokeWidth: 3,
                color: primaryColor,
                value: _isDownloading ? _downloadProgress : null,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              _isDownloading
                  ? 'Downloading PDF... ${(_downloadProgress * 100).toStringAsFixed(0)}%'
                  : 'Loading PDF...',
              style: bodyStyle.copyWith(
                color: textSecondary,
              ),
            ),
          ],
        ),
      )
          : _errorMessage != null
          ? Center(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.error_outline,
                color: dangerColor,
                size: 48,
              ),
              const SizedBox(height: 16),
              Text(
                'Error Loading Document',
                style: headingStyle,
              ),
              const SizedBox(height: 8),
              Text(
                _errorMessage!,
                style: bodyStyle.copyWith(
                  color: textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                icon: const Icon(
                  Icons.refresh,
                  size: 18,
                ),
                label: Text(
                  'Try Again',
                  style: buttonStyle,
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  elevation: 0,
                ),
                onPressed: _loadPdf,
              ),
            ],
          ),
        ),
      )
          : Stack(
        children: [
          Transform.scale(
            scale: _currentScale,
            alignment: Alignment.topCenter,
            child: Center(
              child: Container(
                margin: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: lightBackground,
                    width: 1,
                  ),
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: PdfView(
                    controller: _pdfController,
                    onPageChanged: (page) {
                      setState(() => _currentPage = page);
                    },
                    scrollDirection: Axis.vertical,
                    pageSnapping: true,
                    physics: const BouncingScrollPhysics(),
                  ),
                ),
              ),
            ),
          ),

          Positioned(
            top: 16,
            right: 16,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 6,
              ),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.6),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '$_currentPage / ${_totalPages ?? "?"}',
                style: captionStyle.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),

          if (_showControls)
            Positioned(
              bottom: 80,
              right: 20,
              child: Column(
                children: [
                  FloatingActionButton(
                    mini: true,
                    heroTag: 'page_prev',
                    backgroundColor: primaryColor,
                    child: const Icon(
                      Icons.arrow_upward,
                      color: Colors.white,
                      size: 20,
                    ),
                    onPressed: _scrollToTop,
                    tooltip: 'Go to start',
                  ),
                  const SizedBox(height: 12),
                  FloatingActionButton(
                    mini: true,
                    heroTag: 'page_next',
                    backgroundColor: primaryColor,
                    child: const Icon(
                      Icons.arrow_downward,
                      color: Colors.white,
                      size: 20,
                    ),
                    onPressed: _scrollDown,
                    tooltip: 'Next page',
                  ),
                ],
              ),
            ),

          if (_showControls)
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  vertical: 8,
                  horizontal: 16,
                ),
                decoration: BoxDecoration(
                  color: primaryColor,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, -2),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    IconButton(
                      icon: const Icon(
                        Icons.zoom_out,
                        color: Colors.white,
                      ),
                      onPressed: _zoomOut,
                      tooltip: 'Zoom out',
                    ),
                    IconButton(
                      icon: const Icon(
                        Icons.zoom_in,
                        color: Colors.white,
                      ),
                      onPressed: _zoomIn,
                      tooltip: 'Zoom in',
                    ),
                    IconButton(
                      icon: const Icon(
                        Icons.share,
                        color: Colors.white,
                      ),
                      onPressed: _sharePdf,
                      tooltip: 'Share',
                    ),
                    IconButton(
                      icon: const Icon(
                        Icons.open_in_new,
                        color: Colors.white,
                      ),
                      onPressed: _openWithExternalApp,
                      tooltip: 'Open with external app',
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
      floatingActionButton: _isLoading || _errorMessage != null
          ? null
          : FloatingActionButton(
        backgroundColor: primaryColor,
        child: Icon(
          _showControls ? Icons.visibility_off : Icons.visibility,
          color: Colors.white,
        ),
        onPressed: _toggleControls,
      ),
    );
  }
}