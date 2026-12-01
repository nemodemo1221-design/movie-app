import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:movie_app/core/constants/app_colors.dart';
import 'package:movie_app/core/constants/assets_manager.dart';
import 'package:movie_app/core/routes/routes_manager.dart';
import 'package:movie_app/core/services/toaster.dart';
import 'package:movie_app/core/utils/app_validators.dart';
import 'package:movie_app/cubits/app_cubits.dart';
import 'package:movie_app/di/injection.dart';
import 'package:movie_app/models/profile_data.dart';
import 'package:movie_app/screens/profile/widgets/avatar_picker_sheet.dart';
import 'package:movie_app/screens/profile/widgets/profile_action_button.dart';
import 'package:movie_app/screens/profile/widgets/profile_text_field.dart';

class UpdateProfileScreen extends StatefulWidget {
  static const String routeName = '/update-profile';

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
  bool _isSaving = false;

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

  Future<void> _submitUpdate() async {
    if (_isSaving) return;
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _isSaving = true);

    final trimmedName = _nameController.text.trim();
    final trimmedPhone = _phoneController.text.trim();

    await AppCubits.maybeProfile(context)?.updateProfile(
      name: trimmedName,
      phone: trimmedPhone,
      avatarPath: _selectedAvatarPath,
    );
    if (!mounted) return;

    setState(() => _isSaving = false);

    final updated = widget.profileData.copyWith(
      name: trimmedName,
      phone: trimmedPhone,
      avatarPath: _selectedAvatarPath,
    );

    if (getIt.isRegistered<Toaster>() &&
        getIt<Toaster>().messengerKey.currentState != null) {
      Navigator.of(context).pop(updated);
      getIt<Toaster>().showSuccess('Profile updated successfully');
      return;
    }

    final messenger = ScaffoldMessenger.maybeOf(context);
    Navigator.of(context).pop(updated);
    messenger
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Profile updated successfully'),
          backgroundColor: AppColors.green,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  Future<void> _deleteAccount() async {
    final cubit = AppCubits.maybeProfile(context);
    if (cubit == null) {
      Navigator.of(context).pushNamedAndRemoveUntil(
        RoutesManager.login,
        (route) => false,
      );
      return;
    }

    final deleted = await cubit.deleteAccount();
    if (!mounted) return;

    if (deleted) {
      Navigator.of(context).pushNamedAndRemoveUntil(
        RoutesManager.login,
        (route) => false,
      );
    } else {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              cubit.state.errorMessage ?? 'Unable to delete account.',
            ),
            backgroundColor: AppColors.red,
          ),
        );
    }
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
          icon: const Icon(Icons.arrow_back, color: AppColors.yellow),
        ),
        title: const Text(
          'Update Profile',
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
                        prefixIcon: const Icon(
                          Icons.account_box,
                          color: AppColors.white,
                          size: 26,
                        ),
                        validator: AppValidators.validateName,
                      ),
                      const SizedBox(height: 18),
                      ProfileTextField(
                        controller: _phoneController,
                        hintText: 'Phone Number',
                        keyboardType: TextInputType.phone,
                        prefixIcon: SvgPicture.asset(
                          AssetsManager.phoneLogo,
                          width: 22,
                          height: 22,
                          colorFilter: const ColorFilter.mode(
                            AppColors.white,
                            BlendMode.srcIn,
                          ),
                        ),
                        validator: _validateOptionalPhone,
                      ),
                      const SizedBox(height: 12),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: TextButton(
                          onPressed: () {
                            Navigator.of(context).pushNamed(
                              RoutesManager.forgetPassword,
                            );
                          },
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
                        onPressed: _isSaving ? null : _deleteAccount,
                      ),
                      const SizedBox(height: 16),
                      ProfileActionButton(
                        label: _isSaving ? 'Updating...' : 'Update Data',
                        backgroundColor: AppColors.yellow,
                        foregroundColor: AppColors.black,
                        height: 56,
                        onPressed: _isSaving ? null : _submitUpdate,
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

  String? _validateOptionalPhone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return null;
    }
    return AppValidators.validatePhone(value);
  }
}
