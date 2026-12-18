import 'package:campus_pulse/backend/cubit/auth_cubit.dart';
import 'package:campus_pulse/backend/cubit/navigation_cubit.dart';
import 'package:campus_pulse/configuration/routes/routes_name.dart';
import 'package:campus_pulse/data/service/firebase_service.dart';
import 'package:campus_pulse/data/service_locator.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _createAccount = false;
  bool _hidePassword = true;

  static const _blue = Color(0xFFFF6B4A);
  static const _deepBlue = Color(0xFFF2453D);
  static const _ink = Color(0xFF2B1B17);
  static const _canvas = Color(0xFFFFF8F3);

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthCubit, AuthState>(
      listenWhen: (previous, current) =>
          (!previous.isAuthenticated && current.isAuthenticated) ||
          (previous.error != current.error && current.error != null),
      listener: (context, state) {
        if (state.isAuthenticated) {
          Navigator.pushNamedAndRemoveUntil(context, RoutesName.homeScreen, (route) => false);
        } else if (state.error != null) {
          _message(state.error!);
          context.read<AuthCubit>().clearError();
        }
      },
      child: Scaffold(
        backgroundColor: _canvas,
        body: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          child: Column(children: [
            _hero(),
            Transform.translate(
              offset: const Offset(0, -44),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 440),
                    child: _card(),
                  ),
                ),
              ),
            ),
          ]),
        ),
      ),
    );
  }

  // ---- Top banner ----------------------------------------------------------------------------

  Widget _hero() => Container(
        width: double.infinity,
        padding: EdgeInsets.fromLTRB(24, MediaQuery.of(context).padding.top + 24, 24, 76),
        decoration: const BoxDecoration(
          gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [_deepBlue, _blue, Color(0xFFFF8A3D)]),
          borderRadius: BorderRadius.only(bottomLeft: Radius.circular(36), bottomRight: Radius.circular(36)),
        ),
        child: Stack(children: [
          Positioned(right: -60, top: -30, child: _orb(150, .10)),
          Positioned(left: -40, bottom: -50, child: _orb(110, .08)),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
                child: const Icon(Icons.bolt_rounded, color: _blue, size: 26),
              ),
              const SizedBox(width: 12),
              const Text('CampusPulse', style: TextStyle(fontSize: 21, color: Colors.white, fontWeight: FontWeight.w800, letterSpacing: -.4)),
            ]),
            const SizedBox(height: 30),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              child: Text(
                _createAccount ? 'Create your\nstudent profile' : 'Welcome back,\nready to grow?',
                key: ValueKey(_createAccount),
                style: const TextStyle(fontSize: 30, height: 1.15, fontWeight: FontWeight.w800, color: Colors.white, letterSpacing: -.8),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              _createAccount ? 'Get events, teams and internships matched to you.' : 'Pick up where you left off.',
              style: TextStyle(fontSize: 14.5, height: 1.4, color: Colors.white.withValues(alpha: .85)),
            ),
          ]),
        ]),
      );

  Widget _orb(double size, double alpha) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withValues(alpha: alpha)),
      );

  // ---- Form card -----------------------------------------------------------------------------

  Widget _card() => Container(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 22),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(28),
          boxShadow: [BoxShadow(color: _ink.withValues(alpha: .10), blurRadius: 30, offset: const Offset(0, 14))],
        ),
        child: Form(
          key: _formKey,
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            _modeToggle(),
            const SizedBox(height: 20),
            AnimatedSize(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOut,
              alignment: Alignment.topCenter,
              child: _createAccount
                  ? Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: _field(
                        controller: _nameController,
                        label: 'Full name',
                        icon: Icons.person_outline_rounded,
                        keyboardType: TextInputType.name,
                        textCapitalization: TextCapitalization.words,
                        validator: (v) => (v == null || v.trim().length < 2) ? 'Enter your name' : null,
                      ),
                    )
                  : const SizedBox(width: double.infinity),
            ),
            _field(
              controller: _emailController,
              label: 'College email',
              icon: Icons.mail_outline_rounded,
              keyboardType: TextInputType.emailAddress,
              validator: (v) => v != null && v.contains('@') ? null : 'Enter a valid email address',
            ),
            const SizedBox(height: 14),
            _field(
              controller: _passwordController,
              label: 'Password',
              icon: Icons.lock_outline_rounded,
              obscureText: _hidePassword,
              suffix: IconButton(
                onPressed: () => setState(() => _hidePassword = !_hidePassword),
                icon: Icon(_hidePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined, size: 20),
              ),
              validator: (v) {
                if (v == null || v.isEmpty) return 'Enter your password';
                if (_createAccount && v.length < 8) return 'Use at least 8 characters';
                return null;
              },
            ),
            Align(
              alignment: Alignment.centerRight,
              child: _createAccount
                  ? const SizedBox(height: 14)
                  : TextButton(onPressed: _resetPassword, child: const Text('Forgot password?', style: TextStyle(fontWeight: FontWeight.w600))),
            ),
            _primaryButton(),
            const SizedBox(height: 22),
            Row(children: [
              Expanded(child: Divider(color: const Color(0xFFF3E6DD))),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text('or continue with', style: TextStyle(fontSize: 12.5, color: const Color(0xFFA8978F))),
              ),
              Expanded(child: Divider(color: const Color(0xFFF3E6DD))),
            ]),
            const SizedBox(height: 18),
            Row(children: [
              Expanded(
                child: _socialButton(
                  icon: Icons.g_mobiledata_rounded,
                  iconSize: 30,
                  label: 'Google',
                  onTap: () => context.read<AuthCubit>().signInWithGoogle(),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _socialButton(icon: Icons.phone_iphone_rounded, iconSize: 20, label: 'Phone', onTap: _phoneSheet),
              ),
            ]),
            const SizedBox(height: 4),
          ]),
        ),
      );

  Widget _modeToggle() => Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(color: _canvas, borderRadius: BorderRadius.circular(16)),
        child: Row(children: [
          _toggleTab('Sign in', !_createAccount, () => _setMode(false)),
          _toggleTab('Create account', _createAccount, () => _setMode(true)),
        ]),
      );

  Widget _toggleTab(String label, bool active, VoidCallback onTap) => Expanded(
        child: GestureDetector(
          onTap: onTap,
          behavior: HitTestBehavior.opaque,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: active ? Colors.white : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
              boxShadow: active ? [BoxShadow(color: _ink.withValues(alpha: .08), blurRadius: 8, offset: const Offset(0, 2))] : null,
            ),
            alignment: Alignment.center,
            child: Text(
              label,
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: active ? _blue : const Color(0xFFA8978F)),
            ),
          ),
        ),
      );

  Widget _primaryButton() => BlocBuilder<AuthCubit, AuthState>(
        buildWhen: (p, c) => p.isSubmitting != c.isSubmitting,
        builder: (context, auth) => Container(
          height: 54,
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [_blue, Color(0xFFFF8A3D)]),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [BoxShadow(color: _blue.withValues(alpha: .30), blurRadius: 16, offset: const Offset(0, 6))],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: auth.isSubmitting ? null : _submit,
              child: Center(
                child: auth.isSubmitting
                    ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
                    : Text(
                        _createAccount ? 'Create account' : 'Sign in',
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white),
                      ),
              ),
            ),
          ),
        ),
      );

  Widget _socialButton({required IconData icon, required double iconSize, required String label, required VoidCallback onTap}) =>
      SizedBox(
        height: 50,
        child: OutlinedButton.icon(
          onPressed: onTap,
          icon: Icon(icon, size: iconSize, color: _ink),
          label: Text(label, style: const TextStyle(fontWeight: FontWeight.w700, color: _ink)),
          style: OutlinedButton.styleFrom(
            side: BorderSide(color: const Color(0xFFF3E6DD)),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          ),
        ),
      );

  Widget _field({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required String? Function(String?) validator,
    TextInputType? keyboardType,
    TextCapitalization textCapitalization = TextCapitalization.none,
    bool obscureText = false,
    Widget? suffix,
  }) =>
      TextFormField(
        controller: controller,
        validator: validator,
        keyboardType: keyboardType,
        textCapitalization: textCapitalization,
        obscureText: obscureText,
        style: const TextStyle(fontSize: 15.5, color: _ink),
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, size: 21),
          suffixIcon: suffix,
          filled: true,
          fillColor: _canvas,
          contentPadding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: const Color(0xFFF3E6DD))),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: _blue, width: 1.6)),
          errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Color(0xFFD64545))),
          focusedErrorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Color(0xFFD64545), width: 1.6)),
        ),
      );

  // ---- Actions -------------------------------------------------------------------------------

  void _setMode(bool create) {
    if (_createAccount == create) return;
    _formKey.currentState?.reset();
    setState(() => _createAccount = create);
  }

  Future<void> _resetPassword() async {
    final email = _emailController.text.trim();
    if (!email.contains('@')) return _message('Enter your email above first.');
    try {
      await getIt<FirebaseService>().sendPasswordReset(email);
      _message('If an account exists, a reset link was sent to $email.');
    } catch (e) {
      _message(FirebaseService.friendlyError(e));
    }
  }

  /// Phone sign-in: enter the number, then the 6-digit SMS code.
  void _phoneSheet() {
    final auth = context.read<AuthCubit>();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (_) => _PhoneSheet(auth: auth),
    );
  }

  void _submit() {
    if (_formKey.currentState?.validate() ?? false) {
      FocusScope.of(context).unfocus();
      context.read<NavigationCubit>().selectTab(0);
      final auth = context.read<AuthCubit>();
      final email = _emailController.text;
      final password = _passwordController.text;
      if (_createAccount) {
        auth.register(email: email, password: password, fullName: _nameController.text);
      } else {
        auth.signIn(email: email, password: password);
      }
    }
  }

  void _message(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
    );
  }
}

