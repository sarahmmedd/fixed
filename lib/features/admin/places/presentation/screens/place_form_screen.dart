import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../logic/cubit/places_cubit.dart';

class PlaceFormScreen extends StatefulWidget {
  final String destinationId;
  final Place? place;

  const PlaceFormScreen({super.key, required this.destinationId, this.place});

  @override
  State<PlaceFormScreen> createState() => _PlaceFormScreenState();
}

class _PlaceFormScreenState extends State<PlaceFormScreen> {
  static const Color background = Color(0xFFFFF8F4);
  static const Color primary = Color(0xFFF8DB69);
  static const Color peach = Color(0xFFFFEFE3);
  static const Color dark = Color(0xFF302419);
  static const Color muted = Color(0xFF716453);

  final formKey = GlobalKey<FormState>();

  late TextEditingController nameController;
  late TextEditingController descriptionController;
  late TextEditingController priceController;

  String selectedImage = '';
  String selectedCategory = '';
  String selectedCategoryId = '';
  List<Map<String, String>> destinationCategories = [];
  bool loadingCategories = true;

  bool freeEntry = false;

  bool get isEditing => widget.place != null;


  @override
  void initState() {
    super.initState();
    _loadDestinationCategories();

    final place = widget.place;

    nameController = TextEditingController(text: place?.name ?? '');

    descriptionController = TextEditingController(
      text: place?.description ?? '',
    );

    priceController = TextEditingController(
      text: place == null || place.freeEntry
          ? ''
          : place.price.toStringAsFixed(0),
    );

    if (place != null) {
      selectedImage = place.image;
      selectedCategory = place.category;
      selectedCategoryId = place.categoryId;
      freeEntry = place.freeEntry;
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    descriptionController.dispose();
    priceController.dispose();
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
          isEditing ? 'Edit Place' : 'New Place',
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
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 30),
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: peach,
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Row(
                children: [
                  CircleAvatar(
                    backgroundColor: Color(0xFFF8DB69),
                    child: Icon(Icons.location_city, color: Color(0xFF806600)),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Destination Hub',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: dark,
                      ),
                    ),
                  ),
                  Icon(Icons.swap_horiz),
                ],
              ),
            ),

            const SizedBox(height: 25),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: const [
                Text(
                  'Place Imagery *',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                ),
                Text(
                  'Aspect 16:9',
                  style: TextStyle(color: muted, fontSize: 11),
                ),
              ],
            ),

            const SizedBox(height: 12),

            GestureDetector(
              onTap: _chooseImage,
              child: Container(
                height: 190,
                decoration: BoxDecoration(
                  color: peach,
                  borderRadius: BorderRadius.circular(30),
                ),
                clipBehavior: Clip.antiAlias,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (selectedImage.startsWith('http')) Image.network(selectedImage, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const SizedBox()) else const SizedBox(),
                    Container(color: Colors.black.withOpacity(.25)),
                    const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircleAvatar(
                          radius: 25,
                          backgroundColor: primary,
                          child: Icon(
                            Icons.add_photo_alternate_outlined,
                            color: Color(0xFF806600),
                          ),
                        ),
                        SizedBox(height: 10),
                        Text(
                          'Upload Cover Hero Photo',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 5),
                        Text(
                          'Tap to choose an available image',
                          style: TextStyle(color: Colors.white, fontSize: 11),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 28),

            const Text(
              'General Information',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: dark,
              ),
            ),

            const SizedBox(height: 18),

            _label('Place / Landmark Name *'),

            TextFormField(
              controller: nameController,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Place name is required';
                }
                if (value.trim().length < 2) {
                  return 'Enter a valid place name';
                }
                return null;
              },
              decoration: _decoration('e.g. Sultan Hassan Mosque & Madrasa'),
            ),

            const SizedBox(height: 18),

            _label('Category *'),

            DropdownButtonFormField<String>(
              value: selectedCategoryId.isEmpty ? null : selectedCategoryId,
              decoration: _decoration('Select category'),
              items: destinationCategories.map((category) => DropdownMenuItem<String>(value: category['id'], child: Text(category['name'] ?? '', style: const TextStyle(fontSize: 13)))).toList(),
              hint: Text(loadingCategories ? 'Loading categories…' : 'Select category'),
              onChanged: (value) {
                if (value != null) {
                  final selected = destinationCategories.firstWhere((item) => item['id'] == value);
                  setState(() { selectedCategoryId = value; selectedCategory = selected['name'] ?? ''; });
                }
              },
            ),

            const SizedBox(height: 18),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _label('Curated Description & Tips'),
                Text(
                  '${descriptionController.text.length}/600',
                  style: const TextStyle(fontSize: 10, color: muted),
                ),
              ],
            ),

            TextFormField(
              controller: descriptionController,
              maxLength: 600,
              maxLines: 4,
              onChanged: (_) => setState(() {}),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Description is required';
                }
                if (value.trim().length < 10) {
                  return 'Description must be at least 10 characters';
                }
                return null;
              },
              decoration:
                  _decoration(
                    'Highlight architectural details, views, dress code, or tips...',
                  ).copyWith(
                    counterText: '',
                    alignLabelWithHint: true,
                    contentPadding: const EdgeInsets.all(16),
                  ),
            ),

            const SizedBox(height: 22),

            Container(
              padding: const EdgeInsets.all(17),
              decoration: BoxDecoration(color: peach, borderRadius: BorderRadius.circular(27)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  const Expanded(child: Text('Entry Ticket', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: dark))),
                  const Text('Free Entry', style: TextStyle(fontSize: 11)),
                  Checkbox(activeColor: const Color(0xFF806600), value: freeEntry, onChanged: (value) => setState(() { freeEntry = value ?? false; if (freeEntry) priceController.clear(); })),
                ]),
                const SizedBox(height: 12),
                TextFormField(
                  controller: priceController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  enabled: !freeEntry,
                  validator: (value) {
                    if (freeEntry) return null;
                    if (value == null || value.trim().isEmpty) return 'Enter ticket price or select Free Entry';
                    final price = double.tryParse(value);
                    if (price == null || price < 0) return 'Enter a valid price';
                    return null;
                  },
                  decoration: _decoration('180').copyWith(prefixText: 'EGP  '),
                ),
              ]),
            ),

            const SizedBox(height: 27),

            Row(
              children: [
                Expanded(
                  flex: 1,
                  child: SizedBox(
                    height: 55,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      style: ElevatedButton.styleFrom(
                        elevation: 0,
                        backgroundColor: const Color(0xFFF3E1CF),
                        foregroundColor: dark,
                        shape: const StadiumBorder(),
                      ),
                      child: const Text('Discard'),
                    ),
                  ),
                ),

                const SizedBox(width: 10),

                Expanded(
                  flex: 2,
                  child: SizedBox(
                    height: 55,
                    child: ElevatedButton.icon(
                      onPressed: _savePlace,
                      icon: const Icon(Icons.check_circle_outline),
                      label: Text(isEditing ? 'Save Changes' : 'Publish Place'),
                      style: ElevatedButton.styleFrom(
                        elevation: 2,
                        backgroundColor: primary,
                        foregroundColor: const Color(0xFF806600),
                        shape: const StadiumBorder(),
                      ),
                    ),
                  ),
                ),
              ],
            ),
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

  InputDecoration _decoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(fontSize: 12, color: Color(0xFF91816C)),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(22),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(22),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(22),
        borderSide: const BorderSide(color: primary, width: 1.5),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    );
  }

  Future<void> _loadDestinationCategories() async {
    try {
      // Read the category foreign keys for this destination, then load the
      // actual category rows. The link-row id is NOT the category id.
      final links = await Supabase.instance.client
          .from('destination_categories')
          .select('category_id')
          .eq('destination_id', widget.destinationId);
      final categoryIds = (links as List)
          .map((row) => row['category_id']?.toString())
          .whereType<String>()
          .where((id) => id.isNotEmpty)
          .toSet()
          .toList();

      final List<Map<String, String>> items;
      if (categoryIds.isEmpty) {
        items = [];
      } else {
        final categories = await Supabase.instance.client
            .from('categories')
            .select('id,name')
            .inFilter('id', categoryIds)
            .order('name');
        items = (categories as List).map((row) => <String, String>{
          'id': row['id'].toString(),
          'name': (row['name'] ?? 'Other').toString(),
        }).toList();
      }

      if (!mounted) return;
      setState(() {
        destinationCategories = items;
        loadingCategories = false;
        if (selectedCategoryId.isNotEmpty &&
            !items.any((item) => item['id'] == selectedCategoryId)) {
          selectedCategoryId = '';
          selectedCategory = '';
        }
        if (selectedCategoryId.isEmpty && items.isNotEmpty && !isEditing) {
          selectedCategoryId = items.first['id']!;
          selectedCategory = items.first['name']!;
        }
        if (selectedCategoryId.isNotEmpty) {
          final selected = items.where((item) => item['id'] == selectedCategoryId);
          if (selected.isNotEmpty) selectedCategory = selected.first['name']!;
        }
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => loadingCategories = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not load categories: $error')),
      );
    }
  }

  Future<void> _chooseImage() async {
    showModalBottomSheet(
      context: context, backgroundColor: background, isScrollControlled: true,
      builder: (sheetContext) => SafeArea(child: SizedBox(
        height: MediaQuery.of(sheetContext).size.height * .68,
        child: Padding(padding: const EdgeInsets.all(20), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Choose Place Image', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: dark)),
          const SizedBox(height: 16),
          Expanded(child: FutureBuilder<List<Map<String, dynamic>>>(
            future: Supabase.instance.client.from('image_library').select('id,image_name,image_url').order('image_name'),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
              if (snapshot.hasError) return Center(child: Text('Could not load image_library: ${snapshot.error}', textAlign: TextAlign.center));
              final images = snapshot.data ?? [];
              if (images.isEmpty) return const Center(child: Text('No images returned. Check image_library SELECT permissions (RLS).'));
              return GridView.builder(itemCount: images.length, gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 1.05), itemBuilder: (_, i) {
                final item = images[i]; final url = (item['image_url'] ?? '').toString();
                return GestureDetector(onTap: url.isEmpty ? null : () { setState(() => selectedImage = url); Navigator.pop(sheetContext); }, child: ClipRRect(borderRadius: BorderRadius.circular(15), child: Column(children: [
                  Expanded(child: Image.network(url, width: double.infinity, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const Center(child: Icon(Icons.broken_image_outlined)))),
                  Padding(padding: const EdgeInsets.all(6), child: Text((item['image_name'] ?? '').toString(), maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11, color: dark))),
                ])));
              });
            },
          )),
        ])),
      )),
    );
  }

  Future<void> _savePlace() async {
    if (!formKey.currentState!.validate()) return;

    final cubit = context.read<PlacesCubit>();

    final place = Place(
      id: widget.place?.id ?? cubit.generateId(),
      destinationId: widget.destinationId,
      name: nameController.text.trim(),
      description: descriptionController.text.trim(),
      image: selectedImage,
      category: selectedCategory,
      categoryId: selectedCategoryId,
      price: freeEntry ? 0 : double.parse(priceController.text.trim()),
    );

    if (selectedImage.isEmpty || selectedCategoryId.isEmpty) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Choose an image and category first.'))); return; }
    try {
      if (isEditing) { await cubit.updatePlace(place); } else { await cubit.addPlace(place); }
      if (mounted) Navigator.pop(context);
    } catch (error) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Could not save place: $error'))); }
  }
}
