import 'dart:io';
import 'package:flutter/material.dart';
import 'package:open_filex/open_filex.dart';
import 'package:share_plus/share_plus.dart';
import 'package:intl/intl.dart';
import 'package:icons_plus/icons_plus.dart';

class DownloadsViewerScreen extends StatefulWidget {
  @override
  _DownloadsViewerScreenState createState() => _DownloadsViewerScreenState();
}

class _DownloadsViewerScreenState extends State<DownloadsViewerScreen> {
  // Theme Colors
  static const Color primaryColor = Color(0xFF4361EE);
  static const Color activeColor = Color(0xFF4CC9F0);
  static const Color textPrimary = Color(0xFF212529);
  static const Color textSecondary = Color(0xFF6C757D);
  static const Color dangerColor = Color(0xFFDC3545);
  static const Color cardBackground = Colors.white;
  static const Color lightBackground = Color(0xFFF8F9FA);

  Directory lmsDir = Directory('/storage/emulated/0/LMS');
  List<FileSystemEntity> files = [];
  bool isLoading = true;
  bool isGridView = false; // Default to list view
  bool isSortedByDate = true;
  TextEditingController searchController = TextEditingController();
  String searchQuery = '';
  String selectedFilter = 'All';
  final List<String> filters = ['All', 'Images', 'Videos', 'Documents'];

  @override
  void initState() {
    super.initState();
    _loadFiles();
  }

  Future<void> _loadFiles() async {
    setState(() => isLoading = true);
    try {
      if (!await lmsDir.exists()) {
        await lmsDir.create(recursive: true);
      }

      final fileList = await lmsDir.list().toList();
      fileList.sort((a, b) {
        final aStat = a.statSync();
        final bStat = b.statSync();
        return isSortedByDate
            ? bStat.modified.compareTo(aStat.modified)
            : a.path.compareTo(b.path);
      });

      setState(() {
        files = fileList.where((file) => file is File).toList();
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error loading files: ${e.toString()}'),
          backgroundColor: dangerColor,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      );
    }
  }

  List<FileSystemEntity> get filteredFiles {
    List<FileSystemEntity> result = files;

    if (searchQuery.isNotEmpty) {
      result = result.where((file) =>
          file.path.toLowerCase().contains(searchQuery.toLowerCase())).toList();
    }

    switch (selectedFilter) {
      case 'Images':
        result = result.where((file) => _isImageFile(file.path)).toList();
        break;
      case 'Videos':
        result = result.where((file) => _isVideoFile(file.path)).toList();
        break;
      case 'Documents':
        result = result.where((file) => _isDocumentFile(file.path)).toList();
        break;
    }

    return result;
  }

  bool _isImageFile(String path) {
    final lowerPath = path.toLowerCase();
    return lowerPath.endsWith('.jpg') ||
        lowerPath.endsWith('.jpeg') ||
        lowerPath.endsWith('.png');
  }

  bool _isVideoFile(String path) {
    final lowerPath = path.toLowerCase();
    return lowerPath.endsWith('.mp4') ||
        lowerPath.endsWith('.mov') ||
        lowerPath.endsWith('.avi');
  }

  bool _isDocumentFile(String path) {
    final lowerPath = path.toLowerCase();
    return lowerPath.endsWith('.pdf') ||
        lowerPath.endsWith('.ppt') ||
        lowerPath.endsWith('.pptx');
  }

  Future<void> _deleteFile(FileSystemEntity file) async {
    try {
      await file.delete();
      _loadFiles();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('File deleted successfully'),
          backgroundColor: primaryColor,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error deleting file: ${e.toString()}'),
          backgroundColor: dangerColor,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      );
    }
  }

