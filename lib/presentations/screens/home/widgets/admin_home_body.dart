import 'package:flutter/material.dart';

/// Model representasi data ringkasan & user yang terhubung ke MikroTik
class MikrotikUserSession {
  final String id;
  final String username;
  final String profile;
  final String serviceType; // 'hotspot' atau 'pppoe'
  final String ipAddress;
  final String macAddress;
  final String uptime;
  final int rxBytes;
  final int txBytes;
  final bool isBlocked;

  const MikrotikUserSession({
    required this.id,
    required this.username,
    required this.profile,
    required this.serviceType,
    required this.ipAddress,
    required this.macAddress,
    required this.uptime,
    required this.rxBytes,
    required this.txBytes,
    this.isBlocked = false,
  });

  int get totalBytes => rxBytes + txBytes;

  String formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    final kb = bytes / 1024;
    if (kb < 1024) return '${kb.toStringAsFixed(1)} KB';
    final mb = kb / 1024;
    if (mb < 1024) return '${mb.toStringAsFixed(1)} MB';
    final gb = mb / 1024;
    return '${gb.toStringAsFixed(2)} GB';
  }
}

class MikrotikRouterSummary {
  final String routerName;
  final String routerIp;
  final String routerBoard;
  final String routerOsVersion;
  final String uptime;
  final double cpuLoadPercent;
  final double memoryUsagePercent;
  final int hotspotActiveCount;
  final int pppoeActiveCount;
  final bool isOnline;

  const MikrotikRouterSummary({
    required this.routerName,
    required this.routerIp,
    required this.routerBoard,
    required this.routerOsVersion,
    required this.uptime,
    required this.cpuLoadPercent,
    required this.memoryUsagePercent,
    required this.hotspotActiveCount,
    required this.pppoeActiveCount,
    required this.isOnline,
  });

  int get totalConnectedUsers => hotspotActiveCount + pppoeActiveCount;
}

class HomeBody extends StatefulWidget {
  final MikrotikRouterSummary summary;
  final List<MikrotikUserSession> activeUsers;
  final bool isLoading;
  final String? errorMessage;
  final Future<void> Function() onRefresh;
  final void Function(MikrotikUserSession user)? onUserTap;
  final void Function(MikrotikUserSession user)? onDisconnectUser;

  const HomeBody({
    super.key,
    required this.summary,
    required this.activeUsers,
    required this.onRefresh,
    this.isLoading = false,
    this.errorMessage,
    this.onUserTap,
    this.onDisconnectUser,
  });

  @override
  State<HomeBody> createState() => _HomeBodyState();
}

