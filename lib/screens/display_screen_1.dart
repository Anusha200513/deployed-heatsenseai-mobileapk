import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:geolocator/geolocator.dart';

import '../providers/providers.dart';
import '../utils/utils.dart';
import '../widgets/app_drawer.dart';
import '../config/constants.dart';
import 'complete_profile_screen.dart';
import 'location_access_screen.dart';
import 'main_dashboard_screen.dart';

class DisplayScreen1 extends StatefulWidget {
  /// Initial index for the toggle (0 = Sign In, 1 = Sign Up)
  final int initialIndex;
  
  const DisplayScreen1({
    super.key,
    this.initialIndex = 1, // Default to Sign Up
  });

  @override
  State<DisplayScreen1> createState() => _DisplayScreen1State();
}

class _DisplayScreen1State extends State<DisplayScreen1> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _showPassword = false;
  bool _isLoading = false;
  late bool _isSignUp; // Toggle between Sign Up and Sign In

  @override
  void initState() {
    super.initState();
    // Initialize toggle based on initialIndex (0 = Sign In, 1 = Sign Up)
    _isSignUp = widget.initialIndex == 1;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleCreateAccount() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final authProvider = context.read<AuthProvider>();
    final result = await authProvider.signUp(
      _emailController.text.trim(),
      _passwordController.text,
    );

    if (!mounted) return;
    setState(() => _isLoading = false);

    await result.when(
      success: (user) async {
        // Account created successfully - show message and navigate to unified auth screen (Sign In form)
        showSuccessSnackBar(
          context,
          'Account created! Please sign in to continue.',
        );

        // Navigate to unified auth screen with Sign In form (initialIndex: 0)
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => const DisplayScreen1(initialIndex: 0),
          ),
        );
      },
      failure: (error) async {
        showErrorSnackBar(context, error.message);
      },
    );
  }

  Future<void> _handleSignIn() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final authProvider = context.read<AuthProvider>();
    final result = await authProvider.signInWithEmail(
      _emailController.text.trim(),
      _passwordController.text,
    );

    if (!mounted) return;
    setState(() => _isLoading = false);

    result.when(
      success: (user) async {
        showSuccessSnackBar(context, 'Signed in successfully!');
        
        // Wait for profile to be loaded - signInWithEmail already loads it, but ensure state is updated
        // Wait a bit for notifyListeners() to propagate
        await Future.delayed(const Duration(milliseconds: 300));
        
        // Double-check profile is loaded (should be loaded by now from signInWithEmail)
        int attempts = 0;
        while (authProvider.profile == null && attempts < 20) {
          await Future.delayed(const Duration(milliseconds: 100));
          attempts++;
        }
        
        // Debug: Log profile state
        print('🔍 DisplayScreen1: Profile check - profile exists: ${authProvider.profile != null}');
        if (authProvider.profile != null) {
          final p = authProvider.profile!;
          print('🔍 DisplayScreen1: Profile data - fullName: ${p.fullName}, age: ${p.age}, gender: ${p.gender}, occupation: ${p.occupation}, homeCity: ${p.homeCity}, housingType: ${p.housingType}');
        }
        
        // Check profile completeness and route accordingly
        final isComplete = authProvider.isProfileComplete;
        print('🔍 DisplayScreen1: isProfileComplete = $isComplete');
        
        if (isComplete) {
          // Profile exists and is complete - navigate directly to dashboard
          // Dashboard will handle location determination (GPS > Profile City > Default)
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => const MainDashboardScreen(),
            ),
          );
        } else {
          // Profile doesn't exist or is empty - navigate to profile form first
          Navigator.pushReplacement(
            context,
            PageRouteBuilder(
              pageBuilder: (context, animation, secondaryAnimation) => const CompleteProfileScreen(),
              transitionsBuilder: (context, animation, secondaryAnimation, child) {
                return SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(1.0, 0.0),
                    end: Offset.zero,
                  ).animate(CurvedAnimation(
                    parent: animation,
                    curve: Curves.easeInOutCubic,
                  )),
                  child: child,
                );
              },
              transitionDuration: const Duration(milliseconds: 400),
            ),
          );
        }
      },
      failure: (error) {
        showErrorSnackBar(context, error.message);
      },
    );
  }

  String? _validateName(String? value) {
    if (_isSignUp && (value == null || value.isEmpty)) {
      return 'Please enter your full name';
    }
    if (value != null && value.isNotEmpty) {
      // Check for numbers
      if (RegExp(r'[0-9]').hasMatch(value)) {
        return 'Name cannot contain numbers';
      }
      // Check for special characters (allow spaces, hyphens, and apostrophes)
      if (RegExp(r"[^a-zA-Z\s\-']").hasMatch(value)) {
        return 'Name cannot contain special characters';
      }
      // Check minimum length
      if (value.trim().length < 2) {
        return 'Name must be at least 2 characters';
      }
      // Check maximum length
      if (value.length > 50) {
        return 'Name must not exceed 50 characters';
      }
    }
    return null;
  }

  String? _validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter your email';
    }
    // Basic email format validation
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );
    if (!emailRegex.hasMatch(value.trim())) {
      return 'Please enter a valid email address';
    }
    return null;
  }

  /// Check if location permission is granted
  Future<bool> _checkLocationPermission() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) return false;

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      return permission == LocationPermission.whileInUse ||
             permission == LocationPermission.always;
    } catch (e) {
      return false;
    }
  }

  String? _validatePhoneNumber(String? value) {
    if (_isSignUp && (value == null || value.isEmpty)) {
      return 'Please enter your phone number';
    }
    if (value != null && value.isNotEmpty) {
      // Remove all non-digit characters for validation
      final digits = value.replaceAll(RegExp(r'[^\d]'), '');
      if (digits.length != 10) {
        return 'Phone number must be exactly 10 digits';
      }
      // Check if it starts with 0 (invalid Indian mobile number)
      if (digits.startsWith('0')) {
        return 'Phone number cannot start with 0';
      }
      // Check if it's a valid Indian mobile number (should start with 6-9)
      if (!RegExp(r'^[6-9]').hasMatch(digits)) {
        return 'Please enter a valid Indian mobile number';
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final padding = screenWidth * 0.05;

    return Scaffold(
      backgroundColor: Constants.primaryBackground,
      drawer: const AppDrawer(),
      appBar: AppBar(
        backgroundColor: Constants.primaryBackground,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Row(
          children: [
            Image.asset(
              'assets/images/logo.png',
              width: 32,
              height: 32,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: Constants.accentOrange,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.wb_sunny,
                    color: Colors.white,
                    size: 20,
                  ),
                );
              },
            ),
            const SizedBox(width: 8),
            Text(
              'HeatSense AI',
              style: GoogleFonts.manrope(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Constants.primaryText,
              ),
            ),
          ],
        ),
        centerTitle: false,
        actions: [
          Builder(
            builder: (context) => IconButton(
              icon: const Icon(Icons.menu, color: Constants.primaryText),
              onPressed: () => Scaffold.of(context).openDrawer(),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: padding, vertical: 24),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  // Animated Toggle with Sliding Indicator
                  _buildSlidingToggle()
                      .animate()
                      .fadeIn(duration: 600.ms)
                      .slideY(begin: -0.2, end: 0, duration: 600.ms),

                  const SizedBox(height: 32),

                  // Form Card
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Title
                        Text(
                          _isSignUp ? 'Create Account' : 'Sign In',
                          style: GoogleFonts.manrope(
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                            color: Constants.primaryText,
                            letterSpacing: -0.3,
                          ),
                        )
                            .animate(key: ValueKey(_isSignUp))
                            .fadeIn(duration: 300.ms)
                            .slideX(begin: -0.1, end: 0, duration: 300.ms),
                        const SizedBox(height: 8),
                        // Subtitle
                        Text(
                          _isSignUp
                              ? 'Join the Chennai Resilience Network to protect your family.'
                              : 'Welcome back! Sign in to continue.',
                          style: GoogleFonts.manrope(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: Constants.secondaryText,
                            height: 1.5,
                          ),
                        )
                            .animate(key: ValueKey('${_isSignUp}subtitle'))
                            .fadeIn(duration: 300.ms, delay: 100.ms)
                            .slideX(begin: -0.1, end: 0, duration: 300.ms, delay: 100.ms),
                        const SizedBox(height: 24),

                        // Full Name Field (only for Sign Up)
                        if (_isSignUp)
                          _buildNameField()
                              .animate(key: const ValueKey('name'))
                              .fadeIn(duration: 300.ms)
                              .slideY(begin: 0.2, end: 0, duration: 300.ms),

                        if (_isSignUp) const SizedBox(height: 16),

                        // Email Field
                        _buildEmailField()
                            .animate(key: const ValueKey('email'))
                            .fadeIn(duration: 300.ms, delay: _isSignUp ? 100.ms : 0.ms)
                            .slideY(begin: 0.2, end: 0, duration: 300.ms, delay: _isSignUp ? 100.ms : 0.ms),

                        const SizedBox(height: 16),

                        // Phone Number Field (only for Sign Up)
                        if (_isSignUp)
                          _buildPhoneField()
                              .animate(key: const ValueKey('phone'))
                              .fadeIn(duration: 300.ms, delay: 200.ms)
                              .slideY(begin: 0.2, end: 0, duration: 300.ms, delay: 200.ms),

                        if (_isSignUp) const SizedBox(height: 16),

                        // Password Field
                        _buildPasswordField()
                            .animate(key: const ValueKey('password'))
                            .fadeIn(duration: 300.ms, delay: _isSignUp ? 300.ms : 100.ms)
                            .slideY(begin: 0.2, end: 0, duration: 300.ms, delay: _isSignUp ? 300.ms : 100.ms),

                        const SizedBox(height: 12),

                        // Show Password Checkbox
                        Row(
                          children: [
                            Checkbox(
                              value: _showPassword,
                              onChanged: _isLoading
                                  ? null
                                  : (value) {
                                      setState(() {
                                        _showPassword = value ?? false;
                                        _obscurePassword = !_showPassword;
                                      });
                                    },
                              activeColor: Constants.accentOrange,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                            Text(
                              'Show password',
                              style: GoogleFonts.manrope(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: Constants.primaryText,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 24),

                        // Submit Button
                        Container(
                          width: double.infinity,
                          height: 56,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Constants.accentOrange, Color(0xFFE63946)],
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                            ),
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Constants.accentOrange.withOpacity(0.3),
                                blurRadius: 8,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: ElevatedButton(
                            onPressed: _isLoading
                                ? null
                                : (_isSignUp ? _handleCreateAccount : _handleSignIn),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              shadowColor: Colors.transparent,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: _isLoading
                                ? const SizedBox(
                                    width: 24,
                                    height: 24,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.5,
                                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                    ),
                                  )
                                : Text(
                                    _isSignUp ? 'Create Account' : 'Sign In',
                                    style: GoogleFonts.manrope(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white,
                                    ),
                                  ),
                          ),
                        ),

                        const SizedBox(height: 16),

                        // Switch Mode Link
                        Center(
                          child: GestureDetector(
                            onTap: _isLoading
                                ? null
                                : () {
                                    setState(() {
                                      _isSignUp = !_isSignUp;
                                    });
                                  },
                            child: RichText(
                              text: TextSpan(
                                style: GoogleFonts.manrope(
                                  fontSize: 14,
                                  color: Constants.secondaryText,
                                ),
                                children: [
                                  TextSpan(
                                    text: _isSignUp
                                        ? 'Already have an account? '
                                        : "Don't have an account? ",
                                  ),
                                  TextSpan(
                                    text: _isSignUp ? 'Sign In' : 'Sign Up',
                                    style: GoogleFonts.manrope(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: Constants.accentOrange,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                      .animate()
                      .fadeIn(duration: 600.ms, delay: 200.ms)
                      .slideY(begin: 0.2, end: 0, duration: 600.ms, delay: 200.ms),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSlidingToggle() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final buttonWidth = (constraints.maxWidth - 8) / 2;
        
        return Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Stack(
            children: [
              // Sliding indicator
              AnimatedPositioned(
                duration: const Duration(milliseconds: 350),
                curve: Curves.easeInOutCubic,
                left: _isSignUp ? 4 : 4 + buttonWidth,
                top: 4,
                bottom: 4,
                child: Container(
                  width: buttonWidth,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Constants.accentOrange, Color(0xFFE63946)],
                    ),
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: [
                      BoxShadow(
                        color: Constants.accentOrange.withOpacity(0.3),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                ),
              ),
              // Toggle buttons
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          _isSignUp = true;
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Text(
                          'Sign Up',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.manrope(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: _isSignUp ? Colors.white : Constants.secondaryText,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          _isSignUp = false;
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Text(
                          'Sign In',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.manrope(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: !_isSignUp ? Colors.white : Constants.secondaryText,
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
      },
    );
  }

  Widget _buildNameField() {
    return TextFormField(
      controller: _nameController,
      enabled: !_isLoading,
      maxLength: 50,
      inputFormatters: [
        // Only allow letters, spaces, hyphens, and apostrophes
        FilteringTextInputFormatter.allow(RegExp(r"[a-zA-Z\s\-']")),
      ],
      style: GoogleFonts.manrope(
        color: Constants.primaryText,
        fontSize: 16,
      ),
      decoration: InputDecoration(
        hintText: 'Full Name',
        hintStyle: GoogleFonts.manrope(
          color: Colors.grey[400],
          fontSize: 16,
        ),
        filled: true,
        fillColor: Colors.grey[100],
        prefixIcon: const Icon(
          Icons.person_outline,
          color: Colors.grey,
        ),
        counterText: '', // Hide character counter
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: Colors.grey[300]!,
            width: 1,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: Constants.accentOrange,
            width: 2,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: Colors.red,
            width: 1,
          ),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: Colors.red,
            width: 2,
          ),
        ),
      ),
      validator: _validateName,
    );
  }

  Widget _buildEmailField() {
    return TextFormField(
      controller: _emailController,
      keyboardType: TextInputType.emailAddress,
      enabled: !_isLoading,
      style: GoogleFonts.manrope(
        color: Constants.primaryText,
        fontSize: 16,
      ),
      decoration: InputDecoration(
        hintText: 'Email',
        hintStyle: GoogleFonts.manrope(
          color: Colors.grey[400],
          fontSize: 16,
        ),
        filled: true,
        fillColor: Colors.grey[100],
        prefixIcon: const Icon(
          Icons.email_outlined,
          color: Colors.grey,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: Colors.grey[300]!,
            width: 1,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: Constants.accentOrange,
            width: 2,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: Colors.red,
            width: 1,
          ),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: Colors.red,
            width: 2,
          ),
        ),
      ),
      validator: _validateEmail,
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hintText,
    required IconData icon,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      enabled: !_isLoading,
      style: GoogleFonts.manrope(
        color: Constants.primaryText,
        fontSize: 16,
      ),
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: GoogleFonts.manrope(
          color: Colors.grey[400],
          fontSize: 16,
        ),
        filled: true,
        fillColor: Colors.grey[100],
        prefixIcon: Icon(
          icon,
          color: Colors.grey[600],
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: Colors.grey[300]!,
            width: 1,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: Constants.accentOrange,
            width: 2,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: Colors.red,
            width: 1,
          ),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: Colors.red,
            width: 2,
          ),
        ),
      ),
      validator: validator,
    );
  }

  Widget _buildPhoneField() {
    return TextFormField(
      controller: _phoneController,
      keyboardType: TextInputType.phone,
      enabled: !_isLoading,
      maxLength: 10, // Exactly 10 digits
      inputFormatters: [
        // Only allow digits
        FilteringTextInputFormatter.digitsOnly,
      ],
      style: GoogleFonts.manrope(
        color: Constants.primaryText,
        fontSize: 16,
      ),
      decoration: InputDecoration(
        hintText: 'Phone Number',
        hintStyle: GoogleFonts.manrope(
          color: Colors.grey[400],
          fontSize: 16,
        ),
        filled: true,
        fillColor: Colors.grey[100],
        counterText: '', // Hide character counter
        prefixIcon: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 16),
              child: Text(
                '+91',
                style: GoogleFonts.manrope(
                  color: Constants.primaryText,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              width: 1,
              height: 24,
              color: Colors.grey[300],
            ),
            const SizedBox(width: 8),
            const Icon(
              Icons.phone_outlined,
              color: Colors.grey,
            ),
          ],
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: Colors.grey[300]!,
            width: 1,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: Constants.accentOrange,
            width: 2,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: Colors.red,
            width: 1,
          ),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: Colors.red,
            width: 2,
          ),
        ),
      ),
      validator: _validatePhoneNumber,
    );
  }

  Widget _buildPasswordField() {
    return TextFormField(
      controller: _passwordController,
      obscureText: _obscurePassword,
      enabled: !_isLoading,
      style: GoogleFonts.manrope(
        color: Constants.primaryText,
        fontSize: 16,
      ),
      decoration: InputDecoration(
        hintText: _isSignUp ? 'Set Password' : 'Password',
        hintStyle: GoogleFonts.manrope(
          color: Colors.grey[400],
          fontSize: 16,
        ),
        filled: true,
        fillColor: Colors.grey[100],
        prefixIcon: const Icon(
          Icons.lock_outline,
          color: Colors.grey,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: Colors.grey[300]!,
            width: 1,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: Constants.accentOrange,
            width: 2,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: Colors.red,
            width: 1,
          ),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: Colors.red,
            width: 2,
          ),
        ),
      ),
      validator: (value) {
        final error = validatePassword(value);
        if (error != null) return error;
        return null;
      },
    );
  }
}
