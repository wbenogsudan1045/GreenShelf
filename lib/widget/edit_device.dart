import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/device_item.dart';
import '../theme/app_colors.dart';

class EditDevice extends StatefulWidget {
  final DeviceItem device;
  const EditDevice({super.key, required this.device});

  @override
  State<EditDevice> createState() => _EditDeviceState();
}

class _EditDeviceState extends State<EditDevice> {
  final _formKey = GlobalKey<FormState>();
  final _supabase = Supabase.instance.client;

  late TextEditingController _nameCtrl;
  late TextEditingController _ageCtrl;
  DateTime? _selectedDate;

  Uint8List? _displayBytes;
  String? _displayFileName;
  Uint8List? _attachmentBytes;
  String? _attachmentFileName;

  String _status = 'Working';
  String _category = 'Personal Electronics';
  List<String> statuses = ['Working', 'Broken', 'To be Recycled'];
  List<String> categories = [
    'Personal Electronics',
    'Computing & Office Equipment',
    'Entertainment & Media',
    'Household Appliances',
    'Batteries & Accessories',
    'Miscellaneous / Others',
  ];

  String? _currentImageUrl;
  int? _deviceImageId;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.device.name);
    _ageCtrl = TextEditingController(
      text: widget.device.ageInYears > 0
          ? widget.device.ageInYears.toString()
          : '',
    );
    _status = widget.device.status;
    _category = widget.device.category;
    _selectedDate = widget.device.dateBought;
    _loadDeviceImage();
  }

  Future<void> _loadDeviceImage() async {
    final res = await _supabase
        .from('device_images')
        .select()
        .eq('device_id', widget.device.id)
        .maybeSingle();

    if (res != null) {
      setState(() {
        _deviceImageId = res['id'];
        _currentImageUrl = res['image_url'];
      });
    } else {
      _currentImageUrl = widget.device.displayImageUrl;
    }
  }

  Future<void> _pickImage(bool isDisplay) async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.image,
        allowMultiple: false,
        withData: true,
      );
      if (result == null || result.files.isEmpty) return;
      final file = result.files.first;
      if (file.bytes == null) return;

      setState(() {
        if (isDisplay) {
          _displayBytes = file.bytes;
          _displayFileName = file.name;
        } else {
          _attachmentBytes = file.bytes;
          _attachmentFileName = file.name;
        }
      });
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("Error picking file: $e")));
    }
  }

  Future<String?> _uploadBytes(
      Uint8List bytes, String folder, String fileName) async {
    final user = _supabase.auth.currentUser;
    if (user == null) throw Exception("Not authenticated");
    final safeFileName =
        '${user.id}_${DateTime.now().millisecondsSinceEpoch}_$fileName';
    final path = '$folder/$safeFileName';
    await _supabase.storage
        .from('device_images_bucket')
        .uploadBinary(path, bytes);
    return _supabase.storage.from('device_images_bucket').getPublicUrl(path);
  }

  Future<void> _deleteImage() async {
    if (_deviceImageId == null && _currentImageUrl == null) return;
    try {
      await _supabase.from('device_images').delete().eq('id', _deviceImageId!);
      setState(() {
        _currentImageUrl = null;
        _displayBytes = null;
        _displayFileName = null;
      });
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text("Image removed")));
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("Error deleting image: $e")));
    }
  }

  /// 🔄 Logs full device snapshot into `device_updates`
  Future<void> _logDeviceSnapshot(Map<String, dynamic> newData) async {
    final user = _supabase.auth.currentUser;
    if (user == null) return;

    await _supabase.from('device_updates').insert({
      'device_id': widget.device.id,
      'user_id': user.id,
      'name': newData['name'],
      'status': newData['status'],
      'category': newData['category'],
      'date_bought': newData['date_bought'],
      'display_image_url': newData['display_image_url'],
      'age': newData['age'],
      'updated_at': DateTime.now().toIso8601String(),
    });
  }

  Future<void> _updateDevice() async {
    if (!_formKey.currentState!.validate()) return;
    try {
      String? imageUrl = _currentImageUrl;
      if (_displayBytes != null && _displayFileName != null) {
        imageUrl =
            await _uploadBytes(_displayBytes!, 'display', _displayFileName!);
      }

      final updatedData = {
        'name': _nameCtrl.text.trim(),
        'status': _status,
        'category': _category,
        'date_bought': _selectedDate?.toIso8601String(),
        'display_image_url': imageUrl,
        'age': int.tryParse(_ageCtrl.text.trim()) ?? 0,
      };

      final response = await _supabase
          .from('devices')
          .update(updatedData)
          .eq('id', widget.device.id)
          .select()
          .single();

      if (_attachmentBytes != null && _attachmentFileName != null) {
        final attachmentUrl =
            await _uploadBytes(_attachmentBytes!, 'attachment', _attachmentFileName!);
        if (_deviceImageId != null) {
          await _supabase
              .from('device_images')
              .update({'image_url': attachmentUrl})
              .eq('id', _deviceImageId!);
        } else {
          await _supabase.from('device_images').insert({
            'device_id': widget.device.id,
            'image_url': attachmentUrl,
          });
        }
      }

      await _logDeviceSnapshot(updatedData);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("✅ Device updated successfully!")),
        );
        Navigator.pop(context, DeviceItem.fromJson(response));
      }
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("Error updating device: $e")));
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
      initialDate: _selectedDate ?? DateTime.now(),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text("Edit Device"),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _nameCtrl,
                decoration: const InputDecoration(labelText: "Device Name"),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Enter device name' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _ageCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: "Age (years)"),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _status,
                decoration: const InputDecoration(labelText: "Status"),
                items: statuses
                    .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                    .toList(),
                onChanged: (v) => setState(() => _status = v!),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _category,
                decoration: const InputDecoration(labelText: "Category"),
                items: categories
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (v) => setState(() => _category = v!),
              ),
              const SizedBox(height: 12),
              InkWell(
                onTap: _pickDate,
                child: InputDecorator(
                  decoration: const InputDecoration(labelText: "Purchased Date"),
                  child: Text(
                    _selectedDate == null
                        ? 'Select date'
                        : _selectedDate!.toLocal().toString().split(' ')[0],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  ElevatedButton.icon(
                    onPressed: () => _pickImage(true),
                    icon: const Icon(Icons.image),
                    label: const Text("Replace Display Image"),
                  ),
                  if (_currentImageUrl != null)
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: _deleteImage,
                    ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  ElevatedButton.icon(
                    onPressed: () => _pickImage(false),
                    icon: const Icon(Icons.attach_file),
                    label: const Text("Replace Attachment"),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text("Cancel"),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: AppColors.ink),
          onPressed: _updateDevice,
          child: const Text("Save Changes"),
        ),
      ],
    );
  }
}
