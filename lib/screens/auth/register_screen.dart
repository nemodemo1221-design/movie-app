import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movie_app/core/constants/app_colors.dart';
import 'package:movie_app/core/constants/assets_manager.dart';
import 'package:movie_app/core/routes/routes_manager.dart';
import 'package:movie_app/core/utils/app_validators.dart';
import 'package:movie_app/core/widgets/custom_elevated_button.dart';
import 'package:movie_app/core/widgets/custom_text_form_field.dart';
import 'package:movie_app/core/widgets/language_switch.dart';
import 'package:movie_app/cubits/app_cubits.dart';
import 'package:movie_app/cubits/profile_cubit.dart';
import 'package:movie_app/cubits/profile_state.dart';
import 'package:movie_app/models/profile_data.dart';

class RegisterScreen extends StatefulWidget {
  static const String routeName = '/register';

  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();
  final TextEditingController _phoneController = TextEditingController();

  static const List<String> _avatars = ProfileData.availableAvatars;

  late final PageController _avatarPageController;
  int _selectedAvatarIndex = 1;

  @override
  void initState() {
    super.initState();
    _avatarPageController = PageController(
      viewportFraction: 0.36,
      initialPage: _selectedAvatarIndex,
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _phoneController.dispose();
    _avatarPageController.dispose();
    super.dispose();
  }

  Future<void> _onCreateAccountPressed() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final cubit = AppCubits.maybeProfile(context);
    if (cubit == null) return;

    final success = await cubit.registerWithEmail(
      name: _nameController.text.trim(),
      email: _emailController.text.trim(),
      password: _passwordController.text,
      phone: _phoneController.text.trim(),
      avatarPath: _avatars[_selectedAvatarIndex],
    );
    if (!mounted) return;

    if (success) {
      Navigator.of(context).pushNamedAndRemoveUntil(
        RoutesManager.home,
        (route) => false,
      );
    } else {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              cubit.state.errorMessage ?? 'Unable to create account.',
            ),
            backgroundColor: AppColors.red,
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final profileCubit = AppCubits.maybeProfile(context);

    return Scaffold(
      backgroundColor: AppColors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(
            Icons.arrow_back,
            color: AppColors.yellow,
          ),
        ),
        title: const Text(
          'Register',
          style: TextStyle(
            color: AppColors.yellow,
            fontSize: 18,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 8),
                SizedBox(
                  height: 155,
                  child: PageView.builder(
                    controller: _avatarPageController,
                    itemCount: _avatars.length,
                    onPageChanged: (index) {
                      setState(() {
                        _selectedAvatarIndex = index;
                      });
                    },
                    itemBuilder: (context, index) {
                      final isSelected = index == _selectedAvatarIndex;
                      return GestureDetector(
                        onTap: () {
                          _avatarPageController.animateToPage(
                            index,
                            duration: const Duration(milliseconds: 250),
                            curve: Curves.easeOut,
                          );
                        },
                        child: Center(
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 250),
                            curve: Curves.easeOut,
                            width: isSelected ? 148 : 92,
                            height: isSelected ? 148 : 92,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                            ),
                            child: ClipOval(
                              child: Image.asset(
                                _avatars[index],
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 8),
                const Center(
                  child: Text(
                    'Avatar',
                    style: TextStyle(
                      color: AppColors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                CustomTextFormField(
                  controller: _nameController,
                  hintText: 'Name',
                  prefixIconPath: AssetsManager.nameLogo,
                  keyboardType: TextInputType.name,
                  validator: AppValidators.validateName,
                ),
                const SizedBox(height: 18),
                CustomTextFormField(
                  controller: _emailController,
                  hintText: 'Email',
                  prefixIconPath: AssetsManager.emailLogo,
                  keyboardType: TextInputType.emailAddress,
                  validator: AppValidators.validateEmail,
                ),
                const SizedBox(height: 18),
                CustomTextFormField(
                  controller: _passwordController,
                  hintText: 'Password',
                  prefixIconPath: AssetsManager.passwordLogo,
                  isPassword: true,
                  validator: AppValidators.validatePassword,
                ),
                const SizedBox(height: 18),
                CustomTextFormField(
                  controller: _confirmPasswordController,
                  hintText: 'Confirm Password',
                  prefixIconPath: AssetsManager.passwordLogo,
                  isPassword: true,
                  validator: (value) => AppValidators.validateConfirmPassword(
                    value,
                    _passwordController.text,
                  ),
                ),
                const SizedBox(height: 18),
                CustomTextFormField(
                  controller: _phoneController,
                  hintText: 'Phone Number',
                  prefixIconPath: AssetsManager.phoneLogo,
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.done,
                  validator: AppValidators.validatePhone,
                  onFieldSubmitted: (_) => _onCreateAccountPressed(),
                ),
                const SizedBox(height: 24),
                if (profileCubit != null)
                  BlocBuilder<ProfileCubit, ProfileState>(
                    builder: (context, state) {
                      return CustomElevatedButton(
                        text: 'Create Account',
                        isLoading: state.isLoading,
                        onPressed: _onCreateAccountPressed,
                      );
                    },
                  )
                else
                  CustomElevatedButton(
                    text: 'Create Account',
                    onPressed: _onCreateAccountPressed,
                  ),
                const SizedBox(height: 18),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      'Already Have Account ? ',
                      style: TextStyle(
                        color: AppColors.white,
                        fontSize: 14,
                      ),
                    ),
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: const Text(
                        'Login',
                        style: TextStyle(
                          color: AppColors.yellow,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                const Center(
                  child: LanguageSwitch(),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
