// ignore: unused_import
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../theme/app_colors.dart';
import '../models/device_item.dart';

class AddDeviceButton extends StatelessWidget {
  final VoidCallback onPressed;
  const AddDeviceButton({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      bottom: 24,
      right: 24,
      child: FloatingActionButton(
        backgroundColor: AppColors.blush,
        onPressed: onPressed,
        shape: const CircleBorder(),
        child: const Icon(Icons.add, size: 28, color: Colors.white),
      ),
    );
  }
}

class AddDeviceModal extends StatefulWidget {
  final void Function(DeviceItem) onAddDevice;
  const AddDeviceModal({super.key, required this.onAddDevice});

  @override
  State<AddDeviceModal> createState() => _AddDeviceModalState();
}

class _AddDeviceModalState extends State<AddDeviceModal> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameCtrl = TextEditingController();
  final TextEditingController _ageCtrl = TextEditingController();
  DateTime? _selectedDate;

  // Image & file data
  Uint8List? _displayBytes;
  String? _displayFileName;

  Uint8List? _attachmentBytes;
  String? _attachmentFileName;

  String _status = 'Working';
  String _category = 'Personal Electronics';

  final List<String> statuses = ['Working', 'Broken', 'To be Recycled'];
  final List<String> categories = [
    'Personal Electronics',
    'Computing & Office Equipment',
    'Entertainment & Media',
    'Household Appliances',
    'Batteries & Accessories',
    'Miscellaneous / Others',
  ];

  final supabase = Supabase.instance.client;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _ageCtrl.dispose();
    super.dispose();
  }

  // Image picker for both display & attachment
  Future<void> _pickImage(bool isDisplay) async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.image,
        allowMultiple: false,
        withData: true,
      );
      if (result == null || result.files.single.bytes == null) return;

      setState(() {
        if (isDisplay) {
          _displayBytes = result.files.single.bytes;
          _displayFileName = result.files.single.name;
        } else {
          _attachmentBytes = result.files.single.bytes;
          _attachmentFileName = result.files.single.name;
        }
      });
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error selecting image: $e')));
    }
  }

  /// Uploads binary data to Supabase Storage and returns public URL.
  Future<String?> _uploadBytes(
    Uint8List bytes,
    String folder,
    String fileName,
  ) async {
    final user = supabase.auth.currentUser;
    if (user == null) throw Exception("Not authenticated");

    final safeFileName =
        '${user.id}_${DateTime.now().millisecondsSinceEpoch}_$fileName';
    final path = '$folder/$safeFileName';

    await supabase.storage
        .from('device_images_bucket')
        .uploadBinary(path, bytes);
    final url = supabase.storage
        .from('device_images_bucket')
        .getPublicUrl(path);
    return url;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final user = supabase.auth.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('You must be logged in')));
      return;
    }

    try {
      // Upload display image to storage, get URL
      String? displayUrl;
      if (_displayBytes != null && _displayFileName != null) {
        displayUrl = await _uploadBytes(
          _displayBytes!,
          'display',
          _displayFileName!,
        );
      }

      // Insert device row, with display image URL
      final deviceInsert = await supabase
          .from('devices')
          .insert({
            'name': _nameCtrl.text.trim(),
            'age': int.tryParse(_ageCtrl.text.trim()) ?? 0,
            'status': _status,
            'category': _category,
            'user_id': user.id,
            'date_bought': _selectedDate?.toIso8601String(),
            'display_image_url': displayUrl,
          })
          .select()
          .single();

      final deviceId = deviceInsert['id'] as int;

      // Upload attachment and insert device_images row
      if (_attachmentBytes != null && _attachmentFileName != null) {
        final attachmentUrl = await _uploadBytes(
          _attachmentBytes!,
          'attachment',
          _attachmentFileName!,
        );
        await supabase.from('device_images').insert({
          'device_id': deviceId,
          'image_url': attachmentUrl,
        });
      }

      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('✅ Device added successfully!')),
      );
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error adding device: $e')));
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
      initialDate: DateTime.now(),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text("Add Device"),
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
                  decoration: const InputDecoration(
                    labelText: "Purchased Date",
                  ),
                  child: Text(
                    _selectedDate == null
                        ? 'Select date'
                        : _selectedDate!.toLocal().toString().split(' ')[0],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              // === Image Upload Section ===
              Row(
                children: [
                  ElevatedButton.icon(
                    onPressed: () => _pickImage(true),
                    icon: const Icon(Icons.image),
                    label: const Text("Select Display Image"),
                  ),
                  const SizedBox(width: 8),
                  if (_displayFileName != null)
                    Expanded(
                      child: Text(
                        _displayFileName!,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                ],
              ),
              if (_displayBytes != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8.0),
                  child: Image.memory(
                    _displayBytes!,
                    height: 100,
                    fit: BoxFit.cover,
                  ),
                ),
              const SizedBox(height: 16),
              Row(
                children: [
                  ElevatedButton.icon(
                    onPressed: () => _pickImage(false),
                    icon: const Icon(Icons.attach_file),
                    label: const Text("Add Attachment"),
                  ),
                  const SizedBox(width: 8),
                  if (_attachmentFileName != null)
                    Expanded(
                      child: Text(
                        _attachmentFileName!,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 12),
                      ),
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
          style: ElevatedButton.styleFrom(backgroundColor: AppColors.blush),
          onPressed: _submit,
          child: const Text("Add Device"),
        ),
      ],
    );
  }
}
