import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../logic/cubit/destinations_cubit.dart';

class DestinationFormScreen extends StatefulWidget {
  final Destination? destination;

  const DestinationFormScreen({super.key, this.destination});

  @override
  State<DestinationFormScreen> createState() => _DestinationFormScreenState();
}

class _DestinationFormScreenState extends State<DestinationFormScreen> {
  static const Color background = Color(0xFFFFF8F4);
  static const Color primary = Color(0xFFF8DB69);
  static const Color peach = Color(0xFFFFEFE3);
  static const Color dark = Color(0xFF302419);
  static const Color muted = Color(0xFF716453);

  final formKey = GlobalKey<FormState>();

  late TextEditingController nameController;
  late TextEditingController descriptionController;

  String selectedImage = '';

  bool categoriesExpanded = false;

  List<String> allCategories = [];
  bool loadingCategories = true;

  List<String> selectedCategories = [];

  bool get isEditing => widget.destination != null;

  @override
  void initState() {
    super.initState();
    _loadCategories();

    final destination = widget.destination;

    nameController = TextEditingController(text: destination?.name ?? '');

    descriptionController = TextEditingController(
      text: destination?.description ?? '',
    );

    selectedImage = destination?.image ?? selectedImage;

    selectedCategories = List.from(destination?.categories ?? []);
  }

