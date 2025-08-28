// User profile page with update functionality.
//-----------------------------------------------------------------------------
import 'package:flutter/material.dart';
import 'package:mini_ecommerce_app/model/user_profile.dart';
import 'package:mini_ecommerce_app/services/firestore_services.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image_cropper/image_cropper.dart';
import 'dart:io';

import '../notifiers/auth_notifier.dart';


class ProfileScreen extends StatefulWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  _ProfileScreenState createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final FirestoreService _firestoreService = FirestoreService();
  UserProfile? _userProfile;
  final TextEditingController _nameController = TextEditingController();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _fetchUserProfile();
  }

  Future<void> _fetchUserProfile() async {
    final authNotifier = Provider.of<AuthNotifier>(context, listen: false);
    if (authNotifier.currentUser != null) {
      final profile = await _firestoreService.getUserProfile(authNotifier.currentUser!.uid);
      setState(() {
        _userProfile = profile;
        _nameController.text = profile?.name ?? '';
      });
    }
  }

  Future<void> _updateProfile() async {
    final authNotifier = Provider.of<AuthNotifier>(context, listen: false);
    if (authNotifier.currentUser != null) {
      final newProfile = UserProfile(
        uid: authNotifier.currentUser!.uid,
        name: _nameController.text.trim(),
        email: authNotifier.currentUser!.email ?? '',
        profileImageUrl: _userProfile?.profileImageUrl,
      );
      await _firestoreService.setUserProfile(newProfile);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile updated successfully!')),
      );
    }
  }

  Future<void> _pickAndCropImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? pickedFile = await picker.pickImage(source: ImageSource.gallery);
    
    if (pickedFile != null) {
      final croppedFile = await ImageCropper().cropImage(
        sourcePath: pickedFile.path,
        aspectRatio: const CropAspectRatio(ratioX: 1, ratioY: 1),
        uiSettings: [
          AndroidUiSettings(
            toolbarTitle: 'Crop Image',
            toolbarColor: Colors.blue,
            toolbarWidgetColor: Colors.white,
            initAspectRatio: CropAspectRatioPreset.square,
            lockAspectRatio: true,
          ),
          IOSUiSettings(
            title: 'Crop Image',
          ),
        ],
      );

      if (croppedFile != null) {
        // TODO: Upload image to Firebase Storage and update profile
        // This requires Firebase Storage setup and implementation
        print('Cropped image path: ${croppedFile.path}');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: _userProfile == null
            ? const Center(child: CircularProgressIndicator())
            : Column(
                children: [
                  GestureDetector(
                    onTap: _pickAndCropImage,
                    child: CircleAvatar(
                      radius: 60,
                      backgroundImage: _userProfile?.profileImageUrl != null
                          ? NetworkImage(_userProfile!.profileImageUrl!)
                          : null,
                      child: _userProfile?.profileImageUrl == null
                          ? const Icon(Icons.person, size: 60)
                          : null,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text('Email: ${_userProfile?.email ?? 'N/A'}', style: const TextStyle(fontSize: 16)),
                  const SizedBox(height: 20),
                  TextField(
                    controller: _nameController,
                    decoration: const InputDecoration(labelText: 'Name'),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: _updateProfile,
                    child: const Text('Update Profile'),
                  ),
                ],
              ),
      ),
    );
  }
}
