import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movie_app/core/constants/app_colors.dart';
import 'package:movie_app/core/constants/assets_manager.dart';
import 'package:movie_app/core/utils/app_validators.dart';
import 'package:movie_app/core/widgets/custom_elevated_button.dart';
import 'package:movie_app/core/widgets/custom_text_form_field.dart';
import 'package:movie_app/cubits/app_cubits.dart';
import 'package:movie_app/cubits/profile_cubit.dart';
import 'package:movie_app/cubits/profile_state.dart';

class ForgetPasswordScreen extends StatefulWidget {
  static const String routeName = '/forget-password';

  const ForgetPasswordScreen({super.key});

  @override
  State<ForgetPasswordScreen> createState() => _ForgetPasswordScreenState();
}

class _ForgetPasswordScreenState extends State<ForgetPasswordScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _onVerifyEmailPressed() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final cubit = AppCubits.maybeProfile(context);
    final email = _emailController.text.trim();
    if (cubit == null) return;

    final success = await cubit.sendPasswordReset(email);
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            success
                ? 'Verification email sent to $email'
                : (cubit.state.errorMessage ?? 'Unable to send reset email.'),
          ),
          backgroundColor: success ? AppColors.green : AppColors.red,
        ),
      );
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
          'Forget Password',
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
                const SizedBox(height: 16),
                Image.asset(
                  AssetsManager.forgotPasswordImage,
                  height: 320,
                  fit: BoxFit.contain,
                ),
                const SizedBox(height: 28),
                CustomTextFormField(
                  controller: _emailController,
                  hintText: 'Email',
                  prefixIconPath: AssetsManager.emailLogo,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.done,
                  validator: AppValidators.validateEmail,
                  onFieldSubmitted: (_) => _onVerifyEmailPressed(),
                ),
                const SizedBox(height: 24),
                if (profileCubit != null)
                  BlocBuilder<ProfileCubit, ProfileState>(
                    builder: (context, state) {
                      return CustomElevatedButton(
                        text: 'Verify Email',
                        isLoading: state.isLoading,
                        onPressed: _onVerifyEmailPressed,
                      );
                    },
                  )
                else
                  CustomElevatedButton(
                    text: 'Verify Email',
                    onPressed: _onVerifyEmailPressed,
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
