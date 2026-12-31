import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/localization/locale_controller.dart';
import '../../../l10n/app_localizations.dart';
import '../../../l10n/localized_values.dart';
import '../../dashboard/data/admin_dashboard_repository.dart';
import '../../dashboard/screens/role_dashboard_screen.dart';
import '../../departments/data/department_repository.dart';
import '../../departments/screens/department_list_screen.dart';
import '../../notifications/data/notifications_repository.dart';
import '../../notifications/screens/notifications_screen.dart';
import '../../notifications/state/notifications_controller.dart';
import '../../reports/data/reports_repository.dart';
import '../../reports/screens/reports_screen.dart';
import '../../tasks/data/task_management_repository.dart';
import '../../tasks/screens/task_list_screen.dart';
import '../../tasks/screens/task_trash_screen.dart';
import '../../tasks/screens/task_archive_list_screen.dart';
import '../../users/screens/user_list_screen.dart';
import '../../users/data/user_management_repository.dart';
import '../models/auth_user.dart';

enum RoleDestination { overview, tasks, trash, reports, notifications, more, profile, archives }

class RoleNavigationDestination {
  const RoleNavigationDestination(this.id, this.label, this.icon);

  final RoleDestination id;
  final String label;
  final IconData icon;
}

List<RoleNavigationDestination> destinationsForRole(AppRole role) =>
    switch (role) {
      AppRole.admin => const [
        RoleNavigationDestination(
          RoleDestination.overview,
          'Overview',
          Icons.dashboard_outlined,
        ),
        RoleNavigationDestination(
          RoleDestination.tasks,
          'Tasks',
          Icons.task_alt_outlined,
        ),
        RoleNavigationDestination(
          RoleDestination.trash,
          'Trash',
          Icons.delete_outline,
        ),
        RoleNavigationDestination(
          RoleDestination.reports,
          'Reports',
          Icons.analytics_outlined,
        ),
        RoleNavigationDestination(
          RoleDestination.notifications,
          'Notifications',
          Icons.notifications_none,
        ),
        RoleNavigationDestination(
          RoleDestination.more,
          'More',
          Icons.more_horiz,
        ),
        RoleNavigationDestination(
          RoleDestination.archives,
          'Archives',
          Icons.folder_outlined,
        ),
      ],
      AppRole.departmentManager => const [
        RoleNavigationDestination(
          RoleDestination.overview,
          'Overview',
          Icons.dashboard_outlined,
        ),
        RoleNavigationDestination(
          RoleDestination.tasks,
          'Tasks',
          Icons.task_alt_outlined,
        ),
        RoleNavigationDestination(
          RoleDestination.trash,
          'Trash',
          Icons.delete_outline,
        ),
        RoleNavigationDestination(
          RoleDestination.reports,
          'Reports',
          Icons.analytics_outlined,
        ),
        RoleNavigationDestination(
          RoleDestination.notifications,
          'Notifications',
          Icons.notifications_none,
        ),
        RoleNavigationDestination(
          RoleDestination.profile,
          'Profile',
          Icons.account_circle_outlined,
        ),
        RoleNavigationDestination(
          RoleDestination.archives,
          'Archives',
          Icons.folder_outlined,
        ),
      ],
      AppRole.employee => const [
        RoleNavigationDestination(
          RoleDestination.overview,
          'Overview',
          Icons.dashboard_outlined,
        ),
        RoleNavigationDestination(
          RoleDestination.tasks,
          'My Tasks',
          Icons.task_alt_outlined,
        ),
        RoleNavigationDestination(
          RoleDestination.reports,
          'Reports',
          Icons.analytics_outlined,
        ),
        RoleNavigationDestination(
          RoleDestination.notifications,
          'Notifications',
          Icons.notifications_none,
        ),
        RoleNavigationDestination(
          RoleDestination.profile,
          'Profile',
          Icons.account_circle_outlined,
        ),
      ],
    };

class AppNavigationShell extends StatefulWidget {
  const AppNavigationShell({
    super.key,
    required this.user,
    required this.adminDashboardRepository,
    required this.departmentRepository,
    required this.notificationsRepository,
    required this.taskManagementRepository,
    required this.userManagementRepository,
    required this.reportsRepository,
    required this.onLogout,
    required this.localeController,
  });

