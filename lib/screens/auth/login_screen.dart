import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../constants/colors.dart';
import '../../constants/text_styles.dart';
import '../../constants/app_constants.dart';
import '../../widgets/action_button.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  late PageController _pageController;
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.primaryGradient),
        child: SafeArea(
          child: Column(
            children: [
              // Logo section
              Padding(
                padding: const EdgeInsets.only(top: 24),
                child: Column(
                  children: [
                    Container(
                      width: 80,
                      height: 80,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white,
                      ),
                      child: const Center(
                        child: Text('🎓', style: TextStyle(fontSize: 48)),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'EduKids',
                      style: AppTextStyles.displaySmall.copyWith(
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
              // Tab indicator
              Padding(
                padding: const EdgeInsets.only(top: 24, bottom: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildTabIndicator(0, 'Masuk'),
                    const SizedBox(width: 32),
                    _buildTabIndicator(1, 'Daftar'),
                  ],
                ),
              ),
              // Forms
              Expanded(
                child: PageView(
                  controller: _pageController,
                  onPageChanged: (page) {
                    setState(() => _currentPage = page);
                    context.read<AuthProvider>().clearError();
                  },
                  children: const [LoginForm(), RegisterForm()],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTabIndicator(int pageIndex, String label) {
    final isActive = _currentPage == pageIndex;
    return GestureDetector(
      onTap: () {
        _pageController.animateToPage(
          pageIndex,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
      },
      child: Column(
        children: [
          Text(
            label,
            style: AppTextStyles.headlineMedium.copyWith(
              color: isActive ? Colors.white : Colors.white.withOpacity(0.6),
            ),
          ),
          if (isActive)
            Container(
              width: 80,
              height: 4,
              margin: const EdgeInsets.only(top: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
        ],
      ),
    );
  }
}

class LoginForm extends StatefulWidget {
  const LoginForm({super.key});

  @override
  State<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<LoginForm> {
  late TextEditingController _emailController;
  late TextEditingController _passwordController;
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController();
    _passwordController = TextEditingController();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _login() async {
    if (!_formKey.currentState!.validate()) return;

    try {
      final authProvider = context.read<AuthProvider>();
      final success = await authProvider.loginWithEmail(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );

      if (!mounted) return; // Check if widget still mounted

      if (success) {
        // Clear error on success
        authProvider.clearError();
        Navigator.of(context).pushReplacementNamed('/home');
      } else {
        // Error is already set in authProvider, show it via Consumer
        if (mounted) {
          FocusScope.of(context).unfocus();
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: AppColors.error,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    }
  }

  void _showForgotPasswordDialog() {
    final emailController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Reset Password'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Masukkan email Anda untuk menerima instruksi reset password.',
                style: TextStyle(fontSize: 14),
              ),
              const SizedBox(height: 16),
              _buildInputField(
                controller: emailController,
                label: 'Email',
                icon: '✉️',
                validator: (value) {
                  if (value?.isEmpty ?? true) return 'Email diperlukan';
                  if (!value!.contains('@')) return 'Email tidak valid';
                  return null;
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () async {
              if (formKey.currentState!.validate()) {
                final authProvider = context.read<AuthProvider>();
                final success = await authProvider.sendPasswordResetEmail(
                  emailController.text.trim(),
                );
                
                if (mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        success
                            ? 'Email reset password telah dikirim!'
                            : (authProvider.error ?? 'Gagal mengirim email reset'),
                      ),
                      backgroundColor: success ? AppColors.success : AppColors.error,
                    ),
                  );
                }
              }
            },
            child: const Text('Kirim', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          // Error message
          Consumer<AuthProvider>(
            builder: (context, authProvider, _) {
              if (authProvider.error != null) {
                return Container(
                  padding: const EdgeInsets.all(12),
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: AppColors.error.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.error),
                  ),
                  child: Text(
                    authProvider.error!,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.error,
                    ),
                  ),
                );
              }
              return const SizedBox.shrink();
            },
          ),
          // Form
          Form(
            key: _formKey,
            child: Column(
              children: [
                // Email field
                _buildInputField(
                  controller: _emailController,
                  label: 'Email',
                  icon: '✉️',
                  validator: (value) {
                    if (value?.isEmpty ?? true) return 'Email diperlukan';
                    if (!value!.contains('@')) return 'Email tidak valid';
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                // Password field
                _buildInputField(
                  controller: _passwordController,
                  label: 'Password',
                  icon: '🔐',
                  isPassword: true,
                  validator: (value) {
                    if (value?.isEmpty ?? true) return 'Password diperlukan';
                    if (value!.length < 6) return 'Password minimal 6 karakter';
                    return null;
                  },
                ),
                // Forgot password link
                Align(
                  alignment: Alignment.centerRight,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 8, right: 4),
                    child: TextButton(
                      onPressed: _showForgotPasswordDialog,
                      child: Text(
                        'Lupa Password?',
                        style: AppTextStyles.bodySmall.copyWith(
                          color: Colors.white.withOpacity(0.85),
                          decoration: TextDecoration.underline,
                          decorationColor: Colors.white.withOpacity(0.6),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          // Login button
          Consumer<AuthProvider>(
            builder: (context, authProvider, _) {
              return ActionButton(
                label: 'Masuk',
                onPressed: _login,
                isLoading: authProvider.isLoading,
                backgroundColor: const Color.fromARGB(255, 0, 0, 0),
              );
            },
          ),
          const SizedBox(height: 20),
          // Divider
          Row(
            children: [
              Expanded(
                child: Container(
                  height: 1,
                  color: Colors.white.withOpacity(0.3),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  'atau',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: Colors.white.withOpacity(0.7),
                  ),
                ),
              ),
              Expanded(
                child: Container(
                  height: 1,
                  color: Colors.white.withOpacity(0.3),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          // Google sign in button
          Consumer<AuthProvider>(
            builder: (context, authProvider, _) {
              return Container(
                width: double.infinity,
                height: 56,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 8,
                    ),
                  ],
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: authProvider.isLoading
                        ? null
                        : () async {
                            try {
                              final success = await authProvider
                                  .loginWithGoogle();
                              if (success && mounted) {
                                Navigator.of(
                                  context,
                                ).pushReplacementNamed('/home');
                              }
                            } catch (e) {
                              if (mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('Google Sign-In Error: $e'),
                                    backgroundColor: AppColors.error,
                                    duration: const Duration(seconds: 4),
                                  ),
                                );
                              }
                            }
                          },
                    borderRadius: BorderRadius.circular(16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text('🔵', style: TextStyle(fontSize: 24)),
                        const SizedBox(width: 12),
                        Text(
                          authProvider.isLoading
                              ? 'Loading...'
                              : 'Masuk dengan Google',
                          style: AppTextStyles.buttonMedium.copyWith(
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required String label,
    required String icon,
    bool isPassword = false,
    String? Function(String?)? validator,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 8),
        ],
      ),
      child: TextFormField(
        controller: controller,
        obscureText: isPassword,
        validator: validator,
        decoration: InputDecoration(
          prefixIcon: Padding(
            padding: const EdgeInsets.all(12),
            child: Text(icon, style: const TextStyle(fontSize: 20)),
          ),
          label: Text(label),
          labelStyle: AppTextStyles.bodyMedium.copyWith(
            color: AppColors.primary.withOpacity(0.7),
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 16,
          ),
          errorStyle: AppTextStyles.bodySmall.copyWith(
            color: AppColors.error,
            fontWeight: FontWeight.w600,
          ),
          helperText: '', // Prevent height change when error shows
          helperStyle: const TextStyle(height: 0, color: Colors.transparent),
        ),
      ),
    );
  }
}

class RegisterForm extends StatefulWidget {
  const RegisterForm({super.key});

  @override
  State<RegisterForm> createState() => _RegisterFormState();
}

class _RegisterFormState extends State<RegisterForm> {
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _passwordController;
  int _selectedAge = 5;
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _emailController = TextEditingController();
    _passwordController = TextEditingController();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _register() async {
    if (!_formKey.currentState!.validate()) return;

    try {
      final authProvider = context.read<AuthProvider>();
      final success = await authProvider.registerWithEmail(
        email: _emailController.text.trim(),
        password: _passwordController.text,
        name: _nameController.text,
        age: _selectedAge,
      );

      if (!mounted) return; // Check if widget still mounted

      if (success) {
        // Clear error on success
        authProvider.clearError();
        // Clear form
        _nameController.clear();
        _emailController.clear();
        _passwordController.clear();
        Navigator.of(context).pushReplacementNamed('/home');
      } else {
        // Error is already set in authProvider, show it via Consumer
        if (mounted) {
          FocusScope.of(context).unfocus();
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: AppColors.error,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          // Error message
          Consumer<AuthProvider>(
            builder: (context, authProvider, _) {
              if (authProvider.error != null) {
                return Container(
                  padding: const EdgeInsets.all(12),
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: AppColors.error.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.error),
                  ),
                  child: Text(
                    authProvider.error!,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.error,
                    ),
                  ),
                );
              }
              return const SizedBox.shrink();
            },
          ),
          // Form
          Form(
            key: _formKey,
            child: Column(
              children: [
                // Name field
                _buildInputField(
                  controller: _nameController,
                  label: 'Nama Anak',
                  icon: '👶',
                  validator: (value) {
                    if (value?.isEmpty ?? true) return 'Nama diperlukan';
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                // Email field
                _buildInputField(
                  controller: _emailController,
                  label: 'Email Orang Tua',
                  icon: '✉️',
                  validator: (value) {
                    if (value?.isEmpty ?? true) return 'Email diperlukan';
                    if (!value!.contains('@')) return 'Email tidak valid';
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                // Password field
                _buildInputField(
                  controller: _passwordController,
                  label: 'Password',
                  icon: '🔐',
                  isPassword: true,
                  validator: (value) {
                    if (value?.isEmpty ?? true) return 'Password diperlukan';
                    if (value!.length < 6) return 'Password minimal 6 karakter';
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                // Age dropdown
                Container(
                  decoration: BoxDecoration(
                    color: Colors.blue.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 8,
                      ),
                    ],
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: DropdownButton<int>(
                      value: _selectedAge,
                      isExpanded: true,
                      underline: const SizedBox.shrink(),
                      items: ageRange.map((age) {
                        return DropdownMenuItem(
                          value: age,
                          child: Text(
                            '🎂 Umur: $age tahun',
                            style: AppTextStyles.bodyMedium.copyWith(
                              color: Colors.black87,
                            ),
                          ),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => _selectedAge = value);
                        }
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
          // Register button
          Consumer<AuthProvider>(
            builder: (context, authProvider, _) {
              return ActionButton(
                label: 'Daftar',
                onPressed: _register,
                isLoading: authProvider.isLoading,
                backgroundColor: const Color.fromARGB(255, 0, 0, 0),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required String label,
    required String icon,
    bool isPassword = false,
    String? Function(String?)? validator,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.blue.withOpacity(0.15),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 8),
        ],
      ),
      child: TextFormField(
        controller: controller,
        obscureText: isPassword,
        validator: validator,
        style: const TextStyle(color: Colors.black87, fontSize: 16),
        decoration: InputDecoration(
          prefixIcon: Padding(
            padding: const EdgeInsets.all(12),
            child: Text(icon, style: const TextStyle(fontSize: 20)),
          ),
          label: Text(label),
          labelStyle: AppTextStyles.bodyMedium.copyWith(color: Colors.black54),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 12,
          ),
          errorStyle: AppTextStyles.bodySmall.copyWith(
            color: AppColors.error,
            fontWeight: FontWeight.w600,
          ),
          helperText: '',
          helperStyle: const TextStyle(height: 0, color: Colors.transparent),
        ),
      ),
    );
  }
}
