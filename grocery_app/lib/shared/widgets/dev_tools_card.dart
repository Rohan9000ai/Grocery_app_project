import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/firestore_paths.dart';
import '../../core/di/providers.dart';
import '../../core/errors/error_mapper.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/app_text_styles.dart';
import 'app_button.dart';

// TEMPORARY test panel. It shows only in debug mode, never in a release build.
// We delete it when the real admin screens exist.
class DevToolsCard extends ConsumerStatefulWidget {
  const DevToolsCard({super.key});

  @override
  ConsumerState<DevToolsCard> createState() => _DevToolsCardState();
}

class _DevToolsCardState extends ConsumerState<DevToolsCard> {
  bool _busy = false;
  String _result = '';

  // Runs one test action and shows its message.
  Future<void> _run(Future<String> Function() action) async {
    setState(() {
      _busy = true;
      _result = '';
    });

    String message;
    try {
      message = await action();
    } catch (e) {
      message = 'BLOCKED/FAILED: ${ErrorMapper.toMessage(e)}';
    }

    if (!mounted) return;
    setState(() {
      _busy = false;
      _result = message;
    });
  }

  // Downloads a fresh login token and reads the admin claim from it.
  Future<String> _refreshToken() async {
    final isAdmin =
        await ref.read(authServiceProvider).isAdmin(forceRefresh: true);
    return 'My login token says admin = $isAdmin';
  }

  // Tries to write a category, then deletes it again.
  // The security rules decide if this is allowed.
  Future<String> _tryWriteCategory() async {
    final firestore = ref.read(firestoreServiceProvider);
    const path = '${FirestorePaths.categories}/dev_test';

    await firestore.setDoc(path, {'name': 'Dev test'});
    await firestore.deleteDoc(path);
    return 'ALLOWED: the category write worked (you are an admin).';
  }

  @override
  Widget build(BuildContext context) {
    if (!kDebugMode) return const SizedBox.shrink();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppDimensions.padding),
      decoration: BoxDecoration(
        color: AppColors.softCard,
        borderRadius: BorderRadius.circular(AppDimensions.radius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('DEV TOOLS (debug only)', style: AppTextStyles.title),
          const SizedBox(height: AppDimensions.padding),
          AppButton(
            label: 'Refresh my login token',
            onPressed: _busy ? null : () => _run(_refreshToken),
          ),
          const SizedBox(height: 8),
          AppButton(
            label: 'Test: write a category',
            onPressed: _busy ? null : () => _run(_tryWriteCategory),
          ),
          if (_busy) ...[
            const SizedBox(height: 12),
            const LinearProgressIndicator(color: AppColors.accent),
          ],
          if (_result.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(_result, style: AppTextStyles.body),
          ],
        ],
      ),
    );
  }
}