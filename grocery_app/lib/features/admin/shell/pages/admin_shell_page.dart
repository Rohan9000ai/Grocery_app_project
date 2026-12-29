import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../categories/presentation/pages/admin_categories_page.dart';
import '../widgets/admin_drawer.dart';

// The admin screen frame: top bar + side drawer + the selected section.
class AdminShellPage extends StatefulWidget {
  const AdminShellPage({super.key});

  @override
  State<AdminShellPage> createState() => _AdminShellPageState();
}

class _AdminShellPageState extends State<AdminShellPage> {
  // Categories is the first finished section, so the admin starts there.
  AdminSection _section = AdminSection.categories;

  Widget _body() {
    switch (_section) {
      case AdminSection.categories:
        return const AdminCategoriesPage();
      default:
        // The other sections are built on later days.
        return _ComingSoon(section: _section);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_section.label)),
      // The menu (hamburger) button appears automatically because of the drawer.
      drawer: AdminDrawer(
        selected: _section,
        onSelect: (section) => setState(() => _section = section),
      ),
      body: SafeArea(child: _body()),
    );
  }
}

class _ComingSoon extends StatelessWidget {
  final AdminSection section;

  const _ComingSoon({required this.section});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(section.icon, size: 48, color: AppColors.fieldBorder),
          const SizedBox(height: 12),
          Text('${section.label} is coming soon', style: AppTextStyles.title),
        ],
      ),
    );
  }
}