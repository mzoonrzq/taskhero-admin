import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class DeleteInfo extends StatefulWidget {
  const DeleteInfo({Key? key}) : super(key: key);

  @override
  State<DeleteInfo> createState() =>
      _DeleteInfoState();
}

class _DeleteInfoState
    extends State<DeleteInfo> {

  final supabase = Supabase.instance.client;
  final TextEditingController _searchController =
      TextEditingController();

  Map<String, dynamic>? _information;
  bool _isLoading = false;

  Future<void> searchById() async {
    if (_searchController.text.isEmpty) return;

    setState(() => _isLoading = true);

    try {
      final response = await supabase
          .from('information')
          .select()
          .eq('information_id',
              int.parse(_searchController.text))
          .single();

      setState(() {
        _information = response;
      });
    } catch (e) {
      print("Search error: $e");
      setState(() {
        _information = null;
      });
    }

    setState(() => _isLoading = false);
  }

  Future<void> deleteInformation() async {
    if (_information == null) return;

    try {
      final imageUrl = _information!['information_image'];

      // STEP 1: Delete image from bucket if exists
      if (imageUrl != null) {
        final fileName = imageUrl.split('/').last;

        await supabase.storage
            .from('information-images')
            .remove([fileName]);
      }

      // STEP 2: Delete row from database
      await supabase
          .from('information')
          .delete()
          .eq('information_id',
              _information!['information_id']);

      setState(() {
        _information = null;
        _searchController.clear();
      });

      showSuccessDialog();

    } catch (e) {
      print("Delete error: $e");
    }
  }

  void showConfirmationDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Confirm Deletion"),
        content: const Text(
            "Are you sure you want to delete this information?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFF6C445),
            ),
            onPressed: () {
              Navigator.pop(context);
              deleteInformation();
            },
            child: const Text(
              "Delete",
              style: TextStyle(color: Colors.black),
            ),
          ),
        ],
      ),
    );
  }

  void showSuccessDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        content: const Text(
            "Information was deleted successfully"),
        actions: [
          TextButton(
            onPressed: () =>
                Navigator.pop(context),
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF9EC3DA),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [

              // 🔙 Back
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back),
                    onPressed: () =>
                        Navigator.pop(context),
                  ),
                ],
              ),

              const Text(
                "Delete information of the day",
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 20),

              // Search Bar
              TextField(
                controller: _searchController,
                keyboardType:
                    TextInputType.number,
                onSubmitted: (_) => searchById(),
                decoration: InputDecoration(
                  hintText: "Search by ID",
                  prefixIcon:
                      const Icon(Icons.search),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius:
                        BorderRadius.circular(10),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Table
              Container(
                height: 200,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius:
                      BorderRadius.circular(12),
                ),
                child: _information == null
                    ? const Center(
                        child: Text("No information"))
                    : Column(
                        children: [
                          Container(
                            padding:
                                const EdgeInsets.all(8),
                            child: Row(
                              children: const [
                                SizedBox(
                                  width: 60,
                                  child: Text("ID",
                                      style: TextStyle(
                                          fontWeight:
                                              FontWeight
                                                  .bold)),
                                ),
                                Expanded(
                                  child: Text(
                                      "Information",
                                      style: TextStyle(
                                          fontWeight:
                                              FontWeight
                                                  .bold)),
                                ),
                              ],
                            ),
                          ),
                          const Divider(),
                          Padding(
                            padding:
                                const EdgeInsets.all(8),
                            child: Row(
                              children: [
                                SizedBox(
                                  width: 60,
                                  child: Text(
                                      _information![
                                              'information_id']
                                          .toString()),
                                ),
                                Expanded(
                                  child: Text(
                                      _information![
                                              'information_text']),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
              ),

              const Spacer(),

              // Delete Button
              GestureDetector(
                onTap: _information == null
                    ? null
                    : showConfirmationDialog,
                child: Container(
                  height: 60,
                  width: 120,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF6C445),
                    borderRadius:
                        BorderRadius.circular(15),
                  ),
                  child: const Icon(
                    Icons.delete_outline,
                    color: Colors.black,
                    size: 30,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}