  final AuthUser user;
  final AdminDashboardRepository adminDashboardRepository;
  final DepartmentRepository departmentRepository;
  final NotificationsRepository notificationsRepository;
  final TaskManagementRepository taskManagementRepository;
  final UserManagementRepository userManagementRepository;
  final ReportsRepository reportsRepository;
  final Future<void> Function() onLogout;
  final LocaleController localeController;

  @override
  State<AppNavigationShell> createState() => _AppNavigationShellState();
}

class _AppNavigationShellState extends State<AppNavigationShell> {
  late final List<RoleNavigationDestination> _destinations;
  late final List<Widget> _pages;
  late final NotificationsController _notificationsController;
  late int _selectedIndex;
  late Set<int> _visitedIndexes;
  bool _logoutForExpiredSessionStarted = false;

  @override
  void initState() {
    super.initState();
    _destinations = destinationsForRole(widget.user.role);
    _selectedIndex = 0;
    _visitedIndexes = {0};
    _notificationsController = NotificationsController(
      widget.notificationsRepository,
    )..addListener(_handleNotificationState);
    unawaited(_notificationsController.load());
    _pages = [
      for (final destination in _destinations) _pageFor(destination.id),
    ];
  }

  @override
  void dispose() {
    _notificationsController
      ..removeListener(_handleNotificationState)
      ..dispose();
    super.dispose();
  }

  void _handleNotificationState() {
    if (_notificationsController.state.sessionExpired &&
        !_logoutForExpiredSessionStarted) {
      _logoutForExpiredSessionStarted = true;
      unawaited(widget.onLogout());
    }
  }

  Widget _pageFor(RoleDestination destination) => switch (destination) {
    RoleDestination.overview => RoleDashboardScreen(
      user: widget.user,
      reportsRepository: widget.reportsRepository,
      taskRepository: widget.taskManagementRepository,
      userRepository: widget.userManagementRepository,
      departmentRepository: widget.departmentRepository,
      onLogout: widget.onLogout,
      onViewTasks: () => _selectDestination(RoleDestination.tasks),
      onViewReports: () => _selectDestination(RoleDestination.reports),
    ),
    RoleDestination.tasks => TaskListScreen(
      user: widget.user,
      repository: widget.taskManagementRepository,
      userManagementRepository: widget.userManagementRepository,
      onLogout: widget.onLogout,
    ),
    RoleDestination.trash => TaskTrashScreen(
      user: widget.user,
      repository: widget.taskManagementRepository,
      onLogout: widget.onLogout,
    ),
    RoleDestination.reports => ReportsScreen(
      user: widget.user,
      repository: widget.reportsRepository,
      userManagementRepository: widget.userManagementRepository,
      departmentRepository: widget.user.role == AppRole.admin
          ? widget.departmentRepository
          : null,
      onLogout: widget.onLogout,
    ),
    RoleDestination.notifications => NotificationsScreen(
      controller: _notificationsController,
      user: widget.user,
      taskManagementRepository: widget.taskManagementRepository,
      userManagementRepository: widget.userManagementRepository,
      onLogout: widget.onLogout,
      loadOnOpen: false,
    ),
    RoleDestination.more => _AdminMoreScreen(
      user: widget.user,
      departmentRepository: widget.departmentRepository,
      userManagementRepository: widget.userManagementRepository,
      onLogout: widget.onLogout,
      localeController: widget.localeController,
    ),
    RoleDestination.profile => _ProfileScreen(
      user: widget.user,
      onLogout: widget.onLogout,
      localeController: widget.localeController,
    ),
    RoleDestination.archives => TaskArchiveListScreen(
      user: widget.user,
      repository: widget.taskManagementRepository,
      onLogout: widget.onLogout,
    ),
  };