class _HomeBodyState extends State<HomeBody> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedFilter = 'all'; // 'all', 'hotspot', 'pppoe'
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<MikrotikUserSession> get _filteredUsers {
    return widget.activeUsers.where((user) {
      final matchesFilter =
          _selectedFilter == 'all' ||
          user.serviceType.toLowerCase() == _selectedFilter;

      final query = _searchQuery.trim().toLowerCase();
      if (query.isEmpty) return matchesFilter;

      final matchesQuery =
          user.username.toLowerCase().contains(query) ||
          user.ipAddress.toLowerCase().contains(query) ||
          user.macAddress.toLowerCase().contains(query) ||
          user.profile.toLowerCase().contains(query);

      return matchesFilter && matchesQuery;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.isLoading && widget.activeUsers.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (widget.errorMessage != null && widget.activeUsers.isEmpty) {
      return _ErrorStateView(
        message: widget.errorMessage!,
        onRetry: widget.onRefresh,
      );
    }

    final filtered = _filteredUsers;

    return RefreshIndicator(
      onRefresh: widget.onRefresh,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            sliver: SliverToBoxAdapter(
              child: _RouterStatusCard(summary: widget.summary),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            sliver: SliverToBoxAdapter(
              child: _ConnectedUsersSummaryRow(summary: widget.summary),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            sliver: SliverToBoxAdapter(
              child: _SearchAndFilterBar(
                controller: _searchController,
                selectedFilter: _selectedFilter,
                onSearchChanged: (value) {
                  setState(() => _searchQuery = value);
                },
                onClearSearch: () {
                  _searchController.clear();
                  setState(() => _searchQuery = '');
                },
                onFilterChanged: (filter) {
                  setState(() => _selectedFilter = filter);
                },
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 6),
            sliver: SliverToBoxAdapter(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Pengguna Terhubung (${filtered.length})',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  if (widget.isLoading)
                    const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                ],
              ),
            ),
          ),
          if (filtered.isEmpty)
            const SliverFillRemaining(
              hasScrollBody: false,
              child: _EmptyUsersView(),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              sliver: SliverList.separated(
                itemCount: filtered.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final user = filtered[index];
                  return _ConnectedUserTile(
                    user: user,
                    onTap: widget.onUserTap != null
                        ? () => widget.onUserTap!(user)
                        : null,
                    onDisconnect: widget.onDisconnectUser != null
                        ? () => widget.onDisconnectUser!(user)
                        : null,
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _RouterStatusCard extends StatelessWidget {
  final MikrotikRouterSummary summary;

  const _RouterStatusCard({required this.summary});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final statusColor = summary.isOnline ? Colors.green : Colors.red;

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.router_rounded,
                    color: colorScheme.onPrimaryContainer,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        summary.routerName,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${summary.routerIp} • ${summary.routerBoard} (v${summary.routerOsVersion})',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: statusColor.withValues(alpha: 0.4),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.circle, size: 8, color: statusColor),
                      const SizedBox(width: 6),
                      Text(
                        summary.isOnline ? 'Online' : 'Offline',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: statusColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            const Divider(height: 1),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _ResourceMetric(
                  label: 'CPU Load',
                  value: '${summary.cpuLoadPercent.toStringAsFixed(0)}%',
                  progress: (summary.cpuLoadPercent / 100).clamp(0.0, 1.0),
                ),
                const SizedBox(width: 16),
                _ResourceMetric(
                  label: 'RAM Usage',
                  value: '${summary.memoryUsagePercent.toStringAsFixed(0)}%',
                  progress: (summary.memoryUsagePercent / 100).clamp(0.0, 1.0),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Icon(
                  Icons.schedule_rounded,
                  size: 14,
                  color: colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 6),
                Text(
                  'Uptime: ${summary.uptime}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ResourceMetric extends StatelessWidget {
  final String label;
  final String value;
  final double progress;

  const _ResourceMetric({
    required this.label,
    required this.value,
    required this.progress,
  });

  @override
  Widget build(BuildContext context) {
    final color = progress > 0.85
        ? Colors.red
        : progress > 0.65
            ? Colors.orange
            : Theme.of(context).colorScheme.primary;

    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: Theme.of(context).textTheme.bodySmall),
              Text(
                value,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 6,
              color: color,
              backgroundColor: color.withValues(alpha: 0.15),
            ),
          ),
        ],
      ),
    );
  }
}

class _ConnectedUsersSummaryRow extends StatelessWidget {
  final MikrotikRouterSummary summary;

  const _ConnectedUsersSummaryRow({required this.summary});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _StatBox(
            title: 'Total User',
            value: summary.totalConnectedUsers.toString(),
            icon: Icons.group_rounded,
            accentColor: Theme.of(context).colorScheme.primary,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _StatBox(
            title: 'Hotspot',
            value: summary.hotspotActiveCount.toString(),
            icon: Icons.wifi_tethering_rounded,
            accentColor: Colors.teal,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _StatBox(
            title: 'PPPoE',
            value: summary.pppoeActiveCount.toString(),
            icon: Icons.lan_rounded,
            accentColor: Colors.indigo,
          ),
        ),
      ],
    );
  }
}

class _StatBox extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color accentColor;

  const _StatBox({
    required this.title,
    required this.value,
    required this.icon,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
              ),
              Icon(icon, size: 18, color: accentColor),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: accentColor,
                ),
          ),
        ],
      ),
    );
  }
}

