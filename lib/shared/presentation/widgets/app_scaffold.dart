import 'package:flutter/material.dart';
import '../../../shared/app/layout/main_drawer.dart';

class AppScaffold extends StatelessWidget {
  final String title;
  final Widget body;
  final List<Widget>? actions;
  final FloatingActionButton? floatingActionButton;


  final bool showBackButton;

  const AppScaffold({
    super.key,
    required this.title,
    required this.body,
    this.actions,
    this.floatingActionButton,
    this.showBackButton = false,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: showBackButton ? null : const MainDrawer(),
      appBar: AppBar(
        title: Text(title),
        actions: actions,
        automaticallyImplyLeading: !showBackButton,
        leading: showBackButton
            ? IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            if (Navigator.of(context).canPop()) {
              Navigator.of(context).pop();
            } else {
              Navigator.of(context).maybePop();
            }
          },
        )
            : null,
      ),
      body: body,
      floatingActionButton: floatingActionButton,
    );
  }
}