/// Phone OTP bottom sheet. Owns its controllers so they are disposed only after the sheet is gone.
class _PhoneSheet extends StatefulWidget {
  const _PhoneSheet({required this.auth});

  final AuthCubit auth;

  @override
  State<_PhoneSheet> createState() => _PhoneSheetState();
}

class _PhoneSheetState extends State<_PhoneSheet> {
  static const _blue = Color(0xFFFF6B4A);
  static const _ink = Color(0xFF2B1B17);
  static const _canvas = Color(0xFFFFF8F3);

  final _phone = TextEditingController(text: '+91 ');
  final _code = TextEditingController();
  bool _sent = false;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _phone.dispose();
    _code.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    if (!_sent) {
      final err = await widget.auth.sendPhoneOtp(_phone.text);
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = err;
        _sent = err == null;
      });
    } else {
      final code = _code.text;
      Navigator.of(context).pop();
      widget.auth.verifyPhoneOtp(code);
    }
  }

  InputDecoration _decoration(String label, IconData? icon) => InputDecoration(
        labelText: label.isEmpty ? null : label,
        prefixIcon: icon == null ? null : Icon(icon, size: 21),
        filled: true,
        fillColor: _canvas,
        contentPadding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: _blue, width: 1.6)),
      );

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(24, 4, 24, MediaQuery.of(context).viewInsets.bottom + 24),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Align(
          alignment: Alignment.centerLeft,
          child: Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(color: _blue.withValues(alpha: .10), borderRadius: BorderRadius.circular(16)),
            child: Icon(_sent ? Icons.sms_outlined : Icons.phone_iphone_rounded, color: _blue),
          ),
        ),
        const SizedBox(height: 16),
        Text(_sent ? 'Enter the code' : 'Sign in with your phone',
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: _ink, letterSpacing: -.4)),
        const SizedBox(height: 6),
        Text(
          _sent ? 'We sent a 6-digit code to ${_phone.text.trim()}.' : 'We will text you a verification code. Include your country code.',
          style: TextStyle(fontSize: 14, height: 1.4, color: const Color(0xFF7A6A64)),
        ),
        const SizedBox(height: 18),
        if (!_sent)
          TextField(
            controller: _phone,
            keyboardType: TextInputType.phone,
            autofocus: true,
            style: const TextStyle(fontSize: 17, letterSpacing: .5, color: _ink),
            decoration: _decoration('Phone number', Icons.phone_outlined),
          )
        else
          TextField(
            controller: _code,
            keyboardType: TextInputType.number,
            autofocus: true,
            maxLength: 6,
            textAlign: TextAlign.center,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            style: const TextStyle(fontSize: 28, letterSpacing: 12, fontWeight: FontWeight.w700, color: _ink),
            decoration: _decoration('', null).copyWith(counterText: '', hintText: '------'),
            onChanged: (v) {
              if (v.length == 6) _submit();
            },
          ),
        if (_error != null)
          Padding(padding: const EdgeInsets.only(top: 10), child: Text(_error!, style: const TextStyle(color: Color(0xFFD64545), fontSize: 13.5))),
        const SizedBox(height: 18),
        SizedBox(
          height: 52,
          child: FilledButton(
            onPressed: _busy ? null : _submit,
            style: FilledButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
            child: _busy
                ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
                : Text(_sent ? 'Verify and sign in' : 'Send code', style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700)),
          ),
        ),
        if (_sent)
          TextButton(
            onPressed: _busy
                ? null
                : () => setState(() {
                      _sent = false;
                      _code.clear();
                    }),
            child: const Text('Use a different number'),
          ),
      ]),
    );
  }
}
