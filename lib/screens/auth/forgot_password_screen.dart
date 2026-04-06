import 'package:flutter/material.dart';
import '../../app_theme.dart';
import '../../services/data_service.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _emailCtrl = TextEditingController();
  final _newPassCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  final DataService _dataService = DataService();

  bool _obscureNew = true;
  bool _obscureConfirm = true;
  bool _loading = false;
  bool _success = false;

  Future<void> _resetPassword() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);

    final error = await _dataService.resetPassword(
      email: _emailCtrl.text.trim(),
      newPassword: _newPassCtrl.text,
    );

    if (!mounted) return;
    setState(() => _loading = false);

    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(error, style: const TextStyle(fontSize: 18)),
        backgroundColor: AppTheme.danger,
      ));
    } else {
      setState(() => _success = true);
    }
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _newPassCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.surface,
      appBar: AppBar(
        title: const Text('Reset Password'),
        backgroundColor: AppTheme.primary,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: _success ? _buildSuccessView(context) : _buildFormView(),
      ),
    );
  }

  // ── Success state ─────────────────────────────────────────────────────────

  Widget _buildSuccessView(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 40),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: AppTheme.success.withOpacity(0.1),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
                color: AppTheme.success.withOpacity(0.4), width: 2),
          ),
          child: const Column(
            children: [
              Icon(Icons.check_circle_rounded,
                  color: AppTheme.success, size: 70),
              SizedBox(height: 16),
              Text(
                'Password Reset!',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.success,
                ),
              ),
              SizedBox(height: 10),
              Text(
                'Your password has been updated successfully.\nPlease sign in with your new password.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 19, height: 1.5, color: Colors.black87),
              ),
            ],
          ),
        ),
        const SizedBox(height: 32),
        SizedBox(
          width: double.infinity,
          height: 70,
          child: ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              elevation: 4,
            ),
            icon: const Icon(Icons.login_rounded, size: 30),
            label: const Text('Go to Sign In',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            onPressed: () =>
                Navigator.popUntil(context, (route) => route.isFirst),
          ),
        ),
      ],
    );
  }

  // ── Form state ────────────────────────────────────────────────────────────

  Widget _buildFormView() {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Info banner
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppTheme.primary.withOpacity(0.08),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                  color: AppTheme.primary.withOpacity(0.2), width: 1.5),
            ),
            child: const Row(
              children: [
                Icon(Icons.lock_reset_rounded,
                    color: AppTheme.primary, size: 44),
                SizedBox(width: 14),
                Expanded(
                  child: Text(
                    'Enter your email and choose\na new password.',
                    style: TextStyle(fontSize: 18, height: 1.5),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),

          // Email
          TextFormField(
            controller: _emailCtrl,
            style: const TextStyle(fontSize: 20),
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(
              labelText: 'Your Email Address',
              prefixIcon: Icon(Icons.email_rounded, size: 28),
            ),
            validator: (v) {
              if (v == null || v.trim().isEmpty) return 'Enter your email';
              if (!v.contains('@')) return 'Enter a valid email';
              return null;
            },
          ),
          const SizedBox(height: 18),

          // New password
          TextFormField(
            controller: _newPassCtrl,
            style: const TextStyle(fontSize: 20),
            obscureText: _obscureNew,
            decoration: InputDecoration(
              labelText: 'New Password',
              prefixIcon: const Icon(Icons.lock_rounded, size: 28),
              suffixIcon: IconButton(
                icon: Icon(
                  _obscureNew
                      ? Icons.visibility_rounded
                      : Icons.visibility_off_rounded,
                  size: 28,
                ),
                onPressed: () => setState(() => _obscureNew = !_obscureNew),
              ),
            ),
            validator: (v) {
              if (v == null || v.isEmpty) return 'Enter a new password';
              if (v.length < 6) return 'Password must be at least 6 characters';
              return null;
            },
          ),
          const SizedBox(height: 18),

          // Confirm new password
          TextFormField(
            controller: _confirmCtrl,
            style: const TextStyle(fontSize: 20),
            obscureText: _obscureConfirm,
            decoration: InputDecoration(
              labelText: 'Confirm New Password',
              prefixIcon: const Icon(Icons.lock_outline_rounded, size: 28),
              suffixIcon: IconButton(
                icon: Icon(
                  _obscureConfirm
                      ? Icons.visibility_rounded
                      : Icons.visibility_off_rounded,
                  size: 28,
                ),
                onPressed: () =>
                    setState(() => _obscureConfirm = !_obscureConfirm),
              ),
            ),
            validator: (v) {
              if (v == null || v.isEmpty) return 'Confirm your new password';
              if (v != _newPassCtrl.text) return 'Passwords do not match';
              return null;
            },
          ),

          const SizedBox(height: 32),

          // Submit button
          SizedBox(
            width: double.infinity,
            height: 72,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                elevation: 4,
              ),
              icon: _loading
                  ? const SizedBox(
                      width: 26,
                      height: 26,
                      child: CircularProgressIndicator(
                          color: Colors.white, strokeWidth: 3),
                    )
                  : const Icon(Icons.lock_reset_rounded, size: 32),
              label: Text(
                _loading ? 'Resetting...' : 'Reset Password',
                style:
                    const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              onPressed: _loading ? null : _resetPassword,
            ),
          ),

          const SizedBox(height: 20),

          // Back link
          Center(
            child: TextButton.icon(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.arrow_back_rounded, size: 24),
              label: const Text(
                'Back to Sign In',
                style:
                    TextStyle(fontSize: 19, fontWeight: FontWeight.w600),
              ),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}
