import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:recycle_muscat_app_flutter/Screens/login/login_screen.dart';
import 'package:recycle_muscat_app_flutter/constants/app_colors.dart';
import 'package:recycle_muscat_app_flutter/provider/create_account_provider.dart';

class CreateAccountScreen extends StatefulWidget {
  const CreateAccountScreen({super.key});

  @override
  State<CreateAccountScreen> createState() => _CreateAccountScreenState();
}

class _CreateAccountScreenState extends State<CreateAccountScreen> {

  bool _agreeToTerms = true;
  bool _obscurePassword = true;

  @override
  void initState() {
    super.initState();
    Future.microtask(() =>
        Provider.of<CreateAccountProvider>(context, listen: false).init());
  }
  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<CreateAccountProvider>(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: const BackButton(color: Colors.black),
        centerTitle: true,
        title: const Text(
          'Create Account',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 24),
            const CircleAvatar(
              radius: 40,
              backgroundColor: Color(0xFFEDEFF2),
              child: Icon(Icons.person_outline, size: 40, color: Colors.grey),
            ),
            const SizedBox(height: 16),
            const Text(
              'Join Us Today',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Create your account to get started',
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),
            const SizedBox(height: 24),

            /// Full Name
            _buildTextField(
              controller: provider.fullNameController,
              hintText: 'Enter your full name',
              label: 'Full Name',
              icon: Icons.person_outline,
            ),
            const SizedBox(height: 16),

            /// Email
            _buildTextField(
              controller: provider.emailController,
              hintText: 'Enter your email',
              label: 'Email Address',
              icon: Icons.email_outlined,
            ),
            const SizedBox(height: 16),

            /// Password
            _buildTextField(
              controller: provider.passwordController,
              hintText: 'Create a password',
              label: 'Password',
              icon: Icons.lock_outline,
              isPassword: true,
            ),
            const SizedBox(height: 12),

            /// Terms & Privacy Checkbox
            Row(
              children: [
                Checkbox(
                  value: _agreeToTerms,
                  activeColor: AppColors.greenColor,
                  onChanged: (val) => setState(() => _agreeToTerms = val ?? false),
                ),
                const Text('I agree to the', style: TextStyle(fontSize: 10)),
                TextButton(
                  onPressed: () {},
                  style: TextButton.styleFrom(padding: EdgeInsets.zero),
                  child:  Text(' Terms of Service ', style: TextStyle(color: AppColors.greenColor,fontSize: 10)),
                ),
                const Text('and',style: TextStyle(fontSize: 10)),
                TextButton(
                  onPressed: () {},
                  style: TextButton.styleFrom(padding: EdgeInsets.zero),
                  child:  Text(' Privacy Policy ', style: TextStyle(color: AppColors.greenColor,fontSize: 10)),
                ),
              ],
            ),
            const SizedBox(height: 12),

            /// Create Account Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _agreeToTerms
                    ? () => provider.createAccount(context)
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.greenColor,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: provider.isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                  'Create Account',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            const SizedBox(height: 15),

            /// Sign In Option
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('Already have an account?'),
                TextButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const SignInScreen()),
                    );
                  },
                  child: const Text(
                    'Sign in',
                    style: TextStyle(color: Colors.green),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hintText,
    required String label,
    required IconData icon,
    bool isPassword = false,
  }) {
    final lightGreyBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(
        color: Colors.grey.shade300,
        width: 0.5,
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          obscureText: isPassword && _obscurePassword,
          decoration: InputDecoration(
            hintText: hintText,
            filled: true,
            fillColor: Colors.white,
            prefixIcon: Icon(icon),
            suffixIcon: isPassword
                ? IconButton(
              icon: Icon(
                _obscurePassword ? Icons.visibility_off : Icons.visibility,
              ),
              onPressed: () {
                setState(() => _obscurePassword = !_obscurePassword);
              },
            )
                : null,
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
            border: lightGreyBorder,
            enabledBorder: lightGreyBorder,
            focusedBorder: lightGreyBorder,
          ),
        ),
      ],
    );
  }

}
