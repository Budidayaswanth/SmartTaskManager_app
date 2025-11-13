import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:smarttask_app/core/storage/storage_service.dart';
import 'package:smarttask_app/features/home/task_controller.dart';
import 'package:smarttask_app/model/task_model.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;

  List<Widget> _buildPages() => [
    _TaskListPage(onSummaryTap: _handleSummaryTap),
    const _TaskListPage(
      lockedFilter: TaskStatus.done,
      showFilterBar: false,
      heading: 'Completed',
      emptyAsset: 'assets/images/onboarding_1.svg',
    ),
    const _TaskListPage(
      lockedFilter: TaskStatus.inProgress,
      showFilterBar: false,
      heading: 'In Progress',
      emptyAsset: 'assets/images/onboarding_2.svg',
    ),
  ];

  void _handleSummaryTap(TaskStatus status) {
    switch (status) {
      case TaskStatus.todo:
        setState(() => _selectedIndex = 0);
        break;
      case TaskStatus.done:
        setState(() => _selectedIndex = 1);
        break;
      case TaskStatus.inProgress:
        setState(() => _selectedIndex = 2);
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pages = _buildPages();

    return Scaffold(
      extendBody: true,
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          const _HomeBackground(),
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                  child: Row(
                    children: [
                      Container(
                        height: 54,
                        width: 54,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(18),
                          gradient: const LinearGradient(
                            colors: [Color(0xFF4F7CFF), Color(0xFF6F4BFF)],
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(10),
                          child: Image.asset(
                            'assets/images/logo.png',
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'SmartTask HQ',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                            Text(
                              'Organise, focus, deliver.',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: Colors.white.withValues(alpha: 0.75),
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton.filled(
                        onPressed: () async {
                          final router = GoRouter.of(context);
                          final confirmed = await showDialog<bool>(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              title: const Text('Logout'),
                              content: const Text(
                                'Are you sure you want to sign out?',
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.of(ctx).pop(false),
                                  child: const Text('Cancel'),
                                ),
                                FilledButton(
                                  onPressed: () => Navigator.of(ctx).pop(true),
                                  child: const Text('Logout'),
                                ),
                              ],
                            ),
                          );

                          if (!mounted || confirmed != true) return;

                          await StorageService.clear();
                          if (!mounted) return;
                          router.go('/login');
                        },
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.white.withValues(alpha: 0.16),
                        ),
                        icon: const Icon(Icons.power_settings_new_rounded),
                        tooltip: "Logout",
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(32),
                      child: Container(
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surface.withValues(
                            alpha: 0.96,
                          ),
                        ),
                        child: pages[_selectedIndex],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 90),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(26),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.1),
                blurRadius: 24,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: NavigationBar(
            height: 72,
            surfaceTintColor: Colors.transparent,
            backgroundColor: theme.colorScheme.surface,
            elevation: 0,
            indicatorColor: theme.colorScheme.primary.withValues(alpha: 0.14),
            selectedIndex: _selectedIndex,
            onDestinationSelected: (index) =>
                setState(() => _selectedIndex = index),
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.grid_view_rounded),
                label: "Tasks",
              ),
              NavigationDestination(
                icon: Icon(Icons.verified_rounded),
                label: "Completed",
              ),
              NavigationDestination(
                icon: Icon(Icons.timelapse_rounded),
                label: "In Progress",
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HomeBackground extends StatelessWidget {
  const _HomeBackground();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF03091E), Color(0xFF0C1B4B), Color(0xFF16265E)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
    );
  }
}

class _TaskListPage extends ConsumerStatefulWidget {
  const _TaskListPage({
    this.lockedFilter,
    this.showFilterBar = true,
    this.heading = 'Today\'s Focus',
    this.emptyAsset = 'assets/images/empty_tasks.svg',
    this.onSummaryTap,
  });

  final TaskStatus? lockedFilter;
  final bool showFilterBar;
  final String heading;
  final String emptyAsset;
  final void Function(TaskStatus status)? onSummaryTap;

  @override
  ConsumerState<_TaskListPage> createState() => _TaskListPageState();
}

class _TaskListPageState extends ConsumerState<_TaskListPage> {
  TaskStatus? _filter;

  @override
  void initState() {
    super.initState();
    _filter = widget.lockedFilter;
  }

  @override
  void didUpdateWidget(covariant _TaskListPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.lockedFilter != oldWidget.lockedFilter) {
      _filter = widget.lockedFilter;
    }
  }

  void _changeFilter(TaskStatus? value) {
    if (widget.lockedFilter != null) return;
    setState(() => _filter = value);
  }

  void _navigateViaSummary(TaskStatus status) {
    widget.onSummaryTap?.call(status);
    if (widget.lockedFilter == null) {
      setState(() => _filter = status == TaskStatus.todo ? null : status);
    }
  }

  @override
  Widget build(BuildContext context) {
    final asyncTasks = ref.watch(taskListProvider);
    final theme = Theme.of(context);

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      child: asyncTasks.when(
        data: (tasks) {
          final TaskStatus? activeFilter = widget.lockedFilter ?? _filter;
          final filtered = activeFilter == null
              ? tasks
              : tasks.where((task) => task.status == activeFilter).toList();

          if (tasks.isEmpty) {
            return _EmptyState(
              title: 'No tasks yet',
              message:
                  'Start by adding a task – keep everything organised in one sharp workspace.',
              asset: widget.emptyAsset,
              actionLabel: 'Add your first task',
              onTap: () => _showAddDialog(context),
            );
          }

          final bool canClearFilter =
              widget.lockedFilter == null && activeFilter != null;

          if (filtered.isEmpty) {
            return _EmptyState(
              title: 'No ${activeFilter?.label.toLowerCase()} tasks',
              message:
                  'You have no tasks marked as ${activeFilter?.label.toLowerCase()}. Add one or return to all tasks.',
              asset: widget.emptyAsset,
              actionLabel: 'Add task',
              onTap: () => _showAddDialog(context),
              secondaryActionLabel: canClearFilter ? 'View all tasks' : null,
              secondaryOnTap: canClearFilter ? () => _changeFilter(null) : null,
            );
          }

          final todoCount = tasks
              .where((task) => task.status == TaskStatus.todo)
              .length;
          final inProgressCount = tasks
              .where((task) => task.status == TaskStatus.inProgress)
              .length;
          final doneCount = tasks
              .where((task) => task.status == TaskStatus.done)
              .length;

          return RefreshIndicator(
            onRefresh: () async =>
                ref.read(taskListProvider.notifier).refresh(),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 120),
              children: [
                if (widget.onSummaryTap != null) ...[
                  Text(
                    'Overview',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _StatusSummaryRow(
                    todo: todoCount,
                    inProgress: inProgressCount,
                    done: doneCount,
                    onTap: _navigateViaSummary,
                  ),
                  const SizedBox(height: 24),
                ],
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      widget.heading,
                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    IconButton(
                      tooltip: 'Refresh',
                      onPressed: () =>
                          ref.read(taskListProvider.notifier).refresh(),
                      icon: const Icon(Icons.refresh_rounded),
                    ),
                  ],
                ),
                if (widget.showFilterBar) ...[
                  const SizedBox(height: 16),
                  _StatusFilterBar(
                    selected: activeFilter,
                    onChanged: _changeFilter,
                  ),
                ],
                const SizedBox(height: 16),
                FilledButton.icon(
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('New task'),
                  onPressed: () => _showAddDialog(context),
                ),
                const SizedBox(height: 24),
                ...filtered.map(
                  (task) => Padding(
                    padding: const EdgeInsets.only(bottom: 18),
                    child: _TaskCard(
                      task: task,
                      onStatusChanged: (status) => ref
                          .read(taskListProvider.notifier)
                          .changeStatus(task.id, status),
                      onDelete: () => ref
                          .read(taskListProvider.notifier)
                          .deleteTask(task.id),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => _ErrorState(error: e.toString()),
      ),
    );
  }

  void _showAddDialog(BuildContext context) {
    final titleCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    var selectedStatus = widget.lockedFilter ?? TaskStatus.todo;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Add task',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: titleCtrl,
                      decoration: const InputDecoration(labelText: 'Title'),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: descCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Description',
                      ),
                      minLines: 2,
                      maxLines: 4,
                    ),
                    const SizedBox(height: 14),
                    DropdownButtonFormField<TaskStatus>(
                      initialValue: selectedStatus,
                      decoration: const InputDecoration(labelText: 'Status'),
                      items: TaskStatus.values
                          .map(
                            (status) => DropdownMenuItem<TaskStatus>(
                              value: status,
                              child: Row(
                                children: [
                                  Icon(
                                    status == TaskStatus.done
                                        ? Icons.check_circle
                                        : status == TaskStatus.inProgress
                                        ? Icons.timelapse
                                        : Icons.play_circle_outline,
                                    color: status.accent,
                                  ),
                                  const SizedBox(width: 10),
                                  Text(status.label),
                                ],
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setModalState(() => selectedStatus = value);
                        }
                      },
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => Navigator.of(ctx).pop(),
                            child: const Text('Cancel'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: FilledButton(
                            onPressed: () async {
                              final title = titleCtrl.text.trim();
                              if (title.isEmpty) return;
                              await ref
                                  .read(taskListProvider.notifier)
                                  .addTask(
                                    title,
                                    description: descCtrl.text.trim(),
                                    status: selectedStatus,
                                  );
                              if (context.mounted) Navigator.of(ctx).pop();
                            },
                            child: const Text('Add task'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TaskCard extends StatelessWidget {
  const _TaskCard({
    required this.task,
    required this.onStatusChanged,
    required this.onDelete,
  });

  final TaskModel task;
  final ValueChanged<TaskStatus> onStatusChanged;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = task.status.accent;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: () {},
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: LinearGradient(
              colors: [
                accent.withValues(alpha: 0.12),
                Colors.white.withValues(alpha: 0.95),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            border: Border.all(color: accent.withValues(alpha: 0.25)),
            boxShadow: [
              BoxShadow(
                color: accent.withValues(alpha: 0.18),
                blurRadius: 28,
                offset: const Offset(0, 16),
              ),
            ],
          ),
          padding: const EdgeInsets.fromLTRB(22, 20, 22, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _StatusBadge(status: task.status),
                  const Spacer(),
                  PopupMenuButton<TaskStatus>(
                    icon: const Icon(Icons.more_vert_rounded),
                    tooltip: 'Change status',
                    onSelected: onStatusChanged,
                    itemBuilder: (context) => TaskStatus.values
                        .map(
                          (status) => PopupMenuItem<TaskStatus>(
                            value: status,
                            child: Row(
                              children: [
                                Icon(
                                  status == TaskStatus.done
                                      ? Icons.check_circle
                                      : status == TaskStatus.inProgress
                                      ? Icons.timelapse
                                      : Icons.play_circle_outline,
                                  color: status.accent,
                                  size: 18,
                                ),
                                const SizedBox(width: 12),
                                Text(status.label),
                              ],
                            ),
                          ),
                        )
                        .toList(),
                  ),
                  IconButton(
                    onPressed: onDelete,
                    icon: const Icon(Icons.delete_outline_rounded),
                    color: theme.colorScheme.error,
                    tooltip: 'Delete task',
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                task.title,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  decoration: task.status == TaskStatus.done
                      ? TextDecoration.lineThrough
                      : TextDecoration.none,
                ),
              ),
              if (task.description.isNotEmpty) ...[
                const SizedBox(height: 10),
                Text(
                  task.description,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.75),
                  ),
                ),
              ],
              const SizedBox(height: 16),
              Row(
                children: [
                  Transform.scale(
                    scale: 1.1,
                    child: Checkbox(
                      value: task.status == TaskStatus.done,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6),
                      ),
                      onChanged: (v) => onStatusChanged(
                        (v ?? false) ? TaskStatus.done : TaskStatus.todo,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    task.status == TaskStatus.done
                        ? 'Mark as not completed'
                        : 'Mark as completed',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status});

  final TaskStatus status;

  @override
  Widget build(BuildContext context) {
    final color = status.accent;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            status == TaskStatus.done
                ? Icons.check_circle
                : status == TaskStatus.inProgress
                ? Icons.timelapse
                : Icons.play_circle_outline,
            size: 18,
            color: color,
          ),
          const SizedBox(width: 6),
          Text(
            status.label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusFilterBar extends StatelessWidget {
  const _StatusFilterBar({required this.selected, required this.onChanged});

  final TaskStatus? selected;
  final ValueChanged<TaskStatus?> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        ChoiceChip(
          label: const Text('All'),
          selected: selected == null,
          labelStyle: theme.textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
          onSelected: (_) => onChanged(null),
        ),
        ...TaskStatus.values.map(
          (status) => ChoiceChip(
            label: Text(status.label),
            selected: selected == status,
            labelStyle: theme.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
            avatar: Icon(
              status == TaskStatus.done
                  ? Icons.check_circle
                  : status == TaskStatus.inProgress
                  ? Icons.timelapse
                  : Icons.play_circle_outline,
              size: 18,
              color: status.accent,
            ),
            selectedColor: status.accent.withValues(alpha: 0.18),
            backgroundColor: theme.colorScheme.surface,
            side: BorderSide(color: status.accent.withValues(alpha: 0.4)),
            onSelected: (_) => onChanged(status),
          ),
        ),
      ],
    );
  }
}

class _StatusSummaryRow extends StatelessWidget {
  const _StatusSummaryRow({
    required this.todo,
    required this.inProgress,
    required this.done,
    required this.onTap,
  });

  final int todo;
  final int inProgress;
  final int done;
  final void Function(TaskStatus status) onTap;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        _StatusSummaryCard(
          status: TaskStatus.todo,
          label: 'To Do',
          count: todo,
          icon: Icons.playlist_add_check_circle_outlined,
          onTap: () => onTap(TaskStatus.todo),
        ),
        _StatusSummaryCard(
          status: TaskStatus.inProgress,
          label: 'In Progress',
          count: inProgress,
          icon: Icons.timelapse,
          onTap: () => onTap(TaskStatus.inProgress),
        ),
        _StatusSummaryCard(
          status: TaskStatus.done,
          label: 'Completed',
          count: done,
          icon: Icons.verified_rounded,
          onTap: () => onTap(TaskStatus.done),
        ),
      ],
    );
  }
}

class _StatusSummaryCard extends StatelessWidget {
  const _StatusSummaryCard({
    required this.status,
    required this.label,
    required this.count,
    required this.icon,
    required this.onTap,
  });

  final TaskStatus status;
  final String label;
  final int count;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = status.accent;
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: Container(
        width: 170,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            colors: [
              color.withValues(alpha: 0.18),
              Colors.white.withValues(alpha: 0.92),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          border: Border.all(color: color.withValues(alpha: 0.25)),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.18),
              blurRadius: 28,
              offset: const Offset(0, 16),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color),
            const SizedBox(height: 16),
            Text(
              label,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '$count task${count == 1 ? '' : 's'}',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: Theme.of(
                  context,
                ).colorScheme.onSurface.withValues(alpha: 0.85),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.title,
    required this.message,
    required this.asset,
    this.onTap,
    this.actionLabel,
    this.secondaryActionLabel,
    this.secondaryOnTap,
  });

  final String title;
  final String message;
  final String asset;
  final VoidCallback? onTap;
  final String? actionLabel;
  final String? secondaryActionLabel;
  final VoidCallback? secondaryOnTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(32),
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [Color(0xFF4F7CFF), Color(0xFF6F4BFF)],
                ),
              ),
              child: asset.toLowerCase().endsWith('.svg')
                  ? SvgPicture.asset(asset, width: 160)
                  : Image.asset(asset, width: 160),
            ),
            const SizedBox(height: 24),
            Text(
              title,
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              message,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.68),
              ),
              textAlign: TextAlign.center,
            ),
            if (onTap != null && actionLabel != null) ...[
              const SizedBox(height: 24),
              FilledButton.icon(
                icon: const Icon(Icons.add_circle_outline_rounded),
                label: Text(actionLabel!),
                onPressed: onTap,
              ),
            ],
            if (secondaryActionLabel != null && secondaryOnTap != null)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: TextButton(
                  onPressed: secondaryOnTap,
                  child: Text(secondaryActionLabel!),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.error});
  final String error;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.error_outline_rounded,
            size: 52,
            color: Color(0xFFFF6B6B),
          ),
          const SizedBox(height: 16),
          Text(
            'Something went wrong',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Text(
              error,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
