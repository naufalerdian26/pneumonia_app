import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:pneumonia_project/viewmodels/profileviewmodel/profile_viewmodel.dart';
import 'package:provider/provider.dart';

import '../../custom/custom_form_field.dart';

class UpdatePassword extends StatefulWidget {
  const UpdatePassword({super.key});

  @override
  State<UpdatePassword> createState() => _UpdatePasswordState();
}

class _UpdatePasswordState extends State<UpdatePassword> {
  @override
  Widget build(BuildContext context) {
    return Consumer<ProfileViewmodel>(
      builder: (context, profileViewmodel, _) {
        return Container(
          child: customFormfield("Pasword Baru", "Password Baru", context),
        );
      },
    );
  }
}
