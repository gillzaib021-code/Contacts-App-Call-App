
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:hive_ce/hive.dart';
import 'package:flutter_first_project/constants.dart';
import 'package:flutter_first_project/modal/friend_modal.dart';

class AddFriendScreen extends StatefulWidget {
  final FriendModal? friendModal;
  final int? index;

  const AddFriendScreen({super.key, this.friendModal, this.index});

  @override
  State<AddFriendScreen> createState() => _AddFriendScreenState();
}

class _AddFriendScreenState extends State<AddFriendScreen> {
  final _formKey = GlobalKey<FormState>();

  final nameCtrl = TextEditingController();
  final fatherCtrl = TextEditingController();
  final mobileCtrl = TextEditingController();
  final addressCtrl = TextEditingController();
  final descCtrl = TextEditingController();
  Uint8List? realImage;

  @override
  void initState() {
    super.initState();
    if (widget.friendModal != null) {
      nameCtrl.text = widget.friendModal!.name ?? '';
      fatherCtrl.text = widget.friendModal!.father ?? '';
      mobileCtrl.text = widget.friendModal!.mobile ?? '';
      addressCtrl.text = widget.friendModal!.address ?? '';
      descCtrl.text = widget.friendModal!.discription ?? '';
      realImage = widget.friendModal!.image;
    }
  }

  Future<void> pickFriendImage(ImageSource source) async {
    final image = await ImagePicker().pickImage(source: source);
    if (image == null) return;
    final bytes = await image.readAsBytes();
    setState(() => realImage = bytes);
  }

  void _showImagePicker() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        height: 120,
        color: Colors.white,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _pickerOption(Icons.camera_alt, "Camera", ImageSource.camera),
            _pickerOption(Icons.photo, "Gallery", ImageSource.gallery),
          ],
        ),
      ),
    );
  }

  Widget _pickerOption(IconData icon, String label, ImageSource source) {
    return InkWell(
      onTap: () async {
        Navigator.pop(context);
        await pickFriendImage(source);
      },
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 35, color: Colors.green),
          Text(label),
        ],
      ),
    );
  }

  Future<void> _saveFriend() async {
    final box = await Hive.openBox<FriendModal>(Constants().friendbox);

    final friend = FriendModal(
      realImage,
      nameCtrl.text.trim(),
      fatherCtrl.text.trim(),
      mobileCtrl.text.trim(),
      addressCtrl.text.trim(),
      descCtrl.text.trim(),
    );

    if (widget.index == null) {
      await box.add(friend);
    } else {
      await box.putAt(widget.index!, friend);
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Friend saved successfully!')),
    );
    Navigator.pop(context);
  }

  String? _validatePhone(String? value) {
    if (value == null || value.isEmpty) return 'Enter phone number';
    if (value.length != 11) return 'Must be 11 digits';
    if (!value.startsWith('03')) return 'Must start with 03';
    return null;
  }

  String? _validateField(String? value, String label) {
    if (value == null || value.trim().isEmpty) return 'Enter $label';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Friend'),
        backgroundColor: Colors.green,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              GestureDetector(
                onTap: _showImagePicker,
                child: CircleAvatar(
                  radius: 55,
                  backgroundImage:
                      realImage != null ? MemoryImage(realImage!) : null,
                  backgroundColor: Colors.green.shade200,
                  child: realImage == null
                      ? const Icon(Icons.add_a_photo,
                          color: Colors.white, size: 35)
                      : null,
                ),
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: nameCtrl,
                decoration: _inputDecoration('Enter Name', Icons.person),
                validator: (v) => _validateField(v, 'name'),
              ),
              const SizedBox(height: 15),
              TextFormField(
                controller: fatherCtrl,
                decoration:
                    _inputDecoration('Enter Father Name', Icons.person_outline),
                validator: (v) => _validateField(v, 'father name'),
              ),
              const SizedBox(height: 15),
              TextFormField(
                controller: mobileCtrl,
                decoration: _inputDecoration('Enter Mobile (03xxxxxxxxx)', Icons.phone),
                keyboardType: TextInputType.phone,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                validator: _validatePhone,
              ),
              const SizedBox(height: 15),
              TextFormField(
                controller: addressCtrl,
                decoration: _inputDecoration('Enter Address', Icons.home),
                validator: (v) => _validateField(v, 'address'),
              ),
              const SizedBox(height: 15),
              TextFormField(
                controller: descCtrl,
               decoration: InputDecoration(
               hintText: 'Enter Description',
              prefixIcon: Padding(
                padding: const EdgeInsets.only(bottom: 70),
                child: const Icon(Icons.message, color: Colors.green),
              ), // icon start me
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              filled: true,
              fillColor: Colors.white,
              ),
                maxLines: 4,
                validator: (v) => _validateField(v, 'description'),
              ),
              const SizedBox(height: 25),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: () {
                    if (_formKey.currentState!.validate()) {
                      _saveFriend();
                    }
                  },
                  icon: const Icon(Icons.save, color: Colors.white),
                  label: const Text(
                    'Save Friend',
                    style: TextStyle(color: Colors.white, fontSize: 18),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint, IconData icon) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: Icon(icon, color: Colors.green),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      filled: true,
      fillColor: Colors.white,
    );
  }
}
