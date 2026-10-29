import 'package:campus_pulse/backend/cubit/auth_cubit.dart';
import 'package:campus_pulse/backend/cubit/navigation_cubit.dart';
import 'package:campus_pulse/configuration/routes/routes_name.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _createAccount = false;
  bool _hidePassword = true;

  static const _blue = Color(0xFF185FA5);
  static const _ink = Color(0xFF172B45);
  static const _canvas = Color(0xFFF5F8FC);

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthCubit, bool>(
      listenWhen: (previous, current) => !previous && current,
      listener: (context, signedIn) => Navigator.pushNamedAndRemoveUntil(
        context,
        RoutesName.homeScreen,
        (route) => false,
      ),
      child: Scaffold(
        backgroundColor: _canvas,
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 32),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _brandMark(),
                    const SizedBox(height: 36),
                    Text(
                      _createAccount ? 'Find your next opportunity.' : 'Your campus, moving forward.',
                      style: const TextStyle(fontSize: 30, height: 1.15, fontWeight: FontWeight.w800, color: _ink, letterSpacing: -0.8),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      _createAccount
                          ? 'Create your student profile and get opportunities picked for you.'
                          : 'One place for events, teams and the next step in your career.',
                      style: TextStyle(fontSize: 15, height: 1.5, color: Colors.blueGrey.shade600),
                    ),
                    const SizedBox(height: 28),
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24), boxShadow: [
                        BoxShadow(color: _ink.withOpacity(.06), blurRadius: 24, offset: const Offset(0, 10)),
                      ]),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(_createAccount ? 'Create account' : 'Welcome back', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: _ink)),
                            const SizedBox(height: 18),
                            _field(
                              controller: _emailController,
                              label: 'College email',
                              icon: Icons.mail_outline_rounded,
                              keyboardType: TextInputType.emailAddress,
                              validator: (value) => value != null && value.contains('@') ? null : 'Enter a valid email address',
                            ),
                            const SizedBox(height: 14),
                            _field(
                              controller: _passwordController,
                              label: 'Password',
                              icon: Icons.lock_outline_rounded,
                              obscureText: _hidePassword,
                              suffix: IconButton(
                                onPressed: () => setState(() => _hidePassword = !_hidePassword),
                                icon: Icon(_hidePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined, size: 19),
                              ),
                              validator: (value) => value != null && value.length >= 6 ? null : 'Use at least 6 characters',
                            ),
                            if (!_createAccount)
                              Align(
                                alignment: Alignment.centerRight,
                                child: TextButton(onPressed: () => _message('Password reset will be available when your account is connected.'), child: const Text('Forgot password?')),
                              )
                            else
                              const SizedBox(height: 12),
                            SizedBox(
                              height: 52,
                              child: FilledButton(
                                onPressed: _submit,
                                style: FilledButton.styleFrom(backgroundColor: _blue, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                                child: Text(_createAccount ? 'Create student account' : 'Sign in', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                              ),
                            ),
                            const SizedBox(height: 16),
                            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                              Text(_createAccount ? 'Already have an account?' : 'New to CampusPulse?', style: TextStyle(color: Colors.blueGrey.shade600)),
                              TextButton(
                                onPressed: () => setState(() => _createAccount = !_createAccount),
                                child: Text(_createAccount ? 'Sign in' : 'Create account', style: const TextStyle(fontWeight: FontWeight.w700)),
                              ),
                            ]),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Center(child: Text('Built for students. Open to every opportunity.', style: TextStyle(fontSize: 12, color: Colors.blueGrey.shade500))),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _brandMark() => Row(children: [
        Container(width: 42, height: 42, decoration: BoxDecoration(color: _blue, borderRadius: BorderRadius.circular(14)), child: const Icon(Icons.bolt_rounded, color: Colors.white)),
        const SizedBox(width: 11),
        const Text('CampusPulse', style: TextStyle(fontSize: 20, color: _ink, fontWeight: FontWeight.w800, letterSpacing: -.4)),
      ]);

  Widget _field({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required String? Function(String?) validator,
    TextInputType? keyboardType,
    bool obscureText = false,
    Widget? suffix,
  }) => TextFormField(
        controller: controller,
        validator: validator,
        keyboardType: keyboardType,
        obscureText: obscureText,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, size: 20),
          suffixIcon: suffix,
          filled: true,
          fillColor: _canvas,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: Colors.blueGrey.shade50)),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: _blue, width: 1.5)),
        ),
      );

  void _submit() {
    if (_formKey.currentState?.validate() ?? false) {
      context.read<NavigationCubit>().selectTab(0);
      context.read<AuthCubit>().signIn();
    }
  }

  void _message(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }
}
