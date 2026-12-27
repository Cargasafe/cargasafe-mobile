import 'package:flutter/material.dart';
import '../widgets/error_dialog.dart';

class ErrorDialogService {
  static Future<void> showErrorDialog(
      BuildContext context, {
        required String title,
        required String message,
        int? status,
      }) {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => ErrorDialog(
        title: title,
        message: message,
        status: status,
      ),
    );
  }
}
