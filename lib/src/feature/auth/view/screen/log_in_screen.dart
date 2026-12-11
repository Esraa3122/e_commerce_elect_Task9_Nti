import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/style/store_theme.dart';
import '../../../../core/widget/validat.dart';
import '../../cubit/auth_cubit.dart';
import '../../cubit/auth_state.dart';

class LogInScreen extends StatefulWidget {
  const LogInScreen({super.key});
  @override
  State<LogInScreen> createState() => _LogInScreenState();
}

class _LogInScreenState extends State<LogInScreen> {
  final form = GlobalKey<FormState>();
  final email = TextEditingController(),
      password = TextEditingController(),
      name = TextEditingController(),
      phone = TextEditingController(),
      id = TextEditingController();
  bool register = false, obscure = true;
  String? gender;
  final random = Random.secure();
  late final registrationToken =
      base64Url.encode(List.generate(32, (_) => random.nextInt(256)));
  @override
  void dispose() {
    for (final c in [email, password, name, phone, id]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => BlocProvider(
      create: (_) => AuthCubit(),
      child: Scaffold(
          appBar: AppBar(title: const Wordmark(size: 29)),
          body: BlocConsumer<AuthCubit, AuthState>(listener: (context, state) {
            if (state is AuthFailure) {
              ScaffoldMessenger.of(context)
                  .showSnackBar(SnackBar(content: Text(state.message)));
            }
            if (state is AuthSuccess) {
              if (register) {
                setState(() => register = false);
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                    content: Text('Account created. Sign in to continue.')));
              } else {
                Navigator.pop(context, true);
              }
            }
          }, builder: (context, state) {
            final cubit = context.read<AuthCubit>(),
                loading = state is AuthLoading;
            Widget field(String label, TextEditingController controller,
                IconData icon, String? Function(String?) validator,
                {TextInputType? keyboard, bool secret = false}) {
              return Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: TextFormField(
                      controller: controller,
                      validator: validator,
                      keyboardType: keyboard,
                      obscureText: secret && obscure,
                      enabled: !loading,
                      autocorrect: !secret,
                      decoration: InputDecoration(
                          labelText: label,
                          prefixIcon: Icon(icon),
                          suffixIcon: secret
                              ? IconButton(
                                  tooltip: obscure
                                      ? 'Show password'
                                      : 'Hide password',
                                  onPressed: () =>
                                      setState(() => obscure = !obscure),
                                  icon: Icon(obscure
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined))
                              : null)));
            }

            return SafeArea(
                child: Center(
                    child: SingleChildScrollView(
                        padding: const EdgeInsets.all(20),
                        child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 460),
                            child: Reveal(
                                child: Glass(
                                    padding: const EdgeInsets.all(24),
                                    child: Form(
                                        key: form,
                                        child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.stretch,
                                            children: [
                                              Text(
                                                  register
                                                      ? 'Create an account'
                                                      : 'Welcome back',
                                                  style: const TextStyle(
                                                      fontSize: 32,
                                                      letterSpacing: -1.2,
                                                      fontWeight:
                                                          FontWeight.w700)),
                                              const SizedBox(height: 18),
                                              if (register) ...[
                                                Align(
                                                    alignment:
                                                        Alignment.centerLeft,
                                                    child: TextButton.icon(
                                                        onPressed: loading
                                                            ? null
                                                            : cubit.addImage,
                                                        icon: cubit.image ==
                                                                null
                                                            ? const Icon(Icons
                                                                .add_a_photo_outlined)
                                                            : CircleAvatar(
                                                                backgroundImage:
                                                                    MemoryImage(
                                                                        cubit
                                                                            .image!),
                                                                radius: 16),
                                                        label: Text(cubit
                                                                    .image ==
                                                                null
                                                            ? 'Add profile photo'
                                                            : 'Change photo'))),
                                                field(
                                                    'Full name',
                                                    name,
                                                    Icons.person_outline,
                                                    MyValidators
                                                        .displayNameValidator),
                                              ],
                                              field(
                                                  'Email address',
                                                  email,
                                                  Icons.alternate_email,
                                                  MyValidators.emailValidator,
                                                  keyboard: TextInputType
                                                      .emailAddress),
                                              field(
                                                  'Password',
                                                  password,
                                                  Icons.lock_outline,
                                                  MyValidators
                                                      .passwordValidator,
                                                  secret: true),
                                              if (register) ...[
                                                field(
                                                    'Phone number',
                                                    phone,
                                                    Icons.phone_outlined,
                                                    MyValidators.phoneValidator,
                                                    keyboard:
                                                        TextInputType.phone),
                                                field(
                                                    'National ID',
                                                    id,
                                                    Icons.badge_outlined,
                                                    MyValidators
                                                        .nationalIdValidator,
                                                    keyboard:
                                                        TextInputType.number),
                                                DropdownButtonFormField<String>(
                                                    value: gender,
                                                    decoration:
                                                        const InputDecoration(
                                                            labelText:
                                                                'Gender'),
                                                    items: const [
                                                      DropdownMenuItem(
                                                          value: 'female',
                                                          child:
                                                              Text('Female')),
                                                      DropdownMenuItem(
                                                          value: 'male',
                                                          child: Text('Male'))
                                                    ],
                                                    onChanged: loading
                                                        ? null
                                                        : (v) => setState(
                                                            () => gender = v),
                                                    validator: (v) => v == null
                                                        ? 'Select your gender'
                                                        : null),
                                                const SizedBox(height: 16),
                                              ],
                                              FilledButton(
                                                  onPressed: loading
                                                      ? null
                                                      : () {
                                                          if (!form
                                                              .currentState!
                                                              .validate()) {
                                                            return;
                                                          }
                                                          if (register) {
                                                            cubit.register(
                                                                name: name.text
                                                                    .trim(),
                                                                email: email
                                                                    .text
                                                                    .trim(),
                                                                phone: phone
                                                                    .text
                                                                    .trim(),
                                                                nationalId: id
                                                                    .text
                                                                    .trim(),
                                                                gender: gender!,
                                                                password:
                                                                    password
                                                                        .text,
                                                                token:
                                                                    registrationToken);
                                                          } else {
                                                            cubit.login(
                                                                email: email
                                                                    .text
                                                                    .trim(),
                                                                password:
                                                                    password
                                                                        .text);
                                                          }
                                                        },
                                                  child: Text(loading
                                                      ? 'Please wait…'
                                                      : register
                                                          ? 'Create account'
                                                          : 'Sign in')),
                                              TextButton(
                                                  onPressed: loading
                                                      ? null
                                                      : () {
                                                          setState(() =>
                                                              register =
                                                                  !register);
                                                        },
                                                  child: Text(register
                                                      ? 'Already registered? Sign in'
                                                      : 'New to Circuit? Create an account')),
                                            ]))))))));
          })));
}
