import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/family_member.dart';
import '../../providers/documents_provider.dart';
import '../../providers/members_provider.dart';
import '../../widgets/add_document_sheet.dart';
import 'document_viewer_screen.dart';

class MemberDetailScreen extends ConsumerWidget {
  final FamilyMember member;
  const MemberDetailScreen({super.key, required this.member});

  void _openAddDocumentSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => AddDocumentSheet(member: member),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final docsAsync = ref.watch(memberDocumentsProvider(member.id));

    return Scaffold(
      appBar: AppBar(
        title: Text(
          member.name,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: docsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Error: $err')),
        data: (docs) {
          if (docs.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.folder_open_outlined,
                      size: 64, color: Colors.grey.shade400),
                  const SizedBox(height: 12),
                  Text(
                    'No data saved for ${member.name}',
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 16),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Tap "Add Data" to save Photos, PDFs, or Notes',
                    style: TextStyle(color: Colors.grey.shade500, fontSize: 13),
                  ),
                ],
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: docs.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final doc = docs[index];
              final isPdf = doc.fileType == 'pdf';
              final isImage = doc.fileType == 'image';

              return Card(
                child: ListTile(
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  leading: CircleAvatar(
                    backgroundColor: isPdf
                        ? Colors.red.shade50
                        : isImage
                            ? Colors.blue.shade50
                            : Colors.amber.shade50,
                    child: Icon(
                      isPdf
                          ? Icons.picture_as_pdf
                          : isImage
                              ? Icons.image
                              : Icons.description,
                      color: isPdf
                          ? Colors.red
                          : isImage
                              ? Colors.blue
                              : Colors.amber.shade800,
                    ),
                  ),
                  title: Text(
                    doc.title,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: doc.textData != null
                      ? Text(doc.textData!,
                          maxLines: 2, overflow: TextOverflow.ellipsis)
                      : Text(doc.fileType.toUpperCase()),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline, color: Colors.red),
                    onPressed: () async {
                      await ref
                          .read(vaultRepositoryProvider)
                          .deleteDocument(doc);
                      ref.invalidate(memberDocumentsProvider(member.id));
                    },
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => DocumentViewerScreen(document: doc),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openAddDocumentSheet(context),
        icon: const Icon(Icons.add_circle_outline),
        label: const Text('Add Data'),
      ),
    );
  }
}
