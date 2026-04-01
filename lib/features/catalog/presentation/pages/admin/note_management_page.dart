import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:la_perfume_store/features/catalog/domain/entities/olfative_note.dart';
import 'package:la_perfume_store/features/catalog/presentation/providers/catalog_provider.dart';
import 'note_metadata_form.dart';

class NoteManagementPage extends ConsumerStatefulWidget {
  const NoteManagementPage({super.key});

  @override
  ConsumerState<NoteManagementPage> createState() => _NoteManagementPageState();
}

class _NoteManagementPageState extends ConsumerState<NoteManagementPage> {
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final allNotesNames = ref.watch(olfativeNotesProvider);
    final metadataAsync = ref.watch(olfativeNotesMetadataProvider);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          'GESTÃO DE NOTAS',
          style: TextStyle(fontSize: 12, letterSpacing: 2, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              onChanged: (val) => setState(() => _searchQuery = val.toLowerCase()),
              decoration: InputDecoration(
                hintText: 'BUSCAR NOTA...',
                hintStyle: const TextStyle(fontSize: 10, letterSpacing: 1.2),
                prefixIcon: const Icon(Icons.search, size: 18),
                filled: true,
                fillColor: Colors.grey[50],
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: Colors.grey[100]!),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: Colors.grey[100]!),
                ),
              ),
            ),
          ),
          Expanded(
            child: metadataAsync.when(
              data: (metadataList) {
                final filteredNotes = allNotesNames.where((note) => note.toLowerCase().contains(_searchQuery)).toList();

                if (filteredNotes.isEmpty) {
                  return const Center(child: Text('Nenhuma nota encontrada.'));
                }

                return ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: filteredNotes.length,
                  separatorBuilder: (context, index) => const Divider(height: 32),
                  itemBuilder: (context, index) {
                    final noteName = filteredNotes[index];
                    final metadata = metadataList.cast<OlfativeNote?>().firstWhere(
                      (m) => m?.name == noteName,
                      orElse: () => null,
                    );

                    return _buildNoteItem(context, noteName, metadata);
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator(color: Colors.black)),
              error: (err, _) => Center(child: Text('Erro ao carregar metadados: $err')),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNoteItem(BuildContext context, String noteName, OlfativeNote? metadata) {
    return Row(
      children: [
        // Image thumbnail
        Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            color: Colors.grey[100],
            borderRadius: BorderRadius.circular(4),
            image: metadata != null
                ? DecorationImage(
                    image: NetworkImage(metadata.imageUrl),
                    fit: BoxFit.cover,
                  )
                : null,
          ),
          child: metadata == null
              ? const Icon(Icons.image_not_supported_outlined, color: Colors.black12, size: 20)
              : null,
        ),
        const SizedBox(width: 16),
        // Info
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                noteName.toUpperCase(),
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, letterSpacing: 1),
              ),
              const SizedBox(height: 4),
              Text(
                metadata != null ? 'Com foto e descrição' : 'Sem metadados personalizados',
                style: TextStyle(
                  color: metadata != null ? const Color(0xFFD4AF37) : Colors.black38,
                  fontSize: 10,
                  fontWeight: metadata != null ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ],
          ),
        ),
        // Action
        IconButton(
          icon: const Icon(Icons.edit_outlined, size: 20),
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => NoteMetadataForm(
                noteName: noteName,
                initialMetadata: metadata,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
