import 'package:flutter/material.dart';

import '../state/jobfinder_state.dart';
import '../widgets/feedback.dart';

class AuthPage extends StatefulWidget {
  const AuthPage(this.state, {super.key});
  final JobFinderState state;
  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final form = GlobalKey<FormState>();
  final name = TextEditingController();
  final email = TextEditingController();
  final password = TextEditingController();
  final confirmation = TextEditingController();
  bool register = false;

  @override
  void dispose() {
    for (final controller in [name, email, password, confirmation]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> submit() async {
    if (!form.currentState!.validate()) return;
    final data = {'email': email.text.trim(), 'password': password.text};
    if (!register) {
      await perform(context, () => widget.state.login(data), 'Login berhasil.');
      return;
    }
    final ok = await perform(
      context,
      () => widget.state.register({
        ...data,
        'name': name.text.trim(),
        'password_confirmation': confirmation.text,
      }),
      'Registrasi berhasil. Silakan login.',
    );
    if (ok && mounted) setState(() => register = false);
  }

  Widget field(
    String label,
    TextEditingController controller, {
    bool secret = false,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: TextFormField(
      controller: controller,
      obscureText: secret,
      keyboardType: controller == email ? TextInputType.emailAddress : null,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
      validator: (value) =>
          value == null || value.trim().isEmpty ? 'Wajib diisi' : null,
    ),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Form(
            key: form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Icon(
                  Icons.work_outline,
                  size: 52,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(height: 12),
                Text(
                  'JobFinder',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineLarge,
                ),
                const Text(
                  'Portal Lowongan Kerja Kabupaten Bandung',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                if (register) field('Nama lengkap', name),
                field('Email', email),
                field('Kata sandi', password, secret: true),
                if (register)
                  field('Konfirmasi kata sandi', confirmation, secret: true),
                if (widget.state.busy) const LinearProgressIndicator(),
                FilledButton(
                  onPressed: widget.state.busy ? null : submit,
                  child: Text(register ? 'Daftar' : 'Masuk'),
                ),
                TextButton(
                  onPressed: widget.state.busy
                      ? null
                      : () => setState(() => register = !register),
                  child: Text(
                    register ? 'Kembali ke login' : 'Daftar sebagai pelamar',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