  @override
  Widget build(BuildContext context) {
    final items = [
      for (final destination in _destinations)
        NavigationDestination(
          icon: destination.id == RoleDestination.notifications
              ? _NotificationIcon(controller: _notificationsController)
              : Icon(destination.icon),
          selectedIcon: destination.id == RoleDestination.notifications
              ? _NotificationIcon(
                  controller: _notificationsController,
                  selected: true,
                )
              : Icon(_selectedIcon(destination.id)),
          label: _localizedDestinationLabel(context, destination.id),
        ),
    ];

    return PopScope(
      canPop: _selectedIndex == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _selectedIndex != 0) {
          setState(() => _selectedIndex = 0);
        }
      },
      child: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= 700;
          final body = IndexedStack(
            index: _selectedIndex,
            children: [
              for (var i = 0; i < _pages.length; i++)
                _visitedIndexes.contains(i)
                    ? _pages[i]
                    : const SizedBox.shrink(),
            ],
          );
          return Scaffold(
            body: wide
                ? Row(
                    children: [
                      SafeArea(
                        child: NavigationRail(
                          selectedIndex: _selectedIndex,
                          onDestinationSelected: _select,
                          labelType: NavigationRailLabelType.all,
                          destinations: [
                            for (var i = 0; i < _destinations.length; i++)
                              NavigationRailDestination(
                                icon: items[i].icon,
                                selectedIcon: items[i].selectedIcon,
                                label: Text(
                                  _localizedDestinationLabel(
                                    context,
                                    _destinations[i].id,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      const VerticalDivider(width: 1),
                      Expanded(child: body),
                    ],
                  )
                : body,
            bottomNavigationBar: wide
                ? null
                : _buildBottomNavigationBar(items),
          );
        },
      ),
    );
  }

  void _select(int index) {
    if (index != _selectedIndex) {
      setState(() {
        _selectedIndex = index;
        _visitedIndexes = {..._visitedIndexes, index};
      });
    }
  }

  void _selectDestination(RoleDestination destination) {
    final index = _destinations.indexWhere((item) => item.id == destination);
    if (index >= 0) _select(index);
  }

  IconData _selectedIcon(RoleDestination id) => switch (id) {
    RoleDestination.overview => Icons.dashboard,
    RoleDestination.tasks => Icons.task_alt,
    RoleDestination.trash => Icons.delete,
    RoleDestination.reports => Icons.analytics,
    RoleDestination.notifications => Icons.notifications,
    RoleDestination.more => Icons.more_horiz,
    RoleDestination.profile => Icons.account_circle,
    RoleDestination.archives => Icons.folder,
  };

  String _localizedDestinationLabel(BuildContext context, RoleDestination id) {
    final l10n = AppLocalizations.of(context);
    return switch (id) {
      RoleDestination.overview => l10n.overview,
      RoleDestination.tasks =>
        widget.user.role == AppRole.employee ? l10n.myTasks : l10n.tasks,
      RoleDestination.trash => l10n.trashTasks,
      RoleDestination.reports => l10n.reports,
      RoleDestination.notifications => l10n.notifications,
      RoleDestination.more => l10n.more,
      RoleDestination.profile => l10n.profile,
      RoleDestination.archives => l10n.archives,
    };
  }

  Widget _buildBottomNavigationBar(List<NavigationDestination> items) {
    // Shrink English (LTR) labels slightly so all seven destination names fit
    // without clipping on narrow screens. Arabic (RTL) labels already fit and
    // are rendered at the default size, so the theme override is LTR-only.
    final isLtr = Directionality.of(context) == TextDirection.ltr;
    return NavigationBarTheme(
      data: isLtr
          ? NavigationBarThemeData(
              labelTextStyle: WidgetStateProperty.all(
                const TextStyle(fontSize: 11),
              ),
            )
          : NavigationBarThemeData(),
      child: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: _select,
        // The stock NavigationBar keeps owning the bar shell (80dp height,
        // Material background, SafeArea, tab semantics, selected state) while
        // each destination is rendered by [AppNavigationDestination], which
        // keeps the Material 3 destination geometry but bounds the label to
        // two lines so long names can never push the icon out of the bar.
        destinations: [
          for (var i = 0; i < items.length; i++)
            AppNavigationDestination(
              icon: items[i].icon,
              selectedIcon: items[i].selectedIcon,
              label: items[i].label,
              tooltip: items[i].tooltip,
              enabled: items[i].enabled,
              index: i,
              totalDestinations: items.length,
              isSelected: i == _selectedIndex,
              onTap: () => _select(i),
            ),
        ],
      ),
    );
  }
}

/// One destination of the shell's bottom navigation bar.
///
/// Replicates the Material 3 [NavigationBar] destination layout — a 64x32
/// indicator behind the 24dp icon, the label below it, and the icon+label
/// group centered inside the 80dp bar — but bounds the label with
/// [maxLines]: 2 and an ellipsis so wrapped labels can never grow past the
/// bar (which previously pushed the icon above the bar and painted labels
/// over the bar edge in English LTR).
class AppNavigationDestination extends StatefulWidget {
  const AppNavigationDestination({
    super.key,
    required this.icon,
    required this.selectedIcon,
    required this.label,
    required this.index,
    required this.totalDestinations,
    required this.isSelected,
    required this.onTap,
    this.tooltip,
    this.enabled = true,
  });

