import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../models/models.dart';
import '../state/jobfinder_state.dart';
import '../widgets/feedback.dart';

class JobForm extends StatefulWidget {
  const JobForm(this.state, {this.job, super.key});
  final JobFinderState state;
  final Lowongan? job;
  @override
  State<JobForm> createState() => _JobFormState();
}

class _JobFormState extends State<JobForm> {
  final form = GlobalKey<FormState>();
  late final position = TextEditingController(text: widget.job?.posisi);
  late final company = TextEditingController(text: widget.job?.perusahaan);
  late final location = TextEditingController(text: widget.job?.lokasi);
  late final description = TextEditingController(text: widget.job?.deskripsi);
  late final salary = TextEditingController(text: widget.job?.gaji?.toString());

  @override
  void dispose() {
    for (final controller in [
      position,
      company,
      location,
      description,
      salary,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  Widget field(
    String label,
    TextEditingController controller, {
    bool required = false,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: TextFormField(
      controller: controller,
      maxLines: controller == description ? 4 : 1,
      keyboardType: controller == salary ? TextInputType.number : null,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
      validator: (value) {
        final text = value?.trim() ?? '';
        if (required && text.isEmpty) return 'Wajib diisi';
        if (controller == salary &&
            text.isNotEmpty &&
            !RegExp(r'^\d+$').hasMatch(text)) {
          return 'Masukkan angka bulat';
        }
        if (controller == salary &&
            text.isNotEmpty &&
            int.tryParse(text) == null) {
          return 'Nominal terlalu besar';
        }
        return null;
      },
    ),
  );

  Future<void> submit() async {
    if (!form.currentState!.validate()) return;
    final ok = await perform(
      context,
      () => widget.state.saveJob({
        'posisi': position.text.trim(),
        'perusahaan': company.text.trim(),
        'lokasi_kerja': location.text.trim(),
        'deskripsi': description.text.trim(),
        'gaji': int.tryParse(salary.text.trim()),
      }, widget.job?.id),
      'Lowongan berhasil disimpan.',
    );
    if (ok && mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.state,
    builder: (context, _) => Scaffold(
      appBar: AppBar(
        title: Text(widget.job == null ? 'Tambah lowongan' : 'Ubah lowongan'),
      ),
      body: Form(
        key: form,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            field('Posisi', position, required: true),
            field('Perusahaan', company, required: true),
            field('Lokasi kerja', location, required: true),
            field('Deskripsi', description),
            field('Gaji (Rupiah)', salary),
            if (widget.state.busy) const LinearProgressIndicator(),
            FilledButton(
              onPressed: widget.state.busy ? null : submit,
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    ),
  );
}

class ApplicationForm extends StatefulWidget {
  const ApplicationForm(this.state, {this.jobId, this.item, super.key});
  final JobFinderState state;
  final int? jobId;
  final Lamaran? item;
  @override
  State<ApplicationForm> createState() => _ApplicationFormState();
}

class _ApplicationFormState extends State<ApplicationForm> {
  final form = GlobalKey<FormState>();
  late final description = TextEditingController(text: widget.item?.deskripsi);
  late int? selected = widget.item?.lowonganId ?? widget.jobId;
  PlatformFile? cv;
  bool picking = false;

  @override
  void dispose() {
    description.dispose();
    super.dispose();
  }

  Future<void> pick() async {
    setState(() => picking = true);
    try {
      final result = await FilePicker.platform.pickFiles(withData: true);
      if (!mounted || result == null) return;
      final file = result.files.single;
      setState(() => cv = null);
      if (!const [
        'pdf',
        'doc',
        'docx',
      ].contains(file.extension?.toLowerCase())) {
        message(
          context,
          'Format file salah. Gunakan PDF, DOC, atau DOCX.',
          error: true,
        );
      } else if (file.size > 2 * 1024 * 1024) {
        message(context, 'File terlalu besar. Maksimal 2 MB.', error: true);
      } else if (file.bytes == null || file.bytes!.isEmpty) {
        message(
          context,
          'File CV kosong atau tidak dapat dibaca.',
          error: true,
        );
      } else {
        setState(() => cv = file);
      }
    } catch (_) {
      if (mounted)
        message(context, 'File CV tidak dapat dipilih.', error: true);
    } finally {
      if (mounted) setState(() => picking = false);
    }
  }

  Future<void> submit() async {
    if (!widget.state.network) {
      message(
        context,
        'Perubahan hanya dapat dilakukan saat online',
        error: true,
      );
      return;
    }
    if (!form.currentState!.validate()) return;
    if (widget.item == null && cv == null) {
      message(context, 'Pilih file CV sebelum mengirim lamaran.', error: true);
      return;
    }
    final ok = await perform(
      context,
      () => widget.state.saveApplication(
        widget.item?.id,
        selected!,
        description.text.trim(),
        cv,
      ),
      'Lamaran berhasil disimpan.',
    );
    if (ok && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.state,
    builder: (context, _) {
      final jobs = {for (final job in widget.state.jobs) job.id: job.posisi};
      if (selected != null)
        jobs.putIfAbsent(
          selected!,
          () => widget.item?.lowongan?.posisi ?? 'Lowongan #$selected',
        );
      final disabled = widget.state.busy || picking;
      return Scaffold(
        appBar: AppBar(
          title: Text(widget.item == null ? 'Kirim lamaran' : 'Ubah lamaran'),
        ),
        body: Form(
          key: form,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              DropdownButtonFormField<int>(
                initialValue: selected,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Lowongan',
                  border: OutlineInputBorder(),
                ),
                items: jobs.entries
                    .map(
                      (job) => DropdownMenuItem(
                        value: job.key,
                        child: Text(job.value, overflow: TextOverflow.ellipsis),
                      ),
                    )
                    .toList(),
                onChanged: disabled ? null : (value) => selected = value,
                validator: (value) => value == null ? 'Pilih lowongan' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: description,
                minLines: 3,
                maxLines: 6,
                decoration: const InputDecoration(
                  labelText: 'Deskripsi lamaran',
                  border: OutlineInputBorder(),
                ),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Wajib diisi'
                    : null,
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: disabled ? null : pick,
                icon: const Icon(Icons.attach_file),
                label: const Text('Pilih CV'),
              ),
              Text(
                cv?.name ??
                    widget.item?.namaCv ??
                    'PDF, DOC, atau DOCX hingga 2 MB',
              ),
              const SizedBox(height: 12),
              if (disabled) const LinearProgressIndicator(),
              FilledButton(
                onPressed: disabled ? null : submit,
                child: const Text('Simpan lamaran'),
              ),
            ],
          ),
        ),
      );
    },
  );
}