class _SearchAndFilterBar extends StatelessWidget {
  final TextEditingController controller;
  final String selectedFilter;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onClearSearch;
  final ValueChanged<String> onFilterChanged;

  const _SearchAndFilterBar({
    required this.controller,
    required this.selectedFilter,
    required this.onSearchChanged,
    required this.onClearSearch,
    required this.onFilterChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TextField(
          controller: controller,
          onChanged: onSearchChanged,
          decoration: InputDecoration(
            hintText: 'Cari username, IP, MAC, atau profile...',
            prefixIcon: const Icon(Icons.search_rounded),
            suffixIcon: controller.text.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.clear_rounded),
                    onPressed: onClearSearch,
                  )
                : null,
            filled: true,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            contentPadding: const EdgeInsets.symmetric(vertical: 0),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            _FilterChipItem(
              label: 'Semua',
              selected: selectedFilter == 'all',
              onTap: () => onFilterChanged('all'),
            ),
            const SizedBox(width: 8),
            _FilterChipItem(
              label: 'Hotspot',
              selected: selectedFilter == 'hotspot',
              onTap: () => onFilterChanged('hotspot'),
            ),
            const SizedBox(width: 8),
            _FilterChipItem(
              label: 'PPPoE',
              selected: selectedFilter == 'pppoe',
              onTap: () => onFilterChanged('pppoe'),
            ),
          ],
        ),
      ],
    );
  }
}

class _FilterChipItem extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChipItem({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
    );
  }
}

class _ConnectedUserTile extends StatelessWidget {
  final MikrotikUserSession user;
  final VoidCallback? onTap;
  final VoidCallback? onDisconnect;

  const _ConnectedUserTile({
    required this.user,
    this.onTap,
    this.onDisconnect,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isPppoe = user.serviceType.toLowerCase() == 'pppoe';
    final badgeColor = isPppoe ? Colors.indigo : Colors.teal;

    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: colorScheme.outlineVariant),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: badgeColor.withValues(alpha: 0.14),
                foregroundColor: badgeColor,
                child: Icon(
                  isPppoe ? Icons.lan_rounded : Icons.wifi_rounded,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            user.username,
                            style: Theme.of(context)
                                .textTheme
                                .titleSmall
                                ?.copyWith(fontWeight: FontWeight.bold),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: badgeColor.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            user.serviceType.toUpperCase(),
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: badgeColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'IP: ${user.ipAddress} • MAC: ${user.macAddress}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Profile: ${user.profile} • Time: ${user.uptime} • Usage: ${user.formatBytes(user.totalBytes)}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              if (onDisconnect != null)
                IconButton(
                  tooltip: 'Putuskan sesi (Disconnect)',
                  icon: Icon(
                    Icons.link_off_rounded,
                    color: colorScheme.error,
                  ),
                  onPressed: onDisconnect,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyUsersView extends StatelessWidget {
  const _EmptyUsersView();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.person_off_outlined,
            size: 48,
            color: colorScheme.onSurfaceVariant,
          ),
          const SizedBox(height: 12),
          Text(
            'Tidak ada pengguna yang cocok',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            'Coba ubah filter layanan atau kata kunci pencarian.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
          ),
        ],
      ),
    );
  }
}

class _ErrorStateView extends StatelessWidget {
  final String message;
  final Future<void> Function() onRetry;

  const _ErrorStateView({
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.error_outline_rounded,
              size: 48,
              color: colorScheme.error,
            ),
            const SizedBox(height: 12),
            Text(
              'Gagal memuat data MikroTik',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 6),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: () => onRetry(),
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Coba Lagi'),
            ),
          ],
        ),
      ),
    );
  }
}
