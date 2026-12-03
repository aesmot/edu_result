
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/constant/app_colors.dart';
import '../../../../core/constant/app_text_styles.dart';
import '../screens/signup_screen.dart';
import 'auth_button.dart';
import 'auth_footer.dart';
import 'login_form/forgot_password_dialog.dart';

class LoginForm extends StatefulWidget {
  final Future<bool> Function(String email, String password) onLoginPressed;
  final Future<void> Function(String email) onPasswordResetPressed;

  const LoginForm({
    super.key,
    required this.onLoginPressed,
    required this.onPasswordResetPressed,
  });

  @override
  State<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<LoginForm> {
  static const String _rememberedEmailKey = 'remembered_login_email';

  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _isPasswordVisible = false;
  bool _isLoading = false;
  bool _rememberMe = false;

  @override
  void initState() {
    super.initState();
    _loadRememberedEmail();
  }

  // Restore the previously saved email address.
  Future<void> _loadRememberedEmail() async {
    final prefs = await SharedPreferences.getInstance();
    final savedEmail = prefs.getString(_rememberedEmailKey);

    if (!mounted) return;

    if (savedEmail != null && savedEmail.isNotEmpty) {
      setState(() {
        _emailController.text = savedEmail;
        _rememberMe = true;
      });
    }
  }

  // Save or remove the remembered email.
  Future<void> _saveRememberedEmail(String email) async {
    final prefs = await SharedPreferences.getInstance();

    if (_rememberMe) {
      await prefs.setString(_rememberedEmailKey, email);
    } else {
      await prefs.remove(_rememberedEmailKey);
    }
  }


  Future<void> _handleLogin() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter email and password.'),
        ),
      );
      return;
    }

    if (_isLoading) return;

    setState(() => _isLoading = true);

    try {
      // Authenticate first without waiting for local preferences.
      final success = await widget.onLoginPressed(email, password);

      if (success && mounted) {
        _passwordController.clear();

        // Save the email only after successful authentication.
        await _saveRememberedEmail(email);
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }
//////////////

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Login',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: AppColors.authText,
            ),
          ),
          const SizedBox(height: 20),

          // Email Field
          TextField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            decoration: InputDecoration(
              labelText: 'Email',
              prefixIcon: const Icon(Icons.email),
              prefixIconColor: AppColors.authText,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(
                  color: Color(0xFF14B8A6),
                  width: 1,
                ),
              ),
            ),
          ),
          const SizedBox(height: 15),

          // Password Field
          TextField(
            controller: _passwordController,
            obscureText: !_isPasswordVisible,
            decoration: InputDecoration(
              labelText: 'Password',
              prefixIcon: const Icon(Icons.lock),
              prefixIconColor: AppColors.authText,
              suffixIcon: IconButton(
                icon: Icon(
                  _isPasswordVisible
                      ? Icons.visibility
                      : Icons.visibility_off,
                ),
                onPressed: () {
                  setState(() {
                    _isPasswordVisible = !_isPasswordVisible;
                  });
                },
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(
                  color: Color(0xFF14B8A6),
                  width: 1,
                ),
              ),
            ),
          ),

          // Remember Me and Forgot Password
          Row(
            children: [
              Checkbox(
                value: _rememberMe,
                activeColor: AppColors.authText,
                onChanged: (value) async {
                  setState(() {
                    _rememberMe = value ?? false;
                  });

                  if (!_rememberMe) {
                    final prefs = await SharedPreferences.getInstance();
                    await prefs.remove(_rememberedEmailKey);
                  }
                },
              ),
              Expanded(
                child: GestureDetector(
                  onTap: () async {
                    setState(() {
                      _rememberMe = !_rememberMe;
                    });

                    if (!_rememberMe) {
                      final prefs = await SharedPreferences.getInstance();
                      await prefs.remove(_rememberedEmailKey);
                    }
                  },
                  child: const Text(
                    'Remember Me',
                    style: TextStyle(
                      color: AppColors.authText,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
              //Forget btn
              TextButton(
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (dialogContext) {
                      return ForgotPasswordDialog(
                        onSubmit: widget.onPasswordResetPressed,
                      );
                    },
                  );
                },
                child: Text(
                  'Forgot Password?',
                  style: AppTypography.actionText.copyWith(
                    color: AppColors.authText,
                  ),
                ),
              ),

            ],
          ),

          const SizedBox(height: 15),

          // Login Button
          SizedBox(
            width: double.infinity,
            height: 48,
            child: AuthButton(
              text: _isLoading ? 'Logging in...' : 'Login',
              onPressed: _handleLogin,
              isLoading: _isLoading,
            ),
          ),
          const SizedBox(height: 20),

          // Sign Up Link
          AuthFooter(
            titleText: "Don't have an account? ",
            actionText: "Sign Up",
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const SignUpScreen(),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