  final Widget icon;
  final Widget? selectedIcon;
  final String label;
  final String? tooltip;
  final int index;
  final int totalDestinations;
  final bool isSelected;
  final bool enabled;
  final VoidCallback? onTap;

  @override
  State<AppNavigationDestination> createState() =>
      _AppNavigationDestinationState();
}

class _AppNavigationDestinationState extends State<AppNavigationDestination>
    with SingleTickerProviderStateMixin {
  // Mirrors NavigationBar's selection animation (500ms) so the indicator and
  // icon swap behave exactly like the stock widget.
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 500),
    value: widget.isSelected ? 1.0 : 0.0,
  );

  final GlobalKey _iconKey = GlobalKey();

  @override
  void didUpdateWidget(covariant AppNavigationDestination oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isSelected != widget.isSelected) {
      if (widget.isSelected) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final NavigationBarThemeData theme = NavigationBarTheme.of(context);
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final bool enabled = widget.enabled;

    const Set<WidgetState> selectedStates = <WidgetState>{
      WidgetState.selected,
    };
    const Set<WidgetState> unselectedStates = <WidgetState>{};
    const Set<WidgetState> disabledStates = <WidgetState>{
      WidgetState.disabled,
    };

    IconThemeData iconThemeFor(Set<WidgetState> states) =>
        theme.iconTheme?.resolve(states) ??
        IconThemeData(
          size: 24,
          color: states.contains(WidgetState.disabled)
              ? colorScheme.onSurfaceVariant.withValues(alpha: 0.38)
              : states.contains(WidgetState.selected)
              ? colorScheme.onSecondaryContainer
              : colorScheme.onSurfaceVariant,
        );

    TextStyle labelStyleFor(Set<WidgetState> states) =>
        theme.labelTextStyle?.resolve(states) ??
        textTheme.labelMedium!.apply(
          color: states.contains(WidgetState.disabled)
              ? colorScheme.onSurfaceVariant.withValues(alpha: 0.38)
              : states.contains(WidgetState.selected)
              ? colorScheme.onSurface
              : colorScheme.onSurfaceVariant,
        );

    final Widget selectedIconWidget = IconTheme.merge(
      data: enabled
          ? iconThemeFor(selectedStates)
          : iconThemeFor(disabledStates),
      child: widget.selectedIcon ?? widget.icon,
    );
    final Widget unselectedIconWidget = IconTheme.merge(
      data: enabled
          ? iconThemeFor(unselectedStates)
          : iconThemeFor(disabledStates),
      child: widget.icon,
    );

    final ShapeBorder indicatorShape =
        theme.indicatorShape ?? const StadiumBorder();
    final Color indicatorColor =
        theme.indicatorColor ?? colorScheme.secondaryContainer;
    final EdgeInsetsGeometry labelPadding =
        theme.labelPadding ?? const EdgeInsets.only(top: 4);

    return Semantics(
      enabled: enabled,
      button: true,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Tooltip(
            message: widget.tooltip ?? widget.label,
            verticalOffset: 42,
            excludeFromSemantics: true,
            preferBelow: false,
            child: _DestinationInkWell(
              iconKey: _iconKey,
              overlayColor: theme.overlayColor,
              customBorder: indicatorShape,
              onTap: enabled ? widget.onTap : null,
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.max,
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // Indicator + icon stack: identical 64x32 box to the
                        // stock NavigationBar destination icon slot.
                        KeyedSubtree(
                          key: _iconKey,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              NavigationIndicator(
                                animation: _controller,
                                color: indicatorColor,
                                shape: indicatorShape,
                              ),
                              _StatusTransitionBuilder(
                                animation: _controller,
                                builder: (context, _) =>
                                    _controller.isForwardOrCompleted
                                    ? selectedIconWidget
                                    : unselectedIconWidget,
                              ),
                            ],
                          ),
                        ),
                        Padding(
                          padding: labelPadding,
                          child: _StatusTransitionBuilder(
                            animation: _controller,
                            builder: (context, _) {
                              final TextStyle style = enabled
                                  ? (_controller.isForwardOrCompleted
                                        ? labelStyleFor(selectedStates)
                                        : labelStyleFor(unselectedStates))
                                  : labelStyleFor(disabledStates);
                              return MediaQuery.withClampedTextScaling(
                                maxScaleFactor: 1.3,
                                child: Text(
                                  widget.label,
                                  style: style,
                                  // Bound the label so the icon+label group
                                  // always fits inside the 80dp bar.
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Semantics(
            label: MaterialLocalizations.of(context).tabLabel(
              tabIndex: widget.index + 1,
              tabCount: widget.totalDestinations,
            ),
          ),
        ],
      ),
    );
  }
}

/// Rebuilds whenever [animation]'s status changes, mirroring material_ui's
/// internal `_StatusTransitionWidgetBuilder`.
class _StatusTransitionBuilder extends StatusTransitionWidget {
  const _StatusTransitionBuilder({
    required super.animation,
    required this.builder,
  });

  final TransitionBuilder builder;

  @override
  Widget build(BuildContext context) => builder(context, null);
}

/// Ink response for a bottom navigation destination: the splash originates
/// from the icon's rect, exactly like the stock NavigationBar destination.
class _DestinationInkWell extends InkResponse {  const _DestinationInkWell({
    required this.iconKey,
    super.overlayColor,
    super.customBorder,
    super.onTap,
    super.child,
  }) : super(containedInkWell: true, highlightColor: Colors.transparent);

  final GlobalKey iconKey;

  @override
  RectCallback? getRectCallback(RenderBox referenceBox) {
    return () {
      final RenderBox iconBox =
          iconKey.currentContext!.findRenderObject()! as RenderBox;
      final Rect iconRect = iconBox.localToGlobal(Offset.zero) & iconBox.size;
      return referenceBox.globalToLocal(iconRect.topLeft) & iconBox.size;
    };
  }
}

class _NotificationIcon extends StatelessWidget {
  const _NotificationIcon({required this.controller, this.selected = false});
  final NotificationsController controller;
  final bool selected;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: controller,
    builder: (context, _) {
      final count = controller.state.unreadCount;
      final icon = Icon(
        selected ? Icons.notifications : Icons.notifications_none,
      );
      return count == 0 ? icon : Badge.count(count: count, child: icon);
    },
  );
}

class _AdminMoreScreen extends StatelessWidget {
  const _AdminMoreScreen({
    required this.user,
    required this.departmentRepository,
    required this.userManagementRepository,
    required this.onLogout,
    required this.localeController,
  });
  final AuthUser user;
  final DepartmentRepository departmentRepository;
  final UserManagementRepository userManagementRepository;
  final Future<void> Function() onLogout;
  final LocaleController localeController;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(AppLocalizations.of(context).more)),
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _AccountSummary(user: user),
          const SizedBox(height: 20),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.people_outline),
                  title: Text(AppLocalizations.of(context).userManagement),
                  trailing: Icon(_forwardIcon(context)),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => UserListScreen(
                        admin: user,
                        repository: userManagementRepository,
                        onLogout: onLogout,
                      ),
                    ),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.apartment_outlined),
                  title: Text(
                    AppLocalizations.of(context).departmentManagement,
                  ),
                  trailing: Icon(_forwardIcon(context)),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => DepartmentListScreen(
                        user: user,
                        repository: departmentRepository,
                        onLogout: onLogout,
                      ),
                    ),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.account_circle_outlined),
                  title: Text(AppLocalizations.of(context).profile),
                  trailing: Icon(_forwardIcon(context)),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => _ProfileScreen(
                        user: user,
                        onLogout: onLogout,
                        localeController: localeController,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            // Destructive sign-out follows the reference's red treatment.
            style: OutlinedButton.styleFrom(
              foregroundColor: AppTheme.error,
              side: const BorderSide(color: AppTheme.errorBorder),
            ),
            onPressed: onLogout,
            icon: Directionality.of(context) == TextDirection.rtl
                ? Transform.flip(
                    flipX: true,
                    child: const Icon(Icons.logout),
                  )
                : const Icon(Icons.logout),
            label: Text(AppLocalizations.of(context).signOut),
          ),
        ],
      ),
    ),
  );
}

