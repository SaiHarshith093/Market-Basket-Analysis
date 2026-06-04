import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import '../services/app_state.dart';
import '../constants/app_constants.dart';
import '../widgets/loading_overlay.dart';
import '../models/analysis_result.dart';
import '../models/association_rule.dart';
import 'analysis_result_screen.dart';

class UploadScreen extends StatefulWidget {
  const UploadScreen({super.key});

  @override
  State<UploadScreen> createState() => _UploadScreenState();
}

class _UploadScreenState extends State<UploadScreen> {
  PlatformFile? _selectedFile;
  bool _isUploading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Upload Data'),
        backgroundColor: const Color(AppConstants.primaryColor),
        foregroundColor: Colors.white,
      ),
      body: LoadingOverlay(
        isLoading: _isUploading,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppConstants.defaultPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildUploadSection(),
              const SizedBox(height: 24),
              _buildFileInfo(),
              const SizedBox(height: 24),
              _buildUploadButton(),
              const SizedBox(height: 24),
              _buildInstructions(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildUploadSection() {
    return Card(
      elevation: 4,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Icon(
              Icons.cloud_upload,
              size: 64,
              color: _selectedFile != null 
                  ? const Color(AppConstants.successColor)
                  : const Color(AppConstants.primaryColor),
            ),
            const SizedBox(height: 16),
            Text(
              _selectedFile != null ? 'File Selected' : 'Select CSV File',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _selectedFile != null 
                  ? 'Tap to select a different file'
                  : 'Choose a CSV file containing transaction data',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _selectFile,
                    icon: const Icon(Icons.folder_open),
                    label: Text(_selectedFile != null ? 'Change File' : 'Select File'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(AppConstants.primaryColor),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    ),
                  ),
                ),
                if (kIsWeb) ...[
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _useDemoData,
                      icon: const Icon(Icons.play_arrow),
                      label: const Text('Demo Data'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(AppConstants.secondaryColor),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFileInfo() {
    if (_selectedFile == null) return const SizedBox.shrink();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'File Information',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            _buildInfoRow('File Name', _selectedFile!.name),
            _buildInfoRow('File Size', _formatFileSize(_selectedFile!.size)),
            _buildInfoRow('File Type', _getFileExtension(_selectedFile!.name)),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(color: Colors.grey[700]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUploadButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _selectedFile != null ? _uploadFile : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(AppConstants.secondaryColor),
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppConstants.buttonRadius),
          ),
        ),
        child: const Text(
          'Start Analysis',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  Widget _buildInstructions() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'File Format Instructions',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Your CSV file should contain transaction data with the following format:',
              style: TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text(
                'transaction_id,customer_id,items\n'
                '1,CUST001,"Bread,Milk,Butter"\n'
                '2,CUST002,"Milk,Eggs"\n'
                '3,CUST003,"Bread,Butter,Jam"',
                style: TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 12,
                ),
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              '• Each row represents one transaction\n'
              '• Items should be comma-separated within quotes\n'
              '• Maximum file size: 10MB\n'
              '• Supported formats: CSV, XLSX, XLS',
              style: TextStyle(fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _selectFile() async {
    try {
      // For web, we don't need storage permission
      if (!kIsWeb) {
        final status = await Permission.storage.request();
        if (!status.isGranted) {
          _showErrorDialog('Storage permission is required to select files');
          return;
        }
      }

      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['csv', 'xlsx', 'xls'],
        allowMultiple: false,
      );

      if (result != null) {
        setState(() {
          _selectedFile = result.files.first;
        });
      }
    } catch (e) {
      _showErrorDialog('Error selecting file: $e');
    }
  }

  Future<void> _useDemoData() async {
    setState(() {
      _isUploading = true;
    });

    try {
      final appState = Provider.of<AppState>(context, listen: false);
      
      // Create demo analysis result
      final demoRules = <AssociationRule>[
        AssociationRule(
          antecedents: ['Bread', 'Butter'],
          consequents: ['Milk'],
          support: 0.15,
          confidence: 0.85,
          lift: 1.42,
          description: 'Customers who buy Bread and Butter often also buy Milk',
        ),
        AssociationRule(
          antecedents: ['Milk'],
          consequents: ['Bread'],
          support: 0.25,
          confidence: 0.75,
          lift: 1.25,
          description: 'Customers who buy Milk often also buy Bread',
        ),
        AssociationRule(
          antecedents: ['Eggs'],
          consequents: ['Butter'],
          support: 0.10,
          confidence: 0.60,
          lift: 1.20,
          description: 'Customers who buy Eggs often also buy Butter',
        ),
      ];

      final demoResult = AnalysisResult(
        id: 'demo_${DateTime.now().millisecondsSinceEpoch}',
        fileName: 'demo_transactions.csv',
        createdAt: DateTime.now(),
        totalTransactions: 20,
        uniqueItems: 6,
        rules: demoRules,
        metrics: {
          'processing_time': 0.5,
          'algorithm': 'Apriori',
          'min_support': 0.1,
          'min_confidence': 0.5,
          'rules_found': 3
        },
        status: 'completed',
      );

      // Simulate API call delay
      await Future.delayed(const Duration(seconds: 2));
      
      // Add to analysis history
      appState.analysisHistory.insert(0, demoResult);
      
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => const AnalysisResultScreen(),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        _showErrorDialog('Demo failed: $e');
      }
    } finally {
      if (mounted) {
        setState(() {
          _isUploading = false;
        });
      }
    }
  }

  Future<void> _uploadFile() async {
    if (_selectedFile == null) return;

    setState(() {
      _isUploading = true;
    });

    try {
      final appState = Provider.of<AppState>(context, listen: false);
      await appState.uploadAndAnalyzeFile(_selectedFile!);
      
      if (mounted) {
        // Check if we have analysis results
        if (appState.analysisHistory.isNotEmpty) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => const AnalysisResultScreen(),
            ),
          );
        } else {
          _showErrorDialog('No analysis results found. Please try again.');
        }
      }
    } catch (e) {
      if (mounted) {
        _showErrorDialog('Upload failed: $e');
      }
    } finally {
      if (mounted) {
        setState(() {
          _isUploading = false;
        });
      }
    }
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Error'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  String _formatFileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  String _getFileExtension(String fileName) {
    return fileName.split('.').last.toUpperCase();
  }
}
