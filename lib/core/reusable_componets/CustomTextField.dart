import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../resources/ColorsManager.dart';

class CustomField extends StatefulWidget {
  final String hint;
  final String? prefix;
  final TextEditingController controller;
  final bool isPassword;
  final String? Function(String?) validation;
  final TextInputType keyboard;
  final int maxLines;

  const CustomField({
    super.key,
    this.maxLines = 1,
    required this.keyboard,
    required this.hint,
    this.prefix,
    required this.controller,
    this.isPassword = false,
    required this.validation,
  });

  @override
  State<CustomField> createState() => _CustomFieldState();
}

class _CustomFieldState extends State<CustomField> {
  bool isHidden = true;

  OutlineInputBorder _border(Color color) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide(color: color, width: 1.5),
    );
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      maxLines: widget.maxLines,
      keyboardType: widget.keyboard,
      controller: widget.controller,
      validator: widget.validation,
      obscureText: widget.isPassword ? isHidden : false,
      obscuringCharacter: '*',
      cursorColor: ColorsManager.textFieldFocusedColor,
      style: const TextStyle(color: ColorsManager.textFieldColor, fontSize: 16),
      decoration: InputDecoration(
        hintText: widget.hint,
        hintStyle: const TextStyle(
          color: ColorsManager.textFieldColor,
          fontSize: 16,
        ),
        enabledBorder: _border(ColorsManager.textFieldColor),
        focusedBorder: _border(ColorsManager.textFieldFocusedColor),
        errorBorder: _border(Colors.red),
        focusedErrorBorder: _border(Colors.red),

        suffixIcon: widget.isPassword
            ? IconButton(
                onPressed: () {
                  setState(() {
                    isHidden = !isHidden;
                  });
                },
                icon: Icon(
                  isHidden ? Icons.visibility_off : Icons.visibility,
                  color: ColorsManager.textFieldColor,
                ),
              )
            : null,

        prefixIconConstraints: const BoxConstraints(
          maxWidth: 60,
          maxHeight: 60,
        ),

        prefixIcon: widget.prefix == null
            ? null
            : Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: SvgPicture.asset(
                  widget.prefix!,
                  height: 22,
                  width: 22,
                  colorFilter: const ColorFilter.mode(
                    ColorsManager.textFieldColor,
                    BlendMode.srcIn,
                  ),
                ),
              ),
      ),
    );
  }
}
