
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:stockly/core/app_color.dart';
import 'package:stockly/core/widgets/app_button.dart';
import 'package:stockly/core/widgets/app_text_field.dart';
import 'package:stockly/core/utils/validators.dart';
import 'package:stockly/feature/auth/presintation/provider/auth_provider.dart';
import 'package:stockly/feature/auth/presintation/view/login_view.dart';
import 'package:stockly/feature/dash%20board/represintation/view/dash_board_view';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _onCreateAccount() async {
    // Validate all fields before calling the API.
    if (!_formKey.currentState!.validate()) return;

    final auth = context.read<AuthProvider>();

    final success = await auth.signUp(
      fullName: _nameController.text.trim(),
      email: _emailController.text.trim(),
      password: _passwordController.text,
    );

    if (!mounted) return;

    if (success) {
      // Clear the whole stack so the back button cannot return to sign up.
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (_) => const DashboardScreen(),
        ),
        (route) => false,
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(auth.error ?? 'Something went wrong'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  void _onLogInTap() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => const LoginScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildBrand(),
              const SizedBox(height: 28),

              Text(
                'Create Account',
                style: GoogleFonts.inter(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),

              const SizedBox(height: 6),

              Text(
                'Start tracking your stock in minutes',
                style: GoogleFonts.inter(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                ),
              ),

              const SizedBox(height: 24),

              _buildForm(),

              const SizedBox(height: 24),

              _buildLoginLink(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBrand() {
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(
            Icons.inventory_2_outlined,
            size: 24,
            color: AppColors.white,
          ),
        ),

        const SizedBox(width: 12),

        Text(
          'Stockly',
          style: GoogleFonts.inter(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }

  Widget _buildForm() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.border,
        ),
      ),
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            AppTextField(
              label: 'Full Name',
              hint: 'Ahmed Al-Mansoor',
              controller: _nameController,
              prefixIcon: Icons.person_outline,
              textInputAction: TextInputAction.next,
              validator: Validators.name,
            ),

            const SizedBox(height: 18),

            AppTextField(
              label: 'Email Address',
              hint: 'ahmed.store@example.com',
              controller: _emailController,
              prefixIcon: Icons.mail_outline,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              validator: Validators.email,
            ),

            const SizedBox(height: 18),

            AppTextField(
              label: 'Password',
              hint: 'Create strong password',
              controller: _passwordController,
              prefixIcon: Icons.lock_outline,
              isPassword: true,
              trailingLabel: 'Min. 8 characters',
              textInputAction: TextInputAction.next,
              validator: Validators.password,
            ),

            const SizedBox(height: 18),

            AppTextField(
              label: 'Confirm Password',
              hint: 'Re-enter password',
              controller: _confirmPasswordController,
              prefixIcon: Icons.lock_reset,
              isPassword: true,
              textInputAction: TextInputAction.done,

              // Compare with the latest password value.
              validator: (value) {
                return Validators.confirmPassword(
                  _passwordController.text,
                )(value);
              },
            ),

            const SizedBox(height: 24),

            AppButton(
              text: 'Create Account',
              trailingIcon: Icons.arrow_forward,
              isLoading: context.watch<AuthProvider>().isLoading,
              onPressed: _onCreateAccount,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoginLink() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          'Already have an account?',
          style: GoogleFonts.inter(
            fontSize: 14,
            color: AppColors.textSecondary,
          ),
        ),

        TextButton(
          onPressed: _onLogInTap,
          child: Text(
            'Log In',
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppColors.secondary,
            ),
          ),
        ),
      ],
    );
  }
}
