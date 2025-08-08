import 'dart:io';
import 'package:app_carefacility/database/database_helper.dart';
import 'package:app_carefacility/database/model/LocationModel.dart';
import 'package:app_carefacility/database/model/ReportModel.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

class CreateEditReportScreen extends StatefulWidget {
  final ReportModel? report;
  const CreateEditReportScreen({super.key, this.report});

  @override
  State<CreateEditReportScreen> createState() => _CreateEditReportScreenState();
}

class _CreateEditReportScreenState extends State<CreateEditReportScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _descController;

  final DatabaseHelper _dbHelper = DatabaseHelper();
  late Future<List<LocationModel>> _locationsFuture;
  int? _selectedLocationId;
  File? _imageFile;
  String? _networkImageUrl;
  bool _isLoading = false;
  bool get _isEditMode => widget.report != null;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: _isEditMode ? widget.report!.titleReport : '');
    _descController = TextEditingController(text: _isEditMode ? widget.report!.descReport : '');
    _selectedLocationId = _isEditMode ? widget.report!.locationReport?.idLocation : null;
    _networkImageUrl = _isEditMode ? widget.report!.imageReport : null;
    _locationsFuture = _dbHelper.locationService.getAllLocations();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final status = await Permission.photos.request();
    if (status.isGranted) {
      final pickedFile = await ImagePicker().pickImage(source: ImageSource.gallery);
      if (pickedFile != null) setState(() => _imageFile = File(pickedFile.path));
    } else if (status.isPermanentlyDenied) {
      openAppSettings();
    } else {
      _showError('Izin akses galeri ditolak.');
    }
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedLocationId == null) {
      _showError('Silakan pilih lokasi laporan.');
      return;
    }
    setState(() => _isLoading = true);
    try {
      if (_isEditMode) {
        await _dbHelper.reportService.updateReport(
          reportId: widget.report!.idReport,
          title: _titleController.text,
          description: _descController.text,
          imageFile: _imageFile,
        );
      } else {
        await _dbHelper.reportService.createReport(
          title: _titleController.text,
          description: _descController.text,
          idLocation: _selectedLocationId!,
          imageFile: _imageFile,
        );
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Laporan berhasil ${_isEditMode ? 'diperbarui' : 'dikirim'}!'),
          backgroundColor: Colors.green,
        ));
        Navigator.of(context).pop(true);
      }
    } catch (e) {
      _showError(e.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showError(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message), backgroundColor: Colors.red));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEditMode ? 'Edit Laporan' : 'Buat Laporan Baru')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(controller: _titleController, decoration: const InputDecoration(labelText: 'Judul Laporan', border: OutlineInputBorder()), validator: (v) => v!.isEmpty ? 'Judul tidak boleh kosong' : null),
              const SizedBox(height: 16),
              _buildLocationDropdown(),
              const SizedBox(height: 16),
              TextFormField(controller: _descController, decoration: const InputDecoration(labelText: 'Deskripsi Detail', border: OutlineInputBorder()), maxLines: 5, validator: (v) => v!.isEmpty ? 'Deskripsi tidak boleh kosong' : null),
              const SizedBox(height: 16),
              _buildImagePicker(),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _isLoading ? null : _submitForm,
                style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
                child: _isLoading ? const CircularProgressIndicator(color: Colors.white) : Text(_isEditMode ? 'Simpan Perubahan' : 'Kirim Laporan'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLocationDropdown() {
    return FutureBuilder<List<LocationModel>>(
      future: _locationsFuture,
      builder: (context, snapshot) {
        if(snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
        if(snapshot.hasError) return Text('Error memuat lokasi: ${snapshot.error}');
        final locations = snapshot.data ?? [];
        return DropdownButtonFormField<int>(
          value: _selectedLocationId,
          hint: const Text('Pilih Lokasi Kerusakan'),
          decoration: const InputDecoration(border: OutlineInputBorder()),
          items: locations.map((loc) => DropdownMenuItem<int>(value: loc.idLocation, child: Text(loc.nameLocation))).toList(),
          onChanged: (value) => setState(() => _selectedLocationId = value),
          validator: (value) => value == null ? 'Lokasi harus dipilih' : null,
        );
      },
    );
  }

  Widget _buildImagePicker() {
    return Column(
      children: [
        Container(
          height: 200,
          width: double.infinity,
          decoration: BoxDecoration(border: Border.all(color: Colors.grey), borderRadius: BorderRadius.circular(8)),
          child: _imageFile != null
              ? ClipRRect(borderRadius: BorderRadius.circular(8), child: Image.file(_imageFile!, fit: BoxFit.cover))
              : (_networkImageUrl != null
              ? ClipRRect(borderRadius: BorderRadius.circular(8), child: Image.network(_networkImageUrl!, fit: BoxFit.cover, errorBuilder: (c, e, s) => const Icon(Icons.error)))
              : const Center(child: Icon(Icons.image_outlined, size: 50, color: Colors.grey))),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: _pickImage,
          icon: const Icon(Icons.photo_library_outlined),
          label: const Text('Pilih dari Galeri'),
        ),
      ],
    );
  }
}
