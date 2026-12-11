import 'package:e_commerce_elect/src/core/widget/validat.dart';
import 'package:e_commerce_elect/src/feature/auth/cubit/auth_cubit.dart';
import 'package:e_commerce_elect/src/feature/auth/cubit/auth_state.dart';
import 'package:e_commerce_elect/src/feature/auth/view/screen/log_in_screen.dart';
import 'package:e_commerce_elect/src/feature/auth/view/widget/custom_button_auth.dart';
import 'package:e_commerce_elect/src/feature/auth/view/widget/gender_selection.dart';
import 'package:e_commerce_elect/src/feature/auth/view/widget/text_form_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController nationalIDController = TextEditingController();
  final TextEditingController phoneNumberController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController genderController = TextEditingController();
  final TextEditingController tokenController = TextEditingController();

  final formKey = GlobalKey<FormState>();
  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    nationalIDController.dispose();
    nameController.dispose();
    phoneNumberController.dispose();
    genderController.dispose();
    tokenController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => AuthCubit(),
      child: Scaffold(
        appBar: AppBar(leading: const Icon(Icons.arrow_back_ios)),
        body: BlocConsumer<AuthCubit, AuthState>(
          listener: (context, state) {
            if (state is AuthFailure) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.message),
                  backgroundColor: Colors.red,
                ),
              );
            } else if (state is AuthSuccess) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.message),
                  backgroundColor: Colors.green,
                ),
              );
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const LogInScreen()),
              );
            }
          },
          builder: (context, state) {
            AuthCubit cubit = BlocProvider.of(context);
            return Form(
              key: formKey,
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 15),
                child: Column(
                  children: [
                    Row(
                      children: [
                        const Text(
                          "Sign Up",
                          style: TextStyle(
                            fontSize: 33,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Spacer(),
                        cubit.image == null
                            ? MaterialButton(
                                onPressed: () {
                                  cubit.addImage();
                                },
                                child: const Icon(Icons.camera, size: 60),
                              )
                            : Container(
                                height: 60,
                                width: 100,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  image: DecorationImage(
                                    image: MemoryImage(cubit.image!),
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                      ],
                    ),
                    TextFormFildAuth(
                      controller: nameController,
                      lable: 'Name',
                      hint: 'Enter your name',
                      prefix: Icons.person,
                      validator: (value) {
                        return MyValidators.displayNameValidator(value);
                      },
                    ),
                    TextFormFildAuth(
                      controller: emailController,
                      lable: 'Email',
                      hint: 'Enter your email',
                      prefix: Icons.email,
                      validator: (value) {
                        return MyValidators.emailValidator(value);
                      },
                    ),
                    TextFormFildAuth(
                      controller: passwordController,
                      lable: 'Password',
                      hint: 'Enter your password',
                      prefix: Icons.password,
                      obscureText: true,
                      validator: (value) {
                        return MyValidators.passwordValidator(value);
                      },
                    ),
                    TextFormFildAuth(
                      controller: phoneNumberController,
                      lable: 'Phone Number',
                      hint: 'Enter your phone number',
                      prefix: Icons.phone,
                      validator: (value) {
                        return MyValidators.phoneValidator(value);
                      },
                    ),
                    TextFormFildAuth(
                      controller: nationalIDController,
                      lable: 'National ID',
                      hint: 'Enter your national ID',
                      prefix: Icons.person_pin_outlined,
                      validator: (value) {
                        return MyValidators.nationalIdValidator(value);
                      },
                    ),
                    TextFormFildAuth(
                      controller: tokenController,
                      lable: 'Token',
                      hint: 'Enter a valid token',
                      prefix: Icons.token,
                      validator: (value) {
                        return MyValidators.tokenValidator(value);
                      },
                    ),
                    GenderSelection(genderController: genderController),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        const Text("Already have an account? "),
                        IconButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (BuildContext context) =>
                                    LogInScreen(),
                              ),
                            );
                          },
                          icon: const Icon(
                            Icons.arrow_right_alt_rounded,
                            color: Colors.blueGrey,
                          ),
                        ),
                      ],
                    ),
                    CustomButtomAuth(
                      text: 'Create account',
                      onPressed: state is AuthLoading
                          ? null
                          : () {
                              if (!formKey.currentState!.validate()) return;
                              cubit.register(
                                name: nameController.text,
                                email: emailController.text.trim(),
                                phone: phoneNumberController.text,
                                nationalId: nationalIDController.text,
                                gender: genderController.text,
                                password: passwordController.text,
                                token: tokenController.text,
                              );
                            },
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
