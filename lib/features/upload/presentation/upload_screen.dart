import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/upload_service.dart';
import '../models/upload_item.dart';

class UploadScreen extends StatefulWidget {
  const UploadScreen({Key? key}) : super(key: key);

  @override
  _UploadScreenState createState() => _UploadScreenState();
}

class _UploadScreenState extends State<UploadScreen> {
  final UploadService _uploadService = UploadService();
  final ImagePicker _picker = ImagePicker();
  List<UploadItem> _uploads = [];

  @override
  void initState() {
    super.initState();
    _initializeUploadService();
  }

  Future<void> _initializeUploadService() async {
    await _uploadService.init();
    _refreshUploads();
  }

  void _refreshUploads() {
    setState(() {
      _uploads = _uploadService.getUploads();
    });
  }

  Future<void> _pickImages() async {
    final List<XFile> images = await _picker.pickMultiImage();

    for (var image in images) {
      await _uploadService.addUpload(image.path);
    }

    _refreshUploads();
  }

  Future<void> _uploadAll() async {
    await _uploadService.uploadAll();
    _refreshUploads();
  }

  Future<void> _retryUpload(UploadItem item) async {
    await _uploadService.retryUpload(item);
    _refreshUploads();
  }

  Widget _buildUploadItem(UploadItem item) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ListTile(
        leading: _getStatusIcon(item.status),
        title: Text('File: ${item.filePath.split('/').last}'),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Status: ${item.status}'),
            if (item.status == 'uploading')
              LinearProgressIndicator(value: item.progress),
            if (item.status == 'error')
              Text('Error: ${item.error}', style: TextStyle(color: Colors.red)),
          ],
        ),
        trailing: item.status == 'error'
            ? IconButton(
                icon: Icon(Icons.refresh),
                onPressed: () => _retryUpload(item),
              )
            : null,
      ),
    );
  }

  Icon _getStatusIcon(String status) {
    switch (status) {
      case 'pending':
        return Icon(Icons.hourglass_empty, color: Colors.grey);
      case 'uploading':
        return Icon(Icons.cloud_upload, color: Colors.blue);
      case 'uploaded':
        return Icon(Icons.check_circle, color: Colors.green);
      case 'error':
        return Icon(Icons.error, color: Colors.red);
      default:
        return Icon(Icons.help);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Background Upload Demo'),
      ),
      body: ListView.builder(
        itemCount: _uploads.length,
        itemBuilder: (context, index) => _buildUploadItem(_uploads[index]),
      ),
      bottomNavigationBar: BottomAppBar(
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              ElevatedButton.icon(
                onPressed: _pickImages,
                icon: Icon(Icons.photo_library),
                label: Text('Select Photos'),
              ),
              ElevatedButton.icon(
                onPressed: _uploadAll,
                icon: Icon(Icons.cloud_upload),
                label: Text('Upload All'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
