import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config/api_config.dart';
import '../models/models.dart';
import '../services/api_service.dart';
import '../state/jobfinder_state.dart';
import '../widgets/feedback.dart';
import 'forms.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage(this.state, {super.key});
  final JobFinderState state;
  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  JobFinderState get state => widget.state;
  int index = 0;
  String query = '';
  List<Lowongan>? remoteResults;
  int searchRequest = 0;

  void open(Widget page) =>
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));

  Future<void> search(String input) async {
    final request = ++searchRequest;
    setState(() {
      query = input.trim();
      remoteResults = null;
    });
    if (query.isEmpty || state.offline) return;
    try {
      final results = await state.search(query);
      if (mounted && request == searchRequest && !state.offline) {
        setState(() => remoteResults = results);
      }
    } on ApiError catch (error) {
      if (mounted && request == searchRequest)
        message(context, error.message, error: true);
    }
  }

  Future<void> detail(Lowongan job) async {
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => JobDetail(state, job)));
  }

  Future<void> delete(String label, Future<void> Function() action) async {
    if (await confirmDelete(context, label) && mounted) {
      await perform(context, action, 'Data berhasil dihapus.');
    }
  }

  Future<void> openCv(String path) async {
    final uri = Uri.parse('${Uri.parse(ApiConfig.baseUrl).origin}/')
        .resolve(path);
    if (!const ['http', 'https'].contains(uri.scheme) ||
        !await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      throw const ApiError(-1, 'CV tidak dapat dibuka.');
    }
  }

  Widget jobCard(Lowongan job) => Card(
    child: ListTile(
      leading: const Icon(Icons.work_outline),
      title: Text(job.posisi),
      subtitle: Text('${job.perusahaan}\n${job.lokasi} • ${rupiah(job.gaji)}'),
      trailing: const Icon(Icons.chevron_right),
      isThreeLine: true,
      onTap: () => detail(job),
    ),
  );

  List<Widget> applicationCards(User account) => [
    if (state.applications.isEmpty)
      const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text('Belum ada lamaran.'),
        ),
      ),
    for (final item in state.applications)
      Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.lowongan?.posisi ??
                    state.jobs
                        .where((job) => job.id == item.lowonganId)
                        .firstOrNull
                        ?.posisi ??
                    'Lowongan #${item.lowonganId}',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              if (account.isAdmin)
                Text('Pelamar: ${item.user?.name ?? '#${item.userId}'}'),
              Text(item.deskripsi),
              if (item.namaCv != null) Text(item.namaCv!),
              if (item.createdAt.isNotEmpty) Text(item.createdAt),
              Wrap(
                children: [
                  if (item.cvUrl != null && item.cvUrl!.isNotEmpty)
                    TextButton.icon(
                      onPressed: () async {
                        try {
                          await openCv(item.cvUrl!);
                        } catch (_) {
                          if (mounted)
                            message(
                              context,
                              'CV tidak dapat dibuka.',
                              error: true,
                            );
                        }
                      },
                      icon: const Icon(Icons.description_outlined),
                      label: const Text('Lihat CV'),
                    ),
                  if (!account.isAdmin && account.id == item.userId)
                    TextButton.icon(
                      onPressed: state.busy
                          ? null
                          : () => open(ApplicationForm(state, item: item)),
                      icon: const Icon(Icons.edit_outlined),
                      label: const Text('Ubah'),
                    ),
                  if (account.isAdmin || account.id == item.userId)
                    TextButton.icon(
                      onPressed: state.busy
                          ? null
                          : () => delete(
                              'lamaran',
                              () => state.deleteApplication(item.id),
                            ),
                      icon: const Icon(Icons.delete_outline),
                      label: const Text('Hapus'),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
  ];

  List<Widget> content(User account) {
    switch (index) {
      case 0:
        return [
          Text(
            'Selamat datang, ${account.name}',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 12),
          if (account.isAdmin) ...[
            Card(
              child: ListTile(
                leading: const Icon(Icons.work),
                title: const Text('Lowongan tersedia'),
                trailing: Text('${state.jobs.length}'),
                onTap: () => setState(() => index = 1),
              ),
            ),
            Card(
              child: ListTile(
                leading: const Icon(Icons.assignment),
                title: const Text('Lamaran masuk'),
                trailing: Text('${state.applications.length}'),
                onTap: () => setState(() => index = 2),
              ),
            ),
          ] else ...[
            Text(
              'Lamaran saya',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            ...applicationCards(account),
          ],
        ];
      case 1:
        final term = query.toLowerCase();
        final jobs =
            (!state.offline ? remoteResults : null) ??
            state.jobs
                .where(
                  (job) => '${job.posisi} ${job.perusahaan} ${job.lokasi}'
                      .toLowerCase()
                      .contains(term),
                )
                .toList();
        return [
          TextField(
            onChanged: search,
            decoration: const InputDecoration(
              labelText: 'Cari lowongan',
              prefixIcon: Icon(Icons.search),
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          if (jobs.isEmpty && !state.busy)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text('Tidak ada lowongan yang ditemukan.'),
              ),
            ),
          ...jobs.map(jobCard),
        ];
      case 2:
        return applicationCards(account);
      default:
        return [
          ListTile(
            leading: const Icon(Icons.account_circle),
            title: Text(account.name),
            subtitle: Text(
              '${account.email}\n${account.isAdmin ? 'Admin' : 'Pelamar'}',
            ),
          ),
          OutlinedButton.icon(
            onPressed: state.busy
                ? null
                : () => perform(context, state.logout, 'Anda telah keluar.'),
            icon: const Icon(Icons.logout),
            label: const Text('Keluar'),
          ),
        ];
    }
  }

  @override
  Widget build(BuildContext context) {
    final account = state.user!;
    final time = state.lastSync?.toLocal();
    final syncText = time == null
        ? 'Belum pernah sinkron'
        : 'Sinkron terakhir ${MaterialLocalizations.of(context).formatShortDate(time)} '
              '${TimeOfDay.fromDateTime(time).format(context)}';
    final failedWithoutCache =
        state.syncError != null &&
        state.lastSync == null &&
        state.jobs.isEmpty &&
        state.applications.isEmpty &&
        index != 3;
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'JobFinder – Portal Lowongan Kerja Kabupaten Bandung',
          maxLines: 2,
          style: TextStyle(fontSize: 16),
        ),
        actions: [
          IconButton(
            tooltip: 'Ganti tema',
            onPressed: state.toggleTheme,
            icon: Icon(state.dark ? Icons.light_mode : Icons.dark_mode),
          ),
        ],
      ),
      body: Column(
        children: [
          if (state.busy) const LinearProgressIndicator(),
          ListTile(
            dense: true,
            tileColor: Theme.of(context).colorScheme.surfaceContainerHighest,
            leading: Icon(
              state.offline ? Icons.cloud_off : Icons.cloud_done_outlined,
            ),
            title: Text(
              state.offline
                  ? 'Mode Offline – menampilkan data tersimpan'
                  : 'Online',
            ),
            subtitle: Text(
              state.syncError == null
                  ? syncText
                  : '${state.syncError}\n$syncText',
            ),
            trailing: state.offline
                ? TextButton(
                    onPressed: state.sync,
                    child: const Text('Coba Lagi'),
                  )
                : null,
          ),
          Expanded(
            child: failedWithoutCache
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.cloud_off, size: 48),
                        const Text('Gagal terhubung ke server'),
                        FilledButton(
                          onPressed: state.busy ? null : state.sync,
                          child: const Text('Coba Lagi'),
                        ),
                      ],
                    ),
                  )
                : RefreshIndicator(
                    onRefresh: () async {
                      await state.sync();
                      if (mounted) setState(() => remoteResults = null);
                    },
                    child: ListView(
                      key: ValueKey(index),
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
                      children: content(account),
                    ),
                  ),
          ),
        ],
      ),
      floatingActionButton: index == 1 && account.isAdmin
          ? FloatingActionButton.extended(
              onPressed: state.busy ? null : () => open(JobForm(state)),
              icon: const Icon(Icons.add),
              label: const Text('Tambah lowongan'),
            )
          : index == 2 && !account.isAdmin
          ? FloatingActionButton.extended(
              onPressed: state.busy ? null : () => open(ApplicationForm(state)),
              icon: const Icon(Icons.add),
              label: const Text('Kirim lamaran'),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (value) => setState(() {
          if (value != index) {
            query = '';
            remoteResults = null;
            searchRequest++;
          }
          index = value;
        }),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: Icon(Icons.work_outline),
            label: 'Lowongan',
          ),
          NavigationDestination(
            icon: Icon(Icons.assignment_outlined),
            label: 'Lamaran',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}

