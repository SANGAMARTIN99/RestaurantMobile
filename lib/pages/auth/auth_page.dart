import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:graphql_flutter/graphql_flutter.dart';
import '../../theme/app_colors.dart';
import '../../components/glass_card.dart';
import '../../api/mutations.dart';
import '../../api/auth_service.dart';
import '../../widgets/premium_toast.dart';
import '../customer/customer_dashboard.dart';
import '../waiter/waiter_dashboard.dart';
import '../chef/chef_dashboard.dart';
import '../admin/admin_dashboard.dart';
import '../storekeeper/storekeeper_dashboard.dart';

class AuthPage extends StatefulWidget {
  const AuthPage({super.key});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  bool _isLogin = true;
  bool _showPassword = false;
  final _formKey = GlobalKey<FormState>();

  // Login controllers
  final _loginUserCont = TextEditingController();
  final _loginPassCont = TextEditingController();

  // Register controllers
  final _regFirstCont = TextEditingController();
  final _regLastCont = TextEditingController();
  final _regEmailCont = TextEditingController();
  final _regUserCont = TextEditingController();
  final _regPassCont = TextEditingController();
  final _regConfirmPassCont = TextEditingController();
  final _regPhoneCont = TextEditingController();
  final _regAddressCont = TextEditingController();
  bool _agreeTerms = false;

  bool _isLoading = false;

