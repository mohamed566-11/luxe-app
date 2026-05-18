import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/theme/app_colors.dart';
import '../../core/services/auth_providers.dart';
import '../../core/providers/data_providers.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  static final _inputStyle = GoogleFonts.inter(
    fontSize: 15,
    fontWeight: FontWeight.w600,
  );
  
  static final _hintStyle = GoogleFonts.inter(
    fontSize: 14,
    fontWeight: FontWeight.w500,
  );

  bool isLogin = true;
  bool showPassword = false;
  bool showRegisterPassword = false;
  bool showConfirmPassword = false;
  bool rememberMe = false;
  bool agreedToTerms = false;
  bool isLoading = false;

  final loginFormKey = GlobalKey<FormState>();
  final registerFormKey = GlobalKey<FormState>();

  final loginEmailController = TextEditingController();
  final loginPasswordController = TextEditingController();
  final registerNameController = TextEditingController();
  final registerEmailController = TextEditingController();
  final registerPhoneController = TextEditingController();
  final registerPasswordController = TextEditingController();
  final registerConfirmController = TextEditingController();

  final _passwordStrengthNotifier = ValueNotifier<(double, String, Color)>((0.0, 'Weak', Colors.transparent));

  @override
  void initState() {
    super.initState();
    registerPasswordController.addListener(_updatePasswordStrength);
    _loadRememberMe();
  }

  Future<void> _loadRememberMe() async {
    final prefs = await SharedPreferences.getInstance();
    final savedEmail = prefs.getString('remembered_email');
    if (savedEmail != null && savedEmail.isNotEmpty) {
      if (mounted) {
        setState(() {
          loginEmailController.text = savedEmail;
          rememberMe = true;
        });
      }
    }
  }

  void _updatePasswordStrength() {
    final password = registerPasswordController.text;
    double strength = 0.0;
    String label = 'Weak';
    Color color = Theme.of(context).dividerColor;

    if (password.isEmpty) {
      strength = 0.0;
      label = 'Weak';
      color = Theme.of(context).dividerColor;
    } else if (password.length < 6) {
      strength = 0.33;
      label = 'Weak';
      color = Theme.of(context).colorScheme.error;
    } else if (password.length < 10) {
      strength = 0.66;
      label = 'Medium';
      color = AppColors.orange;
    } else {
      strength = 1.0;
      label = 'Strong';
      color = Theme.of(context).colorScheme.primary;
    }

    _passwordStrengthNotifier.value = (strength, label, color);
  }

  @override
  void dispose() {
    registerPasswordController.removeListener(_updatePasswordStrength);
    loginEmailController.dispose();
    loginPasswordController.dispose();
    registerNameController.dispose();
    registerEmailController.dispose();
    registerPhoneController.dispose();
    registerPasswordController.dispose();
    registerConfirmController.dispose();
    _passwordStrengthNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final headerHeight = size.height * 0.35;
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              RepaintBoundary(
                child: _buildHeaderImage(headerHeight.clamp(260, 320)),
              ),
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      children: [
                        const SizedBox(height: 24),
                        _buildTabs(),
                        const SizedBox(height: 24),
                        if (isLogin)
                          _buildLoginForm()
                        else
                          _buildRegisterForm(),
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderImage(double height) {
    return SizedBox(
      height: height,
      child: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/images/login_bg.png',
              fit: BoxFit.cover,
            ),
          ),
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Theme.of(context).scaffoldBackgroundColor
                  ],
                ),
              ),
            ),
          ),
          const Positioned(
            left: 0,
            right: 0,
            bottom: 20,
            child: Text(
              'FASHION',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 40,
                fontWeight: FontWeight.w600,
                letterSpacing: 2,
                color: Colors.black, // Added black color
                shadows: [
                  Shadow(
                    color: Colors.black12,
                    offset: Offset(0, 2),
                    blurRadius: 6,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabs() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.secondary,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () => setState(() => isLogin = true),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: isLogin ? AppColors.background : Colors.transparent,
                  borderRadius: BorderRadius.circular(999),
                  boxShadow: isLogin
                      ? [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ]
                      : [],
                ),
                child: Text(
                  'Login',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: isLogin
                        ? Theme.of(context).colorScheme.onSurface
                        : Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withOpacity(0.6),
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: GestureDetector(
              onTap: () => setState(() => isLogin = false),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: !isLogin
                      ? Theme.of(context).cardColor
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(999),
                  boxShadow: !isLogin
                      ? [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ]
                      : [],
                ),
                child: Text(
                  'Register',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: !isLogin
                        ? Theme.of(context).colorScheme.onSurface
                        : Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withOpacity(0.6),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoginForm() {
    return Column(
      children: [
        Form(
          key: loginFormKey,
          child: Column(
            children: [
              _buildInput(
                hint: 'Email',
                icon: Icons.mail_outline,
                controller: loginEmailController,
                keyboardType: TextInputType.emailAddress,
                validator: _validateEmail,
              ),
              const SizedBox(height: 16),
              _buildInput(
                hint: 'Password',
                icon: Icons.lock_outline,
                obscure: !showPassword,
                controller: loginPasswordController,
                validator: _validatePassword,
                suffix: IconButton(
                  icon: Icon(
                      showPassword ? Icons.visibility_off : Icons.visibility),
                  onPressed: () => setState(() => showPassword = !showPassword),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Checkbox(
                  value: rememberMe,
                  onChanged: (value) =>
                      setState(() => rememberMe = value ?? false),
                ),
                const Text(
                  'Remember me',
                  style: TextStyle(color: AppColors.mutedForeground),
                ),
              ],
            ),
            TextButton(
              onPressed: isLoading ? null : _resetPassword,
              child: const Text(
                'Forgot Password?',
                style: TextStyle(color: AppColors.foreground),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: isLoading ? null : _handleLogin,
            child: isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: AppColors.foreground),
                  )
                : const Text('Login'),
          ),
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            const Expanded(child: Divider(color: AppColors.border)),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: Theme.of(context).scaffoldBackgroundColor,
                borderRadius: BorderRadius.circular(999),
              ),
              child: const Text(
                'or continue with',
                style: TextStyle(color: AppColors.mutedForeground),
              ),
            ),
            const Expanded(child: Divider(color: AppColors.border)),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            _socialButton(
              child: const Icon(Icons.g_mobiledata, size: 20),
            ),
            const SizedBox(width: 12),
            _socialButton(child: const Icon(Icons.apple, size: 20)),
            const SizedBox(width: 12),
            _socialButton(child: const Icon(Icons.facebook, size: 20)),
          ],
        ),
      ],
    );
  }

  Widget _buildRegisterForm() {
    return Column(
      children: [
        Form(
          key: registerFormKey,
          child: Column(
            children: [
              _buildInput(
                hint: 'Full Name',
                controller: registerNameController,
                validator: (value) => _validateRequired(value, 'Full name'),
              ),
              const SizedBox(height: 16),
              _buildInput(
                hint: 'Email',
                controller: registerEmailController,
                keyboardType: TextInputType.emailAddress,
                validator: _validateEmail,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      border: Border.all(color: Theme.of(context).dividerColor),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: DropdownButton<String>(
                      value: '🇪🇬 +20',
                      underline: const SizedBox.shrink(),
                      style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurface),
                      dropdownColor: Theme.of(context).cardColor,
                      items: const [
                        DropdownMenuItem(
                            value: '🇪🇬 +20', child: Text('🇪🇬 +20')),
                        DropdownMenuItem(
                            value: '🇺🇸 +1', child: Text('🇺🇸 +1')),
                        DropdownMenuItem(
                            value: '🇬🇧 +44', child: Text('🇬🇧 +44')),
                      ],
                      onChanged: (value) {},
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildInput(
                      hint: 'Phone Number',
                      controller: registerPhoneController,
                      keyboardType: TextInputType.phone,
                      validator: _validatePhone,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _buildInput(
                hint: 'Password',
                obscure: !showRegisterPassword,
                controller: registerPasswordController,
                validator: _validatePassword,
                suffix: IconButton(
                  icon: Icon(
                    showRegisterPassword
                        ? Icons.visibility_off
                        : Icons.visibility,
                    color: AppColors.mutedForeground,
                  ),
                  onPressed: () => setState(
                    () => showRegisterPassword = !showRegisterPassword,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              ValueListenableBuilder<(double, String, Color)>(
                valueListenable: _passwordStrengthNotifier,
                builder: (context, data, _) {
                  final (strength, label, color) = data;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        height: 4,
                        decoration: BoxDecoration(
                          color: Theme.of(context).dividerColor,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: FractionallySizedBox(
                          widthFactor: strength,
                          alignment: Alignment.centerLeft,
                          child: Container(
                            decoration: BoxDecoration(
                              color: color,
                              borderRadius: BorderRadius.circular(999),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        label,
                        style: TextStyle(
                          fontSize: 12,
                          color: color == Theme.of(context).dividerColor
                              ? Theme.of(context)
                                  .colorScheme
                                  .onSurface
                                  .withOpacity(0.6)
                              : color,
                        ),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 12),
              _buildInput(
                hint: 'Confirm Password',
                obscure: !showConfirmPassword,
                controller: registerConfirmController,
                suffix: IconButton(
                  icon: Icon(
                    showConfirmPassword
                        ? Icons.visibility_off
                        : Icons.visibility,
                    color: AppColors.mutedForeground,
                  ),
                  onPressed: () => setState(
                    () => showConfirmPassword = !showConfirmPassword,
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Confirm your password.';
                  }
                  if (value != registerPasswordController.text) {
                    return 'Passwords do not match.';
                  }
                  return null;
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(
              width: 24,
              height: 24,
              child: Checkbox(
                value: agreedToTerms,
                onChanged: isLoading
                    ? null
                    : (value) => setState(() => agreedToTerms = value ?? false),
                activeColor: AppColors.foreground,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(4),
                ),
                side: const BorderSide(color: AppColors.border, width: 1.5),
              ),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Text(
                'I agree to the Terms & Conditions',
                style: TextStyle(
                  color: AppColors.mutedForeground,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: isLoading ? null : _handleRegister,
            child: isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: AppColors.foreground),
                  )
                : const Text('Create Account'),
          ),
        ),
      ],
    );
  }

  Widget _buildInput({
    required String hint,
    IconData? icon,
    TextEditingController? controller,
    TextInputType? keyboardType,
    bool obscure = false,
    Widget? suffix,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: obscure,
      autocorrect: !obscure,
      enableSuggestions: !obscure,
      style: _inputStyle.copyWith(
        color: Theme.of(context).colorScheme.onSurface,
      ),
      cursorColor: Theme.of(context).colorScheme.onSurface,
      validator: validator,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: _hintStyle.copyWith(
          color: AppColors.mutedForeground,
        ),
        prefixIcon:
            icon != null ? Icon(icon, color: AppColors.mutedForeground) : null,
        suffixIcon: suffix,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.foreground),
        ),
      ),
    );
  }

  Widget _socialButton({required Widget child}) {
    return Expanded(
      child: Container(
        height: 48,
        decoration: BoxDecoration(
          border: Border.all(color: Theme.of(context).dividerColor),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Center(child: child),
      ),
    );
  }

  Future<void> _handleLogin() async {
    final form = loginFormKey.currentState;
    if (form == null || !form.validate()) {
      return;
    }

    final email = loginEmailController.text.trim();
    final password = loginPasswordController.text;

    setState(() => isLoading = true);
    try {
      await ref.read(authServiceProvider).signInWithEmail(email, password);

      final prefs = await SharedPreferences.getInstance();
      if (rememberMe) {
        await prefs.setString('remembered_email', email);
      } else {
        await prefs.remove('remembered_email');
      }

      ref.read(analyticsServiceProvider).logEvent('login', {'method': 'email'});

      if (!mounted) return;
      context.go('/home');
    } catch (error) {
      _showMessage(_mapAuthError(error));
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  Future<void> _handleRegister() async {
    final form = registerFormKey.currentState;
    if (form == null || !form.validate()) {
      return;
    }

    if (!agreedToTerms) {
      _showMessage(
          'You must agree to the Terms & Conditions to create an account.');
      return;
    }

    final fullName = registerNameController.text.trim();
    final email = registerEmailController.text.trim();
    final phone = registerPhoneController.text.trim();
    final password = registerPasswordController.text;

    setState(() => isLoading = true);
    try {
      await ref
          .read(authServiceProvider)
          .signUpWithEmail(email, password, fullName, phone: phone);

      ref
          .read(analyticsServiceProvider)
          .logEvent('sign_up', {'method': 'email'});

      if (!mounted) return;
      context.go('/home');
    } catch (error) {
      _showMessage(_mapAuthError(error));
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  Future<void> _resetPassword() async {
    final email = loginEmailController.text.trim();
    if (email.isEmpty) {
      _showMessage('Enter your email to reset your password.');
      return;
    }

    try {
      await ref.read(authServiceProvider).sendPasswordResetEmail(email);
      _showMessage('Password reset email sent.');
    } catch (error) {
      _showMessage(_mapAuthError(error));
    }
  }

  String _mapAuthError(Object error) {
    final message = error.toString().toLowerCase();
    if (message.contains('email-already-in-use')) {
      return 'This email is already registered. Try logging in.';
    }
    if (message.contains('invalid-email')) {
      return 'Invalid email address. Please check and try again.';
    }
    if (message.contains('weak-password')) {
      return 'Password is too weak. Use at least 6 characters.';
    }
    if (message.contains('user-not-found') ||
        message.contains('wrong-password') ||
        message.contains('invalid-credential') ||
        message.contains('invalid_login_credentials') ||
        message.contains('incorrect, malformed or has expired')) {
      return 'Incorrect email or password. Please try again.';
    }
    if (message.contains('user-disabled')) {
      return 'This account has been disabled. Contact support.';
    }
    if (message.contains('too-many-requests')) {
      return 'Too many failed attempts. Please try again later.';
    }
    if (message.contains('network-request-failed') ||
        message.contains('network')) {
      return 'No internet connection. Please check your network.';
    }
    if (message.contains('configuration_not_found') ||
        message.contains('app-not-authorized')) {
      return 'App configuration error. Please contact support.';
    }
    return 'Something went wrong. Please try again.';
  }

  String? _validateEmail(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) {
      return 'Email is required.';
    }
    final regex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    if (!regex.hasMatch(email)) {
      return 'Enter a valid email.';
    }
    return null;
  }

  String? _validatePassword(String? value) {
    final password = value ?? '';
    if (password.isEmpty) {
      return 'Password is required.';
    }
    if (password.length < 6) {
      return 'Password must be at least 6 characters.';
    }
    return null;
  }

  String? _validateRequired(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required.';
    }
    return null;
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  String? _validatePhone(String? value) {
    final phone = value?.trim() ?? '';
    if (phone.isEmpty) {
      return 'Phone number is required.';
    }
    if (phone.length < 6) {
      return 'Enter a valid phone number.';
    }
    return null;
  }
}
