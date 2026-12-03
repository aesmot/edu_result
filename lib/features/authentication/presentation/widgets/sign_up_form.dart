
import 'package:material_ui/material_ui.dart';

import '../../../../core/constant/app_colors.dart';
import 'auth_input_decoration.dart';
import 'auth_button.dart';
import 'auth_footer.dart';

class SignUpForm extends StatefulWidget {
final VoidCallback onLoginPressed;
final Future<bool> Function(
String name,
String identifier,
String password,
) onSignupSubmitted;

const SignUpForm({
super.key,
required this.onLoginPressed,
required this.onSignupSubmitted,
});

@override
State<SignUpForm> createState() => _SignUpFormState();
}

class _SignUpFormState extends State<SignUpForm> {
final _formKey = GlobalKey<FormState>();

final TextEditingController _nameController =
TextEditingController();
final TextEditingController _identifierController =
TextEditingController();
final TextEditingController _passwordController =
TextEditingController();
final TextEditingController _confirmPasswordController =
TextEditingController();

bool _isPasswordVisible = false;
bool _isConfirmPasswordVisible = false;

@override
void dispose() {
_nameController.dispose();
_identifierController.dispose();
_passwordController.dispose();
_confirmPasswordController.dispose();
super.dispose();
}

Future<void> _handleSignup() async {

if (!_formKey.currentState!.validate()) return;

final success = await widget.onSignupSubmitted(
_nameController.text.trim(),
_identifierController.text.trim(),
_passwordController.text,
);

// Clear fields only after successful signup.
if (success && mounted) {
_nameController.clear();
_identifierController.clear();
_passwordController.clear();
_confirmPasswordController.clear();

setState(() {
_isPasswordVisible = false;
_isConfirmPasswordVisible = false;
});

_formKey.currentState?.reset();
}
}

@override
Widget build(BuildContext context) {
return Container(
padding: const EdgeInsets.all(20.0),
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
child: Form(
key: _formKey,
child: Column(
mainAxisSize: MainAxisSize.min,
children: [
const Text(
'SignUp',
style: TextStyle(
fontSize: 22,
fontWeight: FontWeight.bold,
color: AppColors.authText,
),
),
const SizedBox(height: 20),

// Name Field
TextFormField(
controller: _nameController,
keyboardType: TextInputType.name,
decoration: AuthInputDecoration.getDecoration(
label: 'Name',
icon: Icons.person,
),
validator: (value) {
if (value == null || value.trim().isEmpty) {
return 'Please enter your name';
}
return null;
},
),
const SizedBox(height: 15),

// Email Field
TextFormField(
controller: _identifierController,
keyboardType: TextInputType.emailAddress,
decoration: AuthInputDecoration.getDecoration(
label: 'Email',
icon: Icons.email,
),
validator: (value) {
final input = value?.trim() ?? '';

if (input.isEmpty) {
return 'Please enter your email';
}

if (!RegExp(r'^[^@]+@[^@]+\.[^@]+$')
    .hasMatch(input)) {
return 'Please enter a valid email';
}

return null;
},
),
const SizedBox(height: 15),

// Password Field
TextFormField(
controller: _passwordController,
obscureText: !_isPasswordVisible,
decoration: AuthInputDecoration.getDecoration(
label: 'Password',
icon: Icons.lock,
).copyWith(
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
),
validator: (value) {
if (value == null || value.isEmpty) {
return 'Please enter password';
}

if (value.length < 6) {
return 'Password must be at least 6 characters';
}

return null;
},
),
const SizedBox(height: 15),

// Confirm Password Field
TextFormField(
controller: _confirmPasswordController,
obscureText: !_isConfirmPasswordVisible,
decoration: AuthInputDecoration.getDecoration(
label: 'Confirm Password',
icon: Icons.lock,
).copyWith(
suffixIcon: IconButton(
icon: Icon(
_isConfirmPasswordVisible
? Icons.visibility
    : Icons.visibility_off,
),
onPressed: () {
setState(() {
_isConfirmPasswordVisible =
!_isConfirmPasswordVisible;
});
},
),
),
validator: (value) {
if (value == null || value.isEmpty) {
return 'Please confirm your password';
}

if (value != _passwordController.text) {
return 'Passwords do not match';
}

return null;
},
),
const SizedBox(height: 20),

// Signup Button
SizedBox(
width: double.infinity,
height: 48,
child: AuthButton(
text: 'Sign Up',
onPressed: _handleSignup,
),
),
const SizedBox(height: 20),

// Login Footer
AuthFooter(
titleText: 'Already have an account? ',
actionText: 'LogIn',
onTap: widget.onLoginPressed,
),
],
),
),
);
}
}
