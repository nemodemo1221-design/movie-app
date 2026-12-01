import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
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

class LoginScreen extends StatefulWidget {
  static const String routeName = '/login';

  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _onLoginPressed() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final cubit = AppCubits.maybeProfile(context);
    if (cubit == null) return;

    final success = await cubit.loginWithEmail(
      email: _emailController.text.trim(),
      password: _passwordController.text,
    );
    if (!mounted) return;

    if (success) {
      Navigator.of(context).pushNamedAndRemoveUntil(
        RoutesManager.home,
        (route) => false,
      );
    } else {
      _showError(cubit.state.errorMessage ?? 'Unable to sign in.');
    }
  }

  Future<void> _onGoogleLoginPressed() async {
    final cubit = AppCubits.maybeProfile(context);
    if (cubit == null) return;

    final success = await cubit.loginWithGoogle();
    if (!mounted) return;

    if (success) {
      Navigator.of(context).pushNamedAndRemoveUntil(
        RoutesManager.home,
        (route) => false,
      );
    } else {
      _showError(cubit.state.errorMessage ?? 'Google Sign-In failed.');
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: AppColors.red,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final profileCubit = AppCubits.maybeProfile(context);

    return Scaffold(
      backgroundColor: AppColors.black,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 24),
                Center(
                  child: Image.asset(
                    AssetsManager.appLogo,
                    width: 120,
                    height: 120,
                    fit: BoxFit.contain,
                  ),
                ),
                const SizedBox(height: 56),
                CustomTextFormField(
                  controller: _emailController,
                  hintText: 'Email',
                  prefixIconPath: AssetsManager.emailLogo,
                  keyboardType: TextInputType.emailAddress,
                  validator: AppValidators.validateEmail,
                ),
                const SizedBox(height: 20),
                CustomTextFormField(
                  controller: _passwordController,
                  hintText: 'Password',
                  prefixIconPath: AssetsManager.passwordLogo,
                  isPassword: true,
                  textInputAction: TextInputAction.done,
                  validator: AppValidators.validatePassword,
                  onFieldSubmitted: (_) => _onLoginPressed(),
                ),
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerRight,
                  child: GestureDetector(
                    onTap: () {
                      Navigator.pushNamed(
                        context,
                        RoutesManager.forgetPassword,
                      );
                    },
                    child: const Text(
                      'Forget Password ?',
                      style: TextStyle(
                        color: AppColors.yellow,
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 28),
                if (profileCubit != null)
                  BlocBuilder<ProfileCubit, ProfileState>(
                    builder: (context, state) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          CustomElevatedButton(
                            text: 'Login',
                            isLoading: state.isLoading,
                            onPressed: _onLoginPressed,
                          ),
                          const SizedBox(height: 20),
                          _buildRegisterRow(context),
                          const SizedBox(height: 24),
                          _buildDividerRow(),
                          const SizedBox(height: 24),
                          CustomElevatedButton(
                            text: 'Login With Google',
                            isLoading: state.isLoading,
                            icon: SvgPicture.asset(
                              AssetsManager.googleLogo,
                              width: 24,
                              height: 24,
                            ),
                            onPressed: _onGoogleLoginPressed,
                          ),
                        ],
                      );
                    },
                  )
                else ...[
                  CustomElevatedButton(
                    text: 'Login',
                    onPressed: _onLoginPressed,
                  ),
                  const SizedBox(height: 20),
                  _buildRegisterRow(context),
                  const SizedBox(height: 24),
                  _buildDividerRow(),
                  const SizedBox(height: 24),
                  CustomElevatedButton(
                    text: 'Login With Google',
                    icon: SvgPicture.asset(
                      AssetsManager.googleLogo,
                      width: 24,
                      height: 24,
                    ),
                    onPressed: _onGoogleLoginPressed,
                  ),
                ],
                const SizedBox(height: 32),
                const Center(
                  child: LanguageSwitch(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRegisterRow(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text(
          'Don’t Have Account ? ',
          style: TextStyle(
            color: AppColors.white,
            fontSize: 14,
          ),
        ),
        GestureDetector(
          onTap: () {
            Navigator.pushNamed(context, RoutesManager.register);
          },
          child: const Text(
            'Create One',
            style: TextStyle(
              color: AppColors.yellow,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDividerRow() {
    return const Row(
      children: [
        Expanded(
          child: Divider(
            color: AppColors.yellow,
            thickness: 1,
            indent: 44,
            endIndent: 14,
          ),
        ),
        Text(
          'OR',
          style: TextStyle(
            color: AppColors.yellow,
            fontSize: 15,
            fontWeight: FontWeight.w500,
          ),
        ),
        Expanded(
          child: Divider(
            color: AppColors.yellow,
            thickness: 1,
            indent: 14,
            endIndent: 44,
          ),
        ),
      ],
    );
  }
}
