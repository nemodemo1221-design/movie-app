import 'package:flutter/material.dart';
import 'package:movie_app/colors/app_colors.dart';
import 'package:movie_app/core/utils/app_validators.dart';
import 'package:movie_app/core/widgets/custom_elevated_button.dart';
import 'package:movie_app/core/widgets/custom_text_form_field.dart';
import 'package:movie_app/core/widgets/language_switch.dart';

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

  static const List<String> _avatars = [
    'assets/images/avatar 1.png',
    'assets/images/avatar  2.png',
    'assets/images/avatar  3.png',
    'assets/images/avatar  4.png',
    'assets/images/avatar  5.png',
    'assets/images/avatar  6.png',
    'assets/images/avatar  7.png',
    'assets/images/avatar  8.png',
    'assets/images/avatar  9.png',
  ];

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

  void _onCreateAccountPressed() {
    FocusScope.of(context).unfocus();
    if (_formKey.currentState?.validate() ?? false) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Account created with avatar #${_selectedAvatarIndex + 1}!',
          ),
          backgroundColor: AppColors.green,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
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
                  prefixIconPath: 'assets/images/name-logo.svg',
                  keyboardType: TextInputType.name,
                  validator: AppValidators.validateName,
                ),
                const SizedBox(height: 18),
                CustomTextFormField(
                  controller: _emailController,
                  hintText: 'Email',
                  prefixIconPath: 'assets/images/email-logo.svg',
                  keyboardType: TextInputType.emailAddress,
                  validator: AppValidators.validateEmail,
                ),
                const SizedBox(height: 18),
                CustomTextFormField(
                  controller: _passwordController,
                  hintText: 'Password',
                  prefixIconPath: 'assets/images/password-logo.svg',
                  isPassword: true,
                  validator: AppValidators.validatePassword,
                ),
                const SizedBox(height: 18),
                CustomTextFormField(
                  controller: _confirmPasswordController,
                  hintText: 'Confirm Password',
                  prefixIconPath: 'assets/images/password-logo.svg',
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
                  prefixIconPath: 'assets/images/phone-logo.svg',
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.done,
                  validator: AppValidators.validatePhone,
                  onFieldSubmitted: (_) => _onCreateAccountPressed(),
                ),
                const SizedBox(height: 24),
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