  Future<void> _clearAllFiles() async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Confirm Delete All',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: textPrimary,
          ),
        ),
        content: Text('Are you sure you want to delete all files?',
          style: TextStyle(
            fontSize: 14,
            color: textSecondary,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel',
              style: TextStyle(
                color: primaryColor,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: dangerColor,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            onPressed: () async {
              Navigator.pop(context);
              try {
                for (var file in files) {
                  await file.delete();
                }
                _loadFiles();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('All files deleted successfully'),
                    backgroundColor: primaryColor,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                );
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Error deleting files: ${e.toString()}'),
                    backgroundColor: dangerColor,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                );
              }
            },
            child: Text('Delete All'),
          ),
        ],
      ),
    );
  }

  Widget _buildFileIcon(FileSystemEntity file) {
    final path = file.path.toLowerCase();
    final iconSize = isGridView ? 40.0 : 24.0;

    if (path.endsWith('.pdf')) {
      return Icon(BoxIcons.bx_file, size: iconSize, color: dangerColor);
    } else if (path.endsWith('.mp3') || path.endsWith('.wav') || path.endsWith('.m4a')) {
      return Icon(BoxIcons.bx_music, size: iconSize, color: primaryColor);
    } else if (path.endsWith('.jpg') || path.endsWith('.jpeg') || path.endsWith('.png')) {
      return Icon(BoxIcons.bx_image, size: iconSize, color: Colors.green);
    } else if (path.endsWith('.ppt') || path.endsWith('.pptx')) {
      return Icon(BoxIcons.bx_slideshow, size: iconSize, color: Colors.orange);
    } else if (path.endsWith('.mp4') || path.endsWith('.mov') || path.endsWith('.avi')) {
      return Icon(BoxIcons.bx_movie, size: iconSize, color: Color(0xFF9C27B0));
    } else {
      return Icon(BoxIcons.bx_file, size: iconSize, color: textSecondary);
    }
  }

  Widget _buildFileItem(FileSystemEntity file, int index) {
    final stat = file.statSync();
    final modifiedDate = DateTime.fromMillisecondsSinceEpoch(stat.modified.millisecondsSinceEpoch);
    final formattedDate = DateFormat('MMM dd, yyyy').format(modifiedDate);
    final fileName = file.path.split('/').last;
    final isImage = _isImageFile(file.path);
    final isVideo = _isVideoFile(file.path);
    final fileSize = (stat.size / (1024 * 1024)).toStringAsFixed(2);

    if (isGridView) {
      return Card(
        margin: EdgeInsets.all(8),
        elevation: 1,
        color: cardBackground,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: primaryColor.withOpacity(0.1),
            width: 1,
          ),
        ),
        child: InkWell(
          onTap: () => OpenFilex.open(file.path),
          borderRadius: BorderRadius.circular(12),
          child: Container(
            width: 160,
            height: 220, // Fixed height
            padding: EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Image/Icon Container
                Container(
                  height: 100,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    color: lightBackground,
                  ),
                  child: isImage || isVideo
                      ? ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: isImage
                        ? Image.file(
                      File(file.path),
                      fit: BoxFit.cover,
                      width: double.infinity,
                    )
                        : Stack(
                      children: [
                        Container(color: Colors.black12),
                        Center(
                          child: Icon(
                            BoxIcons.bx_play_circle,
                            size: 40,
                            color: Colors.white70,
                          ),
                        ),
                      ],
                    ),
                  )
                      : Center(child: _buildFileIcon(file)),
                ),
                SizedBox(height: 8),
                // File Name
                SizedBox(
                  height: 20,
                  child: Text(
                    fileName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: textPrimary,
                    ),
                  ),
                ),
                SizedBox(height: 4),
                // Date and Size
                // SizedBox(
                //   height: 16,
                //   child: Row(
                //     mainAxisAlignment: MainAxisAlignment.spaceBetween,
                //     children: [
                //       Flexible(
                //         child: Text(
                //           formattedDate,
                //           style: TextStyle(
                //             fontSize: 11,
                //             color: textSecondary,
                //           ),
                //           maxLines: 1,
                //           overflow: TextOverflow.ellipsis,
                //         ),
                //       ),
                //       SizedBox(width: 4),
                //       Text(
                //         '$fileSize MB',
                //         style: TextStyle(
                //           fontSize: 11,
                //           color: textSecondary,
                //         ),
                //       ),
                //     ],
                //   ),
                // ),
                Spacer(),
                // Action Buttons
                Container(
                  height: 32,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        padding: EdgeInsets.zero,
                        constraints: BoxConstraints(),
                        iconSize: 18,
                        icon: Icon(
                          BoxIcons.bx_share_alt,
                          color: primaryColor,
                        ),
                        onPressed: () => Share.shareXFiles([XFile(file.path)]),
                      ),
                      IconButton(
                        padding: EdgeInsets.zero,
                        constraints: BoxConstraints(),
                        iconSize: 18,
                        icon: Icon(
                          BoxIcons.bx_trash,
                          color: dangerColor,
                        ),
                        onPressed: () => _deleteFile(file),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    } else {
      return Card(
        margin: EdgeInsets.symmetric(vertical: 4, horizontal: 8),
        color: cardBackground,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        child: ListTile(
          leading: isImage
              ? Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              image: DecorationImage(
                image: FileImage(File(file.path)),
                fit: BoxFit.cover,
              ),
            ),
          )
              : _buildFileIcon(file),
          title: Text(
            fileName,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: textPrimary,
            ),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                formattedDate,
                style: TextStyle(
                  fontSize: 12,
                  color: textSecondary,
                ),
              ),
              Text(
                '$fileSize MB',
                style: TextStyle(
                  fontSize: 11,
                  color: textSecondary,
                ),
              ),
            ],
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: Icon(
                  BoxIcons.bx_share_alt,
                  size: 20,
                  color: primaryColor,
                ),
                onPressed: () => Share.shareXFiles([XFile(file.path)]),
              ),
              IconButton(
                icon: Icon(
                  BoxIcons.bx_trash,
                  size: 20,
                  color: dangerColor,
                ),
                onPressed: () => _deleteFile(file),
              ),
            ],
          ),
          onTap: () => OpenFilex.open(file.path),
          contentPadding: EdgeInsets.symmetric(horizontal: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      );
    }
  }

  Widget _buildSkeletonLoader() {
    return isGridView
        ? GridView.builder(
      padding: EdgeInsets.all(8),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: MediaQuery.of(context).size.width > 600 ? 3 : 2,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
        childAspectRatio: 0.8,
      ),
      itemCount: 6,
      itemBuilder: (context, index) => Card(
        margin: EdgeInsets.all(8),
        elevation: 1,
        color: cardBackground,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: primaryColor.withOpacity(0.1),
            width: 1,
          ),
        ),
        child: Container(
          padding: EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 100,
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  color: lightBackground,
                ),
              ),
              SizedBox(height: 12),
              Container(
                height: 16,
                width: 100,
                color: lightBackground,
              ),
              SizedBox(height: 8),
              Container(
                height: 12,
                width: 80,
                color: lightBackground,
              ),
              SizedBox(height: 8),
              Container(
                height: 12,
                width: 60,
                color: lightBackground,
              ),
            ],
          ),
        ),
      ),
    )
        : ListView.builder(
      padding: EdgeInsets.symmetric(vertical: 4, horizontal: 8),
      itemCount: 6,
      itemBuilder: (context, index) => Card(
        margin: EdgeInsets.symmetric(vertical: 4, horizontal: 8),
        color: cardBackground,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        child: ListTile(
          leading: Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              color: lightBackground,
            ),
          ),
          title: Container(
            height: 16,
            width: 150,
            color: lightBackground,
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 4),
              Container(
                height: 12,
                width: 100,
                color: lightBackground,
              ),
              SizedBox(height: 4),
              Container(
                height: 12,
                width: 80,
                color: lightBackground,
              ),
            ],
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: Icon(
                  BoxIcons.bx_share_alt,
                  size: 20,
                  color: lightBackground,
                ),
                onPressed: null,
              ),
              IconButton(
                icon: Icon(
                  BoxIcons.bx_trash,
                  size: 20,
                  color: lightBackground,
                ),
                onPressed: null,
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: lightBackground,
      appBar: AppBar(
        title: Text(
          'Downloads',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        backgroundColor: primaryColor,
        iconTheme: IconThemeData(color: Colors.white),
        elevation: 0,
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(
              isGridView ? BoxIcons.bx_list_ul : BoxIcons.bx_grid,
              color: Colors.white,
            ),
            onPressed: () => setState(() => isGridView = !isGridView),
            tooltip: isGridView ? 'List view' : 'Grid view',
          ),
          IconButton(
            icon: Icon(
              isSortedByDate ? BoxIcons.bx_sort_a_z : BoxIcons.bx_time,
              color: Colors.white,
            ),
            onPressed: () {
              setState(() => isSortedByDate = !isSortedByDate);
              _loadFiles();
            },
            tooltip: isSortedByDate ? 'Sort by name' : 'Sort by date',
          ),
          IconButton(
            icon: Icon(
              BoxIcons.bx_trash,
              color: Colors.white,
            ),
            onPressed: _clearAllFiles,
            tooltip: 'Clear all downloads',
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadFiles,
        color: primaryColor,
        child: isLoading
            ? _buildSkeletonLoader()
            : Column(
          children: [
            // Search and Filter Bar
            Container(
              padding: EdgeInsets.symmetric(vertical: 8, horizontal: 16),
              color: cardBackground,
              child: Column(
                children: [
                  // Search Bar
                  Container(
                    decoration: BoxDecoration(
                      color: cardBackground,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 8,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: TextField(
                      controller: searchController,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: Colors.transparent,
                        contentPadding: EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                        hintText: 'Search files...',
                        hintStyle: TextStyle(
                          fontSize: 14,
                          color: textSecondary.withOpacity(0.6),
                        ),
                        prefixIcon: Icon(
                          BoxIcons.bx_search,
                          color: textSecondary,
                        ),
                        suffixIcon: searchQuery.isNotEmpty
                            ? IconButton(
                          icon: Icon(
                            BoxIcons.bx_x,
                            color: textSecondary,
                          ),
                          onPressed: () {
                            searchController.clear();
                            setState(() => searchQuery = '');
                          },
                        )
                            : null,
                      ),
                      onChanged: (value) => setState(() => searchQuery = value),
                    ),
                  ),
                  SizedBox(height: 8),
                  // Filter Chips
                  SizedBox(
                    height: 40,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: filters.length,
                      separatorBuilder: (context, index) => SizedBox(width: 8),
                      itemBuilder: (context, index) {
                        final filter = filters[index];
                        return ChoiceChip(
                          label: Text(filter),
                          selected: selectedFilter == filter,
                          onSelected: (selected) {
                            setState(() {
                              selectedFilter = selected ? filter : 'All';
                            });
                          },
                          selectedColor: primaryColor,
                          labelStyle: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: selectedFilter == filter
                                ? Colors.white
                                : textPrimary,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                          backgroundColor: cardBackground,
                          side: BorderSide(
                            color: primaryColor.withOpacity(0.2),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
            // File List
            Expanded(
              child: filteredFiles.isEmpty
                  ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      BoxIcons.bx_folder_open,
                      size: 60,
                      color: textSecondary.withOpacity(0.3),
                    ),
                    SizedBox(height: 16),
                    Text(
                      'No files found',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: textSecondary,
                      ),
                    ),
                    if (searchQuery.isNotEmpty)
                      TextButton(
                        onPressed: () {
                          searchController.clear();
                          setState(() => searchQuery = '');
                        },
                        child: Text(
                          'Clear search',
                          style: TextStyle(
                            color: primaryColor,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                  ],
                ),
              )
                  : isGridView
                  ? GridView.builder(
                padding: EdgeInsets.all(8),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: MediaQuery.of(context).size.width > 600 ? 3 : 2,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                  childAspectRatio: 0.8,
                ),
                itemCount: filteredFiles.length,
                itemBuilder: (context, index) => _buildFileItem(filteredFiles[index], index),
              )
                  : ListView.builder(
                padding: EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                itemCount: filteredFiles.length,
                itemBuilder: (context, index) => _buildFileItem(filteredFiles[index], index),
              ),
            ),
          ],
        ),
      ),
    );
  }
}