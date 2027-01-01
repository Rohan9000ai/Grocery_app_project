import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../banners/presentation/pages/admin_banners_page.dart';
import '../../categories/presentation/pages/admin_categories_page.dart';
import '../widgets/admin_drawer.dart';

// The admin screen frame: top bar + side drawer + the selected section.
class AdminShellPage extends StatefulWidget {
  const AdminShellPage({super.key});

  @override
  State<AdminShellPage> createState() => _AdminShellPageState();
}

class _AdminShellPageState extends State<AdminShellPage> {
  AdminSection _section = AdminSection.categories;

  Widget _body() {
    switch (_section) {
      case AdminSection.categories:
        // "Categories & banners" is one section with two tabs.
        return const TabBarView(
          children: [AdminCategoriesPage(), AdminBannersPage()],
        );
      default:
        // The other sections are built on later days.
        return _ComingSoon(section: _section);
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasTabs = _section == AdminSection.categories;

    final scaffold = Scaffold(
      appBar: AppBar(
        title: Text(_section.label),
        bottom: hasTabs
            ? const TabBar(
                labelColor: AppColors.accent,
                unselectedLabelColor: AppColors.textMuted,
                indicatorColor: AppColors.accent,
                tabs: [Tab(text: 'Categories'), Tab(text: 'Banners')],
              )
            : null,
      ),
      drawer: AdminDrawer(
        selected: _section,
        onSelect: (section) => setState(() => _section = section),
      ),
      body: SafeArea(child: _body()),
    );

    // The tab bar and its pages need a "controller" above them.
    return hasTabs ? DefaultTabController(length: 2, child: scaffold) : scaffold;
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