  @override
  void dispose() {
    nameController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: background,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back, color: dark),
        ),
        title: Text(
          isEditing ? 'Edit Destination' : 'New Destination',
          style: const TextStyle(
            color: dark,
            fontWeight: FontWeight.w600,
            fontSize: 18,
          ),
        ),
      ),
      body: Form(
        key: formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 15, 20, 30),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: const [
                Text('Cover Showcase Photo *', style: TextStyle(fontSize: 13)),
                Text(
                  'Recommended 16:9',
                  style: TextStyle(color: Color(0xFF806600), fontSize: 11),
                ),
              ],
            ),

            const SizedBox(height: 10),

            GestureDetector(
              onTap: _showImagePicker,
              child: Container(
                height: 215,
                decoration: BoxDecoration(
                  color: peach,
                  borderRadius: BorderRadius.circular(35),
                ),
                clipBehavior: Clip.antiAlias,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (selectedImage.startsWith('http'))
                      Image.network(
                        selectedImage,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => const SizedBox(),
                      )
                    else
                      const SizedBox(),
                    Container(color: Colors.black.withOpacity(.27)),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const CircleAvatar(
                          radius: 32,
                          backgroundColor: primary,
                          child: Icon(
                            Icons.add_photo_alternate_outlined,
                            color: Color(0xFF806600),
                            size: 29,
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Tap to upload cover image',
                          style: TextStyle(
                            color: dark,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 5),
                        const Text(
                          'Choose an image from the Supabase library',
                          style: TextStyle(color: muted, fontSize: 12),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 25),

            _label('Destination Name *'),

            TextFormField(
              controller: nameController,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter destination name';
                }
                if (value.trim().length < 2) {
                  return 'Name must contain at least 2 characters';
                }
                return null;
              },
              decoration: _inputDecoration(
                'e.g., Luxor & Aswan Valley',
                Icons.location_on_outlined,
              ),
            ),

            const SizedBox(height: 22),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _label('Description *'),
                Text(
                  '${descriptionController.text.length}/500',
                  style: const TextStyle(color: muted, fontSize: 11),
                ),
              ],
            ),

            TextFormField(
              controller: descriptionController,
              maxLength: 500,
              maxLines: 5,
              onChanged: (_) => setState(() {}),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter a description';
                }
                if (value.trim().length < 10) {
                  return 'Description must be at least 10 characters';
                }
                return null;
              },
              decoration:
                  _inputDecoration(
                    'Describe highlights, historic temples, Nile cruises...',
                  ).copyWith(
                    counterText: '',
                    alignLabelWithHint: true,
                    contentPadding: const EdgeInsets.all(17),
                  ),
            ),

            const SizedBox(height: 20),

            Container(
              decoration: BoxDecoration(
                color: peach,
                borderRadius: BorderRadius.circular(25),
              ),
              child: Column(
                children: [
                  ListTile(
                    onTap: () {
                      setState(() {
                        categoriesExpanded = !categoriesExpanded;
                      });
                    },
                    leading: CircleAvatar(
                      backgroundColor: const Color(0xFFF1E1C5),
                      child: Text(
                        '${selectedCategories.length}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    title: const Text(
                      'LINKED CATEGORIES',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    subtitle: Text(
                      '${selectedCategories.length} categories selected',
                      style: const TextStyle(fontSize: 10),
                    ),
                    trailing: Icon(
                      categoriesExpanded
                          ? Icons.keyboard_arrow_up
                          : Icons.keyboard_arrow_down,
                    ),
                  ),

                  if (categoriesExpanded && loadingCategories)
                    const Padding(padding: EdgeInsets.all(12), child: Center(child: CircularProgressIndicator())),
                  if (categoriesExpanded && !loadingCategories && allCategories.isEmpty)
                    const Padding(padding: EdgeInsets.all(12), child: Text('No categories found in Supabase.')),
                  if (categoriesExpanded && allCategories.isNotEmpty)
                    ...allCategories.map((category) {
                      return CheckboxListTile(
                        dense: true,
                        activeColor: const Color(0xFF806600),
                        title: Text(
                          category,
                          style: const TextStyle(fontSize: 13),
                        ),
                        value: selectedCategories.contains(category),
                        onChanged: (checked) {
                          setState(() {
                            if (checked == true) {
                              selectedCategories.add(category);
                            } else {
                              selectedCategories.remove(category);
                            }
                          });
                        },
                      );
                    }),
                ],
              ),
            ),

            const SizedBox(height: 30),

            SizedBox(
              height: 57,
              child: ElevatedButton.icon(
                onPressed: _saveDestination,
                icon: const Icon(Icons.bookmark_add_outlined),
                label: Text(
                  isEditing ? 'Save Changes' : 'Save Destination',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  elevation: 3,
                  backgroundColor: primary,
                  foregroundColor: const Color(0xFF806600),
                  shape: const StadiumBorder(),
                ),
              ),
            ),

            const SizedBox(height: 10),

            SizedBox(
              height: 55,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  elevation: 0,
                  backgroundColor: const Color(0xFFF3E8D8),
                  foregroundColor: muted,
                  shape: const StadiumBorder(),
                ),
                child: const Text('Cancel & Discard'),
              ),
            ),

            if (isEditing) ...[
              const SizedBox(height: 20),
              TextButton.icon(
                onPressed: _deleteDestination,
                icon: const Icon(Icons.delete_outline),
                label: const Text('Delete Destination'),
                style: TextButton.styleFrom(
                  foregroundColor: Colors.red,
                  backgroundColor: const Color(0xFFFFEEEE),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _label(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: dark,
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint, [IconData? icon]) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(fontSize: 13, color: Color(0xFF91816C)),
      prefixIcon: icon == null ? null : Icon(icon, color: muted, size: 20),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(30),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(30),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(30),
        borderSide: const BorderSide(color: primary, width: 1.5),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 17, vertical: 17),
    );
  }

  Future<void> _loadCategories() async {
    try {
      final rows = await Supabase.instance.client.from('categories').select('id,name').order('name');
      if (!mounted) return;
      setState(() { allCategories = (rows as List).map((row) => row['name'].toString()).toList(); loadingCategories = false; });
    } catch (_) { if (mounted) setState(() => loadingCategories = false); }
  }

  void _showImagePicker() {
    showModalBottomSheet(
      context: context,
      backgroundColor: background,
      isScrollControlled: true,
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: SizedBox(
              height: MediaQuery.of(sheetContext).size.height * .62,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Choose Destination Image',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: FutureBuilder<List<Map<String, dynamic>>>(
                      future: Supabase.instance.client
                          .from('image_library')
                          .select('id,image_name,image_url')
                          .order('image_name'),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState == ConnectionState.waiting) {
                          return const Center(child: CircularProgressIndicator());
                        }
                        if (snapshot.hasError) {
                          return Center(
                            child: Text('Could not load images: ${snapshot.error}'),
                          );
                        }
                        final images = snapshot.data ?? [];
                        if (images.isEmpty) {
                          return const Center(child: Text('No images returned. Check image_library SELECT permissions (RLS).'));
                        }
                        return GridView.builder(
                          itemCount: images.length,
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                            childAspectRatio: 1.15,
                          ),
                          itemBuilder: (context, index) {
                            final image = images[index];
                            final url = (image['image_url'] ?? '').toString();
                            final name = (image['image_name'] ?? 'Destination image').toString();
                            return GestureDetector(
                              onTap: url.isEmpty ? null : () {
                                setState(() => selectedImage = url);
                                Navigator.pop(sheetContext);
                              },
                              child: Container(
                                decoration: BoxDecoration(
                                  color: peach,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: selectedImage == url ? const Color(0xFF806600) : Colors.transparent,
                                    width: 2,
                                  ),
                                ),
                                clipBehavior: Clip.antiAlias,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  children: [
                                    Expanded(
                                      child: Image.network(
                                        url,
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, __, ___) => const Center(
                                          child: Icon(Icons.broken_image_outlined),
                                        ),
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.all(8),
                                      child: Text(
                                        name,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(fontSize: 11, color: dark),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _saveDestination() async {
    if (!formKey.currentState!.validate()) return;

    final cubit = context.read<DestinationsCubit>();

    if (selectedImage.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please choose a destination image')),
      );
      return;
    }

    final destination = Destination(
      id: widget.destination?.id ?? '',
      name: nameController.text.trim(),
      description: descriptionController.text.trim(),
      image: selectedImage,
      categories: List.from(selectedCategories),
    );

    try {
      if (isEditing) {
        await cubit.updateDestination(destination);
      } else {
        await cubit.addDestination(destination);
      }
      if (mounted) Navigator.pop(context);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not save destination: $error')),
        );
      }
    }
  }

  Future<void> _deleteDestination() async {
    final id = widget.destination!.id;

    try {
      await context.read<DestinationsCubit>().deleteDestination(id);
      if (mounted) {
        Navigator.pop(context);
        Navigator.pop(context);
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not delete destination: $error')),
        );
      }
    }
  }
}
