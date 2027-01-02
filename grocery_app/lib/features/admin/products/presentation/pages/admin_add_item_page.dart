import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../../core/routes/route_names.dart';
import '../../../../../core/utils/snackbar_helper.dart';
import '../widgets/product_form.dart';

// The "Add item" screen. The form does the work, this page is its frame.
class AdminAddItemPage extends StatelessWidget {
  const AdminAddItemPage({super.key});

  // Goes back. If the page was opened directly (no page behind it), go home.
  void _leave(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(RouteNames.adminHome);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add item'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => _leave(context),
        ),
      ),
      body: SafeArea(
        child: ProductForm(
          onDone: (message) {
            SnackbarHelper.showSuccess(context, message);
            _leave(context);
          },
          onCancel: () => _leave(context),
        ),
      ),
    );
  }
}