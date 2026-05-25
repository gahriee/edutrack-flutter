import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mesh_gradient/mesh_gradient.dart';
import '../../providers/providers.dart';
import '../../components/auth_text_field.dart';

class AuthScreen extends ConsumerStatefulWidget {
  const AuthScreen({super.key});

  @override
  ConsumerState<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends ConsumerState<AuthScreen> with TickerProviderStateMixin {
  bool _isLogin = true;
  MeshGradientController? _meshController;

  // Login controllers
  final _loginEmailController = TextEditingController();
  final _loginPasswordController = TextEditingController();
  final _loginFormKey = GlobalKey<FormState>();

  // Register controllers
  final _registerNameController = TextEditingController();
  final _registerEmailController = TextEditingController();
  final _registerPasswordController = TextEditingController();
  final _registerConfirmController = TextEditingController();
  final _registerFormKey = GlobalKey<FormState>();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_meshController == null) {
      final theme = Theme.of(context);
      _meshController = MeshGradientController(
        points: _isLogin ? _getLoginPoints(theme) : _getRegisterPoints(theme),
        vsync: this,
      );
    }
  }

  List<MeshGradientPoint> _getLoginPoints(ThemeData theme) {
    return [
      MeshGradientPoint(position: const Offset(0.0, 0.0), color: theme.colorScheme.primaryContainer),
      MeshGradientPoint(position: const Offset(1.0, 1.0), color: theme.colorScheme.tertiaryContainer),
      MeshGradientPoint(position: const Offset(1.0, 0.0), color: theme.colorScheme.surface),
      MeshGradientPoint(position: const Offset(0.0, 1.0), color: theme.colorScheme.surface),
    ];
  }

  List<MeshGradientPoint> _getRegisterPoints(ThemeData theme) {
    return [
      MeshGradientPoint(position: const Offset(0.0, 1.0), color: theme.colorScheme.primaryContainer),
      MeshGradientPoint(position: const Offset(1.0, 0.0), color: theme.colorScheme.tertiaryContainer),
      MeshGradientPoint(position: const Offset(0.0, 0.0), color: theme.colorScheme.surface),
      MeshGradientPoint(position: const Offset(1.0, 1.0), color: theme.colorScheme.surface),
    ];
  }

  void _animateMesh() {
    final theme = Theme.of(context);
    final targetPoints = _isLogin ? _getLoginPoints(theme) : _getRegisterPoints(theme);
    
    _meshController?.animateSequence(
      duration: const Duration(milliseconds: 600),
      sequences: [
        for (int i = 0; i < targetPoints.length; i++)
          AnimationSequence(
            pointIndex: i,
            newPoint: targetPoints[i],
            interval: const Interval(0, 1, curve: Curves.easeInOut),
          ),
      ],
    );
  }

  @override
  void dispose() {
    _meshController?.dispose();
    _loginEmailController.dispose();
    _loginPasswordController.dispose();
    _registerNameController.dispose();
    _registerEmailController.dispose();
    _registerPasswordController.dispose();
    _registerConfirmController.dispose();
    super.dispose();
  }

  void _onLogin() {
    if (_loginFormKey.currentState!.validate()) {
      ref.read(authProvider.notifier).login(
            _loginEmailController.text.trim(),
            _loginPasswordController.text,
          );
    }
  }

  void _onRegister() {
    if (_registerFormKey.currentState!.validate()) {
      ref.read(authProvider.notifier).register(
            _registerNameController.text.trim(),
            _registerEmailController.text.trim(),
            _registerPasswordController.text,
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final isLoading = authState.isLoading;
    final theme = Theme.of(context);

    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: Opacity(
              opacity: 0.4,
              child: MeshGradient(
                controller: _meshController!,
                options: MeshGradientOptions(
                  blend: 3,
                  noiseIntensity: 0.1,
                ),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
            if (authState.hasError && !isLoading)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                color: theme.colorScheme.errorContainer,
                child: SafeArea(
                  bottom: false,
                  child: Text(
                    authState.error.toString(),
                    style: TextStyle(
                      color: theme.colorScheme.onErrorContainer,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Header Area
                    Icon(
                      Icons.auto_awesome_mosaic_rounded,
                      size: 64,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(height: 24),
                    Text(
                      _isLogin ? 'Welcome Back!' : 'Create Account',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        letterSpacing: -0.5,
                        color: theme.colorScheme.onSurface,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _isLogin
                          ? 'Sign in to access your dashboard'
                          : 'Join EduTrack to manage your classes',
                      style: TextStyle(
                        fontSize: 16,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 40),

                    // Custom Toggle
                    _buildToggle(theme),
                    const SizedBox(height: 32),

                    // Animated Form Area
                    AnimatedSize(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 300),
                        child: _isLogin
                            ? _buildLoginForm(isLoading, theme)
                            : _buildRegisterForm(isLoading, theme),
                      ),
                    ),
                    const SizedBox(height: 24),
                    _buildDivider(theme),
                    const SizedBox(height: 24),
                    _buildGoogleSignInButton(isLoading, theme),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
        ],
      ),
    );
  }

  Widget _buildToggle(ThemeData theme) {
    final isDark = theme.brightness == Brightness.dark;
    final containerColor = isDark ? theme.colorScheme.surfaceContainerHighest : Colors.grey.shade100;
    final selectedColor = isDark ? theme.colorScheme.surface : Colors.white;
    final selectedTextColor = theme.colorScheme.onSurface;
    final unselectedTextColor = theme.colorScheme.onSurfaceVariant;

    return Container(
      decoration: BoxDecoration(
        color: containerColor,
        borderRadius: BorderRadius.circular(30),
      ),
      padding: const EdgeInsets.all(4),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () {
                if (!_isLogin) {
                  setState(() => _isLogin = true);
                  _animateMesh();
                }
              },
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: _isLogin ? selectedColor : Colors.transparent,
                  borderRadius: BorderRadius.circular(26),
                  boxShadow: _isLogin && !isDark
                      ? [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.05),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          )
                        ]
                      : null,
                ),
                alignment: Alignment.center,
                child: Text(
                  'Login',
                  style: TextStyle(
                    fontWeight: _isLogin ? FontWeight.w700 : FontWeight.w500,
                    color: _isLogin ? selectedTextColor : unselectedTextColor,
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: GestureDetector(
              onTap: () {
                if (_isLogin) {
                  setState(() => _isLogin = false);
                  _animateMesh();
                }
              },
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: !_isLogin ? selectedColor : Colors.transparent,
                  borderRadius: BorderRadius.circular(26),
                  boxShadow: !_isLogin && !isDark
                      ? [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.05),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          )
                        ]
                      : null,
                ),
                alignment: Alignment.center,
                child: Text(
                  'Register',
                  style: TextStyle(
                    fontWeight: !_isLogin ? FontWeight.w700 : FontWeight.w500,
                    color: !_isLogin ? selectedTextColor : unselectedTextColor,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoginForm(bool isLoading, ThemeData theme) {
    return Form(
      key: _loginFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AuthTextField(
            controller: _loginEmailController,
            label: 'Email Address',
            prefixIcon: Icons.email_outlined,
            keyboardType: TextInputType.emailAddress,
            validator: (value) =>
                value == null || value.isEmpty ? 'Email is required' : null,
          ),
          const SizedBox(height: 16),
          AuthTextField(
            controller: _loginPasswordController,
            label: 'Password',
            prefixIcon: Icons.lock_outline_rounded,
            obscureText: true,
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) => _onLogin(),
            validator: (value) =>
                value == null || value.isEmpty ? 'Password is required' : null,
          ),
          const SizedBox(height: 32),
          _buildSubmitButton('Sign In', isLoading, _onLogin, theme),
        ],
      ),
    );
  }

  Widget _buildRegisterForm(bool isLoading, ThemeData theme) {
    return Form(
      key: _registerFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AuthTextField(
            controller: _registerNameController,
            label: 'Full Name',
            prefixIcon: Icons.person_outline_rounded,
            validator: (value) =>
                value == null || value.isEmpty ? 'Name is required' : null,
          ),
          const SizedBox(height: 16),
          AuthTextField(
            controller: _registerEmailController,
            label: 'Email Address',
            prefixIcon: Icons.email_outlined,
            keyboardType: TextInputType.emailAddress,
            validator: (value) {
              if (value == null || value.isEmpty) return 'Email is required';
              if (!value.contains('@')) return 'Invalid email format';
              return null;
            },
          ),
          const SizedBox(height: 16),
          AuthTextField(
            controller: _registerPasswordController,
            label: 'Password',
            prefixIcon: Icons.lock_outline_rounded,
            obscureText: true,
            validator: (value) {
              if (value == null || value.isEmpty) return 'Password is required';
              if (value.length < 6) {
                return 'Password must be at least 6 characters';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          AuthTextField(
            controller: _registerConfirmController,
            label: 'Confirm Password',
            prefixIcon: Icons.lock_outline_rounded,
            obscureText: true,
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) => _onRegister(),
            validator: (value) {
              if (value != _registerPasswordController.text) {
                return 'Passwords do not match';
              }
              return null;
            },
          ),
          const SizedBox(height: 32),
          _buildSubmitButton('Create Account', isLoading, _onRegister, theme),
        ],
      ),
    );
  }

  Widget _buildSubmitButton(String text, bool isLoading, VoidCallback onPressed, ThemeData theme) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: LinearGradient(
          colors: [theme.colorScheme.primary, theme.colorScheme.secondary],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        boxShadow: [
          BoxShadow(
            color: theme.colorScheme.primary.withValues(alpha: 0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          padding: const EdgeInsets.symmetric(vertical: 18),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: isLoading
            ? const SizedBox(
                height: 24,
                width: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : Text(
                text,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
      ),
    );
  }

  Widget _buildDivider(ThemeData theme) {
    return Row(
      children: [
        Expanded(child: Divider(color: theme.colorScheme.outline.withValues(alpha: 0.5))),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            'OR',
            style: TextStyle(
              color: theme.colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Expanded(child: Divider(color: theme.colorScheme.outline.withValues(alpha: 0.5))),
      ],
    );
  }

  Widget _buildGoogleSignInButton(bool isLoading, ThemeData theme) {
    return OutlinedButton.icon(
      onPressed: isLoading ? null : () => ref.read(authProvider.notifier).signInWithGoogle(),
      icon: Image.asset(
        'assets/images/google.png',
        height: 24,
      ),
      label: const Text(
        'Continue with Google',
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: Colors.black87,
        ),
      ),
      style: OutlinedButton.styleFrom(
        backgroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 14),
        side: BorderSide(color: Colors.grey.shade300),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );
  }
}