class JobDetail extends StatefulWidget {
  const JobDetail(this.state, this.initial, {super.key});
  final JobFinderState state;
  final Lowongan initial;
  @override
  State<JobDetail> createState() => _JobDetailState();
}

class _JobDetailState extends State<JobDetail> {
  late Lowongan job = widget.initial;
  JobFinderState get state => widget.state;

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    try {
      final fresh = await state.detail(job);
      if (mounted) setState(() => job = fresh);
    } on ApiError catch (error) {
      if (mounted) message(context, error.message, error: true);
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: state,
    builder: (context, _) => Scaffold(
      appBar: AppBar(title: const Text('Detail lowongan')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(job.posisi, style: Theme.of(context).textTheme.headlineSmall),
          Text(job.perusahaan),
          Text(job.lokasi),
          Text(rupiah(job.gaji)),
          if (job.createdAt.isNotEmpty) Text('Terbit: ${job.createdAt}'),
          const SizedBox(height: 16),
          Text(job.deskripsi ?? 'Deskripsi belum dicantumkan.'),
          const SizedBox(height: 20),
          if (state.user?.isAdmin == true) ...[
            FilledButton(
              onPressed: state.busy
                  ? null
                  : () async {
                      final saved = await Navigator.push<bool>(
                        context,
                        MaterialPageRoute(
                          builder: (_) => JobForm(state, job: job),
                        ),
                      );
                      if (saved == true && mounted) await load();
                    },
              child: const Text('Ubah lowongan'),
            ),
            OutlinedButton(
              onPressed: state.busy
                  ? null
                  : () async {
                      if (!await confirmDelete(context, 'lowongan') ||
                          !context.mounted)
                        return;
                      final ok = await perform(
                        context,
                        () => state.deleteJob(job.id),
                        'Lowongan berhasil dihapus.',
                      );
                      if (ok && context.mounted) Navigator.pop(context);
                    },
              child: const Text('Hapus lowongan'),
            ),
          ] else if (state.user != null)
            FilledButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ApplicationForm(state, jobId: job.id),
                ),
              ),
              child: const Text('Lamar lowongan'),
            ),
        ],
      ),
    ),
  );
}
