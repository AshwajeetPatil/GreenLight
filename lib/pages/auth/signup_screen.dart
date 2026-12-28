import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../core/theme/app_theme.dart';
import '../../core/localization/app_strings.dart';
import '../../data/local_db_service.dart';
import '../../widgets/brand_logo.dart';
import '../home/home_page.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _pincodeCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  String _selectedRole = 'Farmer';
  bool _obscurePassword = true;
  String? _errorText;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _pincodeCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  bool _isValidEmail(String email) {
    return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email);
  }

  Future<void> _handleSignup() async {
    FocusScope.of(context).unfocus();
    final name = _nameCtrl.text.trim();
    final email = _emailCtrl.text.trim();
    final pincode = _pincodeCtrl.text.trim();
    final password = _passCtrl.text;

    if (name.isEmpty) {
      setState(() => _errorText = AppStrings.tr('err_required_name'));
      return;
    }
    if (!_isValidEmail(email)) {
      setState(() => _errorText = AppStrings.tr('err_invalid_email'));
      return;
    }
    if (!RegExp(r'^\d{6}$').hasMatch(pincode)) {
      setState(() => _errorText = AppStrings.tr('err_invalid_pincode'));
      return;
    }
    if (password.length < 6) {
      setState(() => _errorText = AppStrings.tr('err_short_password'));
      return;
    }

    setState(() => _errorText = null);
    appRoleNotifier.value = _selectedRole;
    final userBox = Hive.box(LocalDbService.userBoxName);
    await userBox.put('name', name);
    await userBox.put('email', email);
    await userBox.put('pincode', pincode);
    await userBox.put('role', _selectedRole);
    await userBox.put('is_logged_in', true);

    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const HomePage()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ValueListenableBuilder<String>(
      valueListenable: appLanguageNotifier,
      builder: (context, lang, _) {
        return GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          child: Scaffold(
            backgroundColor: isDark ? AppTheme.darkBg : AppTheme.lightBg,
            body: SafeArea(
              child: SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Center(
                    child: BrandLogo(isInitialsOnly: false, fontSize: 36, showSubtitle: false),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    AppStrings.tr('create_account'),
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: isDark ? AppTheme.darkText : AppTheme.lightText,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Public Role Selector (Farmer, Buyer, Learner)
                  Text(
                    AppStrings.tr('select_role'),
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13.5,
                      fontWeight: FontWeight.bold,
                      color: isDark ? AppTheme.darkText : AppTheme.lightText,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      ChoiceChip(
                        label: Text(AppStrings.tr('role_farmer')),
                        selected: _selectedRole == 'Farmer',
                        selectedColor: AppTheme.primaryGreen,
                        labelStyle: TextStyle(color: _selectedRole == 'Farmer' ? Colors.white : null),
                        onSelected: (_) => setState(() => _selectedRole = 'Farmer'),
                      ),
                      ChoiceChip(
                        label: Text(AppStrings.tr('role_buyer')),
                        selected: _selectedRole == 'Buyer',
                        selectedColor: AppTheme.primaryGreen,
                        labelStyle: TextStyle(color: _selectedRole == 'Buyer' ? Colors.white : null),
                        onSelected: (_) => setState(() => _selectedRole = 'Buyer'),
                      ),
                      ChoiceChip(
                        label: Text(AppStrings.tr('role_learner')),
                        selected: _selectedRole == 'Learner',
                        selectedColor: AppTheme.primaryGreen,
                        labelStyle: TextStyle(color: _selectedRole == 'Learner' ? Colors.white : null),
                        onSelected: (_) => setState(() => _selectedRole = 'Learner'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  _inputField(AppStrings.tr('full_name'), AppStrings.tr('enter_name'), _nameCtrl, Icons.person_outline, isDark),
                  const SizedBox(height: 12),
                  _inputField(AppStrings.tr('email'), AppStrings.tr('enter_email'), _emailCtrl, Icons.email_outlined, isDark),
                  const SizedBox(height: 12),
                  _inputField(AppStrings.tr('pincode'), AppStrings.tr('enter_pincode'), _pincodeCtrl, Icons.location_on_outlined, isDark, isNumeric: true, maxLength: 6),
                  const SizedBox(height: 12),
                  _inputField(AppStrings.tr('password'), AppStrings.tr('enter_password'), _passCtrl, Icons.lock_outline, isDark, isPass: true),
                  if (_errorText != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      _errorText!,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Colors.redAccent,
                      ),
                    ),
                  ],
                  const SizedBox(height: 24),

                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryGreen,
                        foregroundColor: Colors.white,
                        shape: const StadiumBorder(),
                      ),
                      onPressed: _handleSignup,
                      child: Text(
                        AppStrings.tr('signup_btn'),
                        style: GoogleFonts.plusJakartaSans(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Center(
                    child: GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Text(
                        '${AppStrings.tr('already_have_account')}${AppStrings.tr('login_btn')}',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primaryGreen,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        );
      },
    );
  }

  Widget _inputField(
    String label,
    String hint,
    TextEditingController ctrl,
    IconData icon,
    bool isDark, {
    bool isPass = false,
    bool isNumeric = false,
    int? maxLength,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 13.5,
            fontWeight: FontWeight.bold,
            color: isDark ? AppTheme.darkText : AppTheme.lightText,
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: ctrl,
          obscureText: isPass ? _obscurePassword : false,
          keyboardType: isNumeric ? TextInputType.number : TextInputType.text,
          maxLength: maxLength,
          style: GoogleFonts.plusJakartaSans(color: isDark ? AppTheme.darkText : AppTheme.lightText),
          decoration: InputDecoration(
            counterText: '',
            hintText: hint,
            prefixIcon: Icon(icon, color: AppTheme.primaryGreen),
            suffixIcon: isPass
                ? IconButton(
                    icon: Icon(
                      _obscurePassword ? Icons.visibility_off : Icons.visibility,
                      color: Colors.grey,
                    ),
                    onPressed: () =>
                        setState(() => _obscurePassword = !_obscurePassword),
                  )
                : null,
            filled: true,
            fillColor: isDark ? AppTheme.darkInput : AppTheme.lightInput,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
          ),
        ),
      ],
    );
  }
}