  @override
  void dispose() {
    _loginUserCont.dispose();
    _loginPassCont.dispose();
    _regFirstCont.dispose();
    _regLastCont.dispose();
    _regEmailCont.dispose();
    _regUserCont.dispose();
    _regPassCont.dispose();
    _regConfirmPassCont.dispose();
    _regPhoneCont.dispose();
    _regAddressCont.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Background - Premium Gradient Mixed with Image
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF0F172A),
                  Color(0xFF1E293B),
                  Color(0xFF0F172A),
                ],
              ),
            ),
          ),

          // Floating Orbs for Premium feel
          Positioned(
            top: -100,
            right: -100,
            child:
                Container(
                      width: 300,
                      height: 300,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.primary.withOpacity(0.1),
                      ),
                    )
                    .animate(onPlay: (controller) => controller.repeat())
                    .scale(
                      duration: 10.seconds,
                      begin: const Offset(1, 1),
                      end: const Offset(1.5, 1.5),
                    )
                    .blur(
                      begin: const Offset(50, 50),
                      end: const Offset(100, 100),
                    ),
          ),

          // Content
          Center(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24.0,
                  vertical: 40.0,
                ),
                child: GlassCard(
                  blur: 20,
                  opacity: 0.1,
                  borderRadius: 30,
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _buildHeader(),
                      const SizedBox(height: 32),
                      _buildToggle(),
                      const SizedBox(height: 32),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 500),
                        transitionBuilder:
                            (Widget child, Animation<double> animation) {
                              return FadeTransition(
                                opacity: animation,
                                child: SlideTransition(
                                  position: Tween<Offset>(
                                    begin: const Offset(0.1, 0),
                                    end: Offset.zero,
                                  ).animate(animation),
                                  child: child,
                                ),
                              );
                            },
                        child: _isLogin
                            ? _buildLoginForm()
                            : _buildRegisterForm(),
                      ),
                    ],
                  ),
                ).animate().fadeIn(duration: 800.ms).slideY(begin: 0.2, end: 0),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      children: [
        Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withOpacity(0.2),
                    blurRadius: 20,
                    spreadRadius: 5,
                  ),
                ],
              ),
              child: const Icon(
                Icons.restaurant_menu,
                color: AppColors.primary,
                size: 40,
              ),
            )
            .animate(onPlay: (controller) => controller.repeat())
            .shimmer(duration: 3.seconds),
        const SizedBox(height: 16),
        Text(
          'RMS PREMIUM',
          style: GoogleFonts.outfit(
            fontSize: 32,
            fontWeight: FontWeight.w900,
            color: Colors.white,
            letterSpacing: 2,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          _isLogin ? 'WELCOME BACK' : 'JOIN THE ELITE',
          style: GoogleFonts.outfit(
            fontSize: 14,
            color: Colors.white54,
            fontWeight: FontWeight.w500,
            letterSpacing: 1.5,
          ),
        ),
      ],
    );
  }

  Widget _buildToggle() {
    return Container(
      height: 55,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: Stack(
        children: [
          AnimatedAlign(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOutCubic,
            alignment: _isLogin ? Alignment.centerLeft : Alignment.centerRight,
            child: Container(
              width: (MediaQuery.of(context).size.width - 120) / 2,
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(26),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withOpacity(0.4),
                    blurRadius: 15,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
            ),
          ),
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _isLogin = true),
                  child: Container(
                    color: Colors.transparent,
                    alignment: Alignment.center,
                    child: Text(
                      'SIGN IN',
                      style: GoogleFonts.outfit(
                        color: _isLogin ? Colors.white : Colors.white60,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _isLogin = false),
                  child: Container(
                    color: Colors.transparent,
                    alignment: Alignment.center,
                    child: Text(
                      'REGISTER',
                      style: GoogleFonts.outfit(
                        color: !_isLogin ? Colors.white : Colors.white60,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLoginForm() {
    return Form(
      key: const ValueKey('login_form'),
      child: Column(
        children: [
          _buildTextField(
            controller: _loginUserCont,
            label: 'Username',
            icon: Icons.person_outline,
          ),
          const SizedBox(height: 20),
          _buildTextField(
            controller: _loginPassCont,
            label: 'Password',
            icon: Icons.lock_outline,
            isPassword: true,
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: _showForgotPasswordDialog,
              child: Text(
                'Forgot Password?',
                style: GoogleFonts.outfit(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
          const SizedBox(height: 30),
          _buildSubmitButton('SIGN IN', _handleLogin),
        ],
      ),
    );
  }

  void _showForgotPasswordDialog() {
    final emailCont = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: AlertDialog(
            backgroundColor: const Color(0xFF1E293B).withOpacity(0.9),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: BorderSide(color: Colors.white.withOpacity(0.1)),
            ),
            title: Text(
              'Reset Password',
              style: GoogleFonts.outfit(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Enter your email to receive a reset link.',
                  style: GoogleFonts.outfit(color: Colors.white60),
                ),
                const SizedBox(height: 20),
                _buildTextField(
                  controller: emailCont,
                  label: 'Email',
                  icon: Icons.email_outlined,
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text(
                  'Cancel',
                  style: TextStyle(color: Colors.white54),
                ),
              ),
              ElevatedButton(
                onPressed: () async {
                  if (emailCont.text.isEmpty) return;
                  Navigator.pop(context);
                  _handlePasswordReset(emailCont.text);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text(
                  'Send Link',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _handlePasswordReset(String email) async {
    final client = GraphQLProvider.of(context).value;
    final result = await client.mutate(
      MutationOptions(
        document: gql(Mutations.passwordReset),
        variables: {
          'input': {'email': email},
        },
      ),
    );

    if (result.hasException) {
      String msg = result.exception!.graphqlErrors.isNotEmpty
          ? result.exception!.graphqlErrors.first.message
          : 'Reset failed. Please try again.';
      NotificationService.showToast(context, msg, isError: true);
      return;
    }

    final success = result.data?['passwordReset']?['success'] ?? false;
    final message =
        result.data?['passwordReset']?['message'] ?? 'Check your email.';
    NotificationService.showToast(context, message, isError: !success);
  }

  Future<void> _handleLogin() async {
    if (_loginUserCont.text.isEmpty || _loginPassCont.text.isEmpty) {
      NotificationService.showToast(
        context,
        'Please fill all fields',
        isError: true,
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final client = GraphQLProvider.of(context).value;
      final result = await client.mutate(
        MutationOptions(
          document: gql(Mutations.login),
          variables: {
            'username': _loginUserCont.text,
            'password': _loginPassCont.text,
          },
        ),
      );

      if (result.hasException) {
        String msg = result.exception!.graphqlErrors.isNotEmpty
            ? result.exception!.graphqlErrors.first.message
            : 'Invalid credentials';
        NotificationService.showToast(context, msg, isError: true);
        setState(() => _isLoading = false);
        return;
      }

      final data = result.data?['login'];
      if (data != null) {
        await AuthService.setAuthData(
          user: data['user'],
          profile: data['profile'],
          accessToken: data['accessToken'],
          refreshToken: data['refreshToken'],
        );

        NotificationService.showToast(context, 'Login successful!');
        final role = data['profile']['role']?.toString().toUpperCase();
        _navigateBasedOnRole(role ?? '');
      }
    } catch (e) {
      NotificationService.showToast(
        context,
        'An error occurred',
        isError: true,
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _navigateBasedOnRole(String role) {
    Widget next;
    switch (role) {
      case 'CUSTOMER':
        next = const CustomerDashboard();
        break;
      case 'WAITER':
        next = const WaiterDashboard();
        break;
      case 'CHEF':
        next = const ChefDashboard();
        break;
      case 'ADMIN':
      case 'MANAGER':
        next = const AdminDashboard();
        break;
      case 'STOREKEEPER':
        next = const StorekeeperDashboard();
        break;
      default:
        NotificationService.showToast(
          context,
          'Role $role not supported',
          isError: true,
        );
        return;
    }
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => next),
    );
  }

  Widget _buildRegisterForm() {
    return Form(
      key: _formKey,
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _buildTextField(
                  controller: _regFirstCont,
                  label: 'First Name',
                  icon: Icons.person_outline,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildTextField(
                  controller: _regLastCont,
                  label: 'Last Name',
                  icon: Icons.person_outline,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _buildTextField(
            controller: _regEmailCont,
            label: 'Email',
            icon: Icons.email_outlined,
          ),
          const SizedBox(height: 20),
          _buildTextField(
            controller: _regUserCont,
            label: 'Username',
            icon: Icons.alternate_email,
          ),
          const SizedBox(height: 20),
          _buildTextField(
            controller: _regPassCont,
            label: 'Password',
            icon: Icons.lock_outline,
            isPassword: true,
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Checkbox(
                value: _agreeTerms,
                onChanged: (val) => setState(() => _agreeTerms = val!),
                activeColor: AppColors.primary,
                side: const BorderSide(color: Colors.white38),
              ),
              const Expanded(
                child: Text(
                  'I agree to the Elite Dining Experience Terms',
                  style: TextStyle(color: Colors.white54, fontSize: 12),
                ),
              ),
            ],
          ),
          const SizedBox(height: 30),
          _buildSubmitButton('CREATE ACCOUNT', _handleRegister),
        ],
      ),
    );
  }

  Future<void> _handleRegister() async {
    if (!_formKey.currentState!.validate() || !_agreeTerms) {
      if (!_agreeTerms)
        NotificationService.showToast(
          context,
          'Accept terms to continue',
          isError: true,
        );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final client = GraphQLProvider.of(context).value;
      final result = await client.mutate(
        MutationOptions(
          document: gql(Mutations.register),
          variables: {
            'input': {
              'firstName': _regFirstCont.text,
              'lastName': _regLastCont.text,
              'email': _regEmailCont.text,
              'username': _regUserCont.text,
              'password': _regPassCont.text,
            },
          },
        ),
      );

      if (result.hasException) {
        NotificationService.showToast(
          context,
          result.exception!.graphqlErrors.first.message,
          isError: true,
        );
        setState(() => _isLoading = false);
        return;
      }

      NotificationService.showToast(
        context,
        'Account created! Please Sign In.',
      );
      setState(() {
        _isLogin = true;
        _isLoading = false;
      });
    } catch (e) {
      NotificationService.showToast(
        context,
        'Registration failed',
        isError: true,
      );
      setState(() => _isLoading = false);
    }
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool isPassword = false,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: isPassword && !_showPassword,
      style: GoogleFonts.outfit(color: Colors.white, fontSize: 16),
      decoration: InputDecoration(
        labelText: label.toUpperCase(),
        labelStyle: GoogleFonts.outfit(
          color: Colors.white38,
          fontSize: 12,
          fontWeight: FontWeight.bold,
          letterSpacing: 1,
        ),
        prefixIcon: Icon(icon, color: AppColors.primary, size: 20),
        suffixIcon: isPassword
            ? IconButton(
                icon: Icon(
                  _showPassword ? Icons.visibility_off : Icons.visibility,
                  color: Colors.white38,
                  size: 20,
                ),
                onPressed: () => setState(() => _showPassword = !_showPassword),
              )
            : null,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.05)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(color: AppColors.primary.withOpacity(0.5)),
        ),
        filled: true,
        fillColor: Colors.white.withOpacity(0.05),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 16,
        ),
      ),
    );
  }

  Widget _buildSubmitButton(String label, VoidCallback onPressed) {
    return SizedBox(
      width: double.infinity,
      height: 60,
      child: ElevatedButton(
        onPressed: _isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          elevation: 10,
          shadowColor: AppColors.primary.withOpacity(0.5),
        ),
        child: _isLoading
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 3,
                ),
              )
            : Text(
                label,
                style: GoogleFonts.outfit(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 2,
                ),
              ),
      ),
    ).animate(target: _isLoading ? 1 : 0).shimmer(duration: 1.seconds);
  }
}
