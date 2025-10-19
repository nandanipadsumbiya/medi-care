import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/user_model.dart';

class UserController extends GetxController {
  final UserModel user;

  late TextEditingController nameController;
  late TextEditingController emailController;
  late TextEditingController passwordController;

  UserController(this.user);

  @override
  void onInit() {
    super.onInit();
    nameController = TextEditingController(text: user.fullName);
    emailController = TextEditingController(text: user.email);
    passwordController = TextEditingController();
  }

  UserModel get updatedUser => UserModel(
    fullName: nameController.text,
    email: emailController.text,
    id: user.id, // keep the same ID
    username: user.username, // keep the same username
    createdAt: user.createdAt,
    updatedAt: DateTime.now(), // update timestamp if needed
  );

  @override
  void onClose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.onClose();
  }
}