class _ProfileScreen extends StatelessWidget {
  const _ProfileScreen({
    required this.user,
    required this.onLogout,
    required this.localeController,
  });
  final AuthUser user;
  final Future<void> Function() onLogout;
  final LocaleController localeController;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(AppLocalizations.of(context).profile)),
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _AccountSummary(user: user),
          const SizedBox(height: 16),
          Card(
            child: Column(
              children: [
                _ProfileField(
                  label: AppLocalizations.of(context).name,
                  value: user.name,
                ),
                const Divider(height: 1),
                _ProfileField(
                  label: AppLocalizations.of(context).email,
                  value: user.email,
                ),
                const Divider(height: 1),
                _ProfileField(
                  label: AppLocalizations.of(context).role,
                  value: AppLocalizations.of(context).appRole(user.role),
                ),
                const Divider(height: 1),
                _ProfileField(
                  label: AppLocalizations.of(context).department,
                  value:
                      user.department?.name ??
                      AppLocalizations.of(context).notAssigned,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _LanguageSelector(localeController: localeController),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            // Destructive sign-out follows the reference's red treatment.
            style: OutlinedButton.styleFrom(
              foregroundColor: AppTheme.error,
              side: const BorderSide(color: AppTheme.errorBorder),
            ),
            onPressed: onLogout,
            icon: Directionality.of(context) == TextDirection.rtl
                ? Transform.flip(
                    flipX: true,
                    child: const Icon(Icons.logout),
                  )
                : const Icon(Icons.logout),
            label: Text(AppLocalizations.of(context).signOut),
          ),
        ],
      ),
    ),
  );
}

