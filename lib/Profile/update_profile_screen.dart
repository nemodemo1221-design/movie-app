import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:movie_app/Profile/Profile_data.dart';
import 'package:movie_app/Profile/widgets/avatar_picker_sheet.dart';
import 'package:movie_app/Profile/widgets/profile_action_button.dart';
import 'package:movie_app/Profile/widgets/profile_text_field.dart';
import 'package:movie_app/colors/app_colors.dart';

class UpdateProfileScreen extends StatefulWidget {
  final ProfileData profileData;

  const UpdateProfileScreen({
    super.key,
    this.profileData = ProfileData.initial,
  });

  @override
  State<UpdateProfileScreen> createState() => _UpdateProfileScreenState();
}

class _UpdateProfileScreenState extends State<UpdateProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late String _selectedAvatarPath;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.profileData.name);
    _phoneController = TextEditingController(text: widget.profileData.phone);
    _selectedAvatarPath = widget.profileData.avatarPath;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _pickAvatar() async {
    final chosenAvatar = await AvatarPickerSheet.show(
      context,
      selectedAvatar: _selectedAvatarPath,
    );
    if (chosenAvatar != null && mounted) {
      setState(() {
        _selectedAvatarPath = chosenAvatar;
      });
    }
  }

  void _submitUpdate() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final updated = widget.profileData.copyWith(
      name: _nameController.text.trim(),
      phone: _phoneController.text.trim(),
      avatarPath: _selectedAvatarPath,
    );
    Navigator.of(context).pop(updated);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.black,
      appBar: AppBar(
        backgroundColor: AppColors.black,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          onPressed: () => Navigator.of(context).maybePop(),
          icon: Icon(Icons.arrow_back, color: AppColors.yellow),
        ),
        title: Text(
          'Pick Avatar',
          style: TextStyle(
            color: AppColors.yellow,
            fontSize: 16,
            fontWeight: FontWeight.w400,
          ),
        ),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: CustomScrollView(
            slivers: [
              SliverFillRemaining(
                hasScrollBody: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 24, 16, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: GestureDetector(
                          onTap: _pickAvatar,
                          child: ClipOval(
                            child: Image.asset(
                              _selectedAvatarPath,
                              width: 150,
                              height: 150,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 32),
                      ProfileTextField(
                        controller: _nameController,
                        hintText: 'Name',
                        prefixIcon: Icon(
                          Icons.account_box,
                          color: AppColors.white,
                          size: 26,
                        ),
                        validator: _validateRequired('Please enter your name'),
                      ),
                      const SizedBox(height: 18),
                      ProfileTextField(
                        controller: _phoneController,
                        hintText: 'Phone Number',
                        keyboardType: TextInputType.phone,
                        prefixIcon: SvgPicture.asset(
                          'assets/images/phone-logo.svg',
                          width: 22,
                          height: 22,
                          colorFilter: ColorFilter.mode(
                            AppColors.white,
                            BlendMode.srcIn,
                          ),
                        ),
                        validator: _validateRequired(
                          'Please enter your phone number',
                        ),
                      ),
                      const SizedBox(height: 12),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: TextButton(
                          onPressed: () {},
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              vertical: 8,
                              horizontal: 4,
                            ),
                            foregroundColor: AppColors.white,
                          ),
                          child: const Text(
                            'Reset Password',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ),
                      ),
                      const Spacer(),
                      const SizedBox(height: 24),
                      ProfileActionButton(
                        label: 'Delete Account',
                        backgroundColor: AppColors.red,
                        foregroundColor: AppColors.white,
                        height: 56,
                        onPressed: () {},
                      ),
                      const SizedBox(height: 16),
                      ProfileActionButton(
                        label: 'Update Data',
                        backgroundColor: AppColors.yellow,
                        foregroundColor: AppColors.black,
                        height: 56,
                        onPressed: _submitUpdate,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String? Function(String?) _validateRequired(String message) {
    return (value) {
      if (value == null || value.trim().isEmpty) {
        return message;
      }
      return null;
    };
  }
}
