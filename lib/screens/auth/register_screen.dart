import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../providers/auth_provider.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey      = GlobalKey<FormState>();
  final _nameCtrl     = TextEditingController();
  final _emailCtrl    = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _ageCtrl      = TextEditingController();
  bool  _obscure      = true;
  bool  _isLoading    = false;
  String _fitnessLevel = 'beginner';

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _ageCtrl.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final auth    = context.read<AuthProvider>();
    final success = await auth.register(
      email:        _emailCtrl.text.trim(),
      password:     _passwordCtrl.text.trim(),
      name:         _nameCtrl.text.trim(),
      age:          int.tryParse(_ageCtrl.text.trim()) ?? 0,
      fitnessLevel: _fitnessLevel,
    );

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (success) context.go('/home');
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 32),

                // Header
                Text(
                  'Create account',
                  style: Theme.of(context).textTheme.displayMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  'Join OutReady and start tracking outdoor conditions.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 36),

                // Name
                TextFormField(
                  controller: _nameCtrl,
                  style: const TextStyle(color: AppColors.textPrimary),
                  decoration: const InputDecoration(
                    hintText:   AppStrings.name,
                    prefixIcon: Icon(Icons.person_outline,
                        color: AppColors.textHint),
                  ),
                  validator: (v) => v == null || v.isEmpty
                      ? AppStrings.errorEmptyField
                      : null,
                ),
                const SizedBox(height: 16),

                // Email
                TextFormField(
                  controller:   _emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  style: const TextStyle(color: AppColors.textPrimary),
                  decoration: const InputDecoration(
                    hintText:   AppStrings.email,
                    prefixIcon: Icon(Icons.email_outlined,
                        color: AppColors.textHint),
                  ),
                  validator: (v) {
                    if (v == null || v.isEmpty) {
                      return AppStrings.errorEmptyField;
                    }
                    if (!v.contains('@')) {
                      return AppStrings.errorInvalidEmail;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // Password
                TextFormField(
                  controller:  _passwordCtrl,
                  obscureText: _obscure,
                  style: const TextStyle(color: AppColors.textPrimary),
                  decoration: InputDecoration(
                    hintText:   AppStrings.password,
                    prefixIcon: const Icon(Icons.lock_outline,
                        color: AppColors.textHint),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscure
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        color: AppColors.textHint,
                      ),
                      onPressed: () =>
                          setState(() => _obscure = !_obscure),
                    ),
                  ),
                  validator: (v) {
                    if (v == null || v.isEmpty) {
                      return AppStrings.errorEmptyField;
                    }
                    if (v.length < 6) {
                      return AppStrings.errorWeakPassword;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // Age
                TextFormField(
                  controller:   _ageCtrl,
                  keyboardType: TextInputType.number,
                  style: const TextStyle(color: AppColors.textPrimary),
                  decoration: const InputDecoration(
                    hintText:   AppStrings.age,
                    prefixIcon: Icon(Icons.cake_outlined,
                        color: AppColors.textHint),
                  ),
                  validator: (v) => v == null || v.isEmpty
                      ? AppStrings.errorEmptyField
                      : null,
                ),
                const SizedBox(height: 24),

                // Fitness level
                Text(
                  AppStrings.fitnessLevel,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _FitnessChip(
                      label:     AppStrings.beginner,
                      selected:  _fitnessLevel == 'beginner',
                      onTap: () =>
                          setState(() => _fitnessLevel = 'beginner'),
                    ),
                    const SizedBox(width: 8),
                    _FitnessChip(
                      label:     AppStrings.intermediate,
                      selected:  _fitnessLevel == 'intermediate',
                      onTap: () =>
                          setState(() => _fitnessLevel = 'intermediate'),
                    ),
                    const SizedBox(width: 8),
                    _FitnessChip(
                      label:     AppStrings.advanced,
                      selected:  _fitnessLevel == 'advanced',
                      onTap: () =>
                          setState(() => _fitnessLevel = 'advanced'),
                    ),
                  ],
                ),
                const SizedBox(height: 32),

                // Error message
                if (auth.errorMessage != null) ...[
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color:        AppColors.aqUnhealthy.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                          color: AppColors.aqUnhealthy.withOpacity(0.3)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.error_outline,
                            color: AppColors.aqUnhealthy, size: 16),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            auth.errorMessage!,
                            style: const TextStyle(
                              color:    AppColors.aqUnhealthy,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

                // Register button
                ElevatedButton(
                  onPressed: _isLoading ? null : _register,
                  child: _isLoading
                      ? const SizedBox(
                          width:  20,
                          height: 20,
                          child:  CircularProgressIndicator(
                            color:       Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Text(AppStrings.register),
                ),
                const SizedBox(height: 24),

                // Login link
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      AppStrings.hasAccount,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    TextButton(
                      onPressed: () => context.go('/login'),
                      child: const Text(AppStrings.login),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FitnessChip extends StatelessWidget {
  final String label;
  final bool   selected;
  final VoidCallback onTap;

  const _FitnessChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.primary
              : AppColors.backgroundInput,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.border,
            width: 0.5,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color:      selected
                ? Colors.white
                : AppColors.textSecondary,
            fontSize:   13,
            fontWeight: selected
                ? FontWeight.w600
                : FontWeight.w400,
          ),
        ),
      ),
    );
  }
}