class _AccountSummary extends StatelessWidget {
  const _AccountSummary({required this.user});
  final AuthUser user;

  @override
  Widget build(BuildContext context) => Card(
    child: ListTile(
      leading: const CircleAvatar(child: Icon(Icons.person_outline)),
      title: Text(
        user.name,
        style: const TextStyle(
          fontWeight: FontWeight.w700,
          color: AppTheme.navy,
        ),
      ),
      subtitle: Text(user.email),
    ),
  );
}

class _ProfileField extends StatelessWidget {
  const _ProfileField({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => ListTile(
    title: Text(label, style: Theme.of(context).textTheme.bodySmall),
    subtitle: Text(value, style: Theme.of(context).textTheme.bodyLarge),
  );
}

class _LanguageSelector extends StatelessWidget {
  const _LanguageSelector({required this.localeController});

  final LocaleController localeController;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Card(
      child: ListTile(
        leading: const Icon(Icons.language),
        title: Text(l10n.language),
        trailing: DropdownButton<Locale>(
          value: localeController.locale,
          underline: const SizedBox.shrink(),
          items: [
            DropdownMenuItem(
              value: const Locale('en'),
              child: Text(l10n.english),
            ),
            DropdownMenuItem(
              value: const Locale('ar'),
              child: Text(l10n.arabic),
            ),
          ],
          onChanged: (locale) {
            if (locale != null) localeController.setLocale(locale);
          },
        ),
      ),
    );
  }
}

IconData _forwardIcon(BuildContext context) => Icons.chevron_right;
