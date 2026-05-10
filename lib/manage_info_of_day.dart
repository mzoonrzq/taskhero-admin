import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'add_info_of_day.dart';
import 'delete_info_of_day.dart';

class ManageInfo extends StatefulWidget {
  const ManageInfo({Key? key}) : super(key: key);

  @override
  State<ManageInfo> createState() =>
      _ManageInfoState();
}

class _ManageInfoState
    extends State<ManageInfo> {

  final supabase = Supabase.instance.client;

  List<dynamic> _informationList = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchInformation();
  }

  Future<void> fetchInformation() async {
    try {
      final response = await supabase
          .from('information')
          .select('information_id, information_text')
          .order('information_id');

      setState(() {
        _informationList = response;
        _isLoading = false;
      });
    } catch (e) {
      print("Error fetching information: $e");
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: const Color(0xFF9EC3DA), // blue background
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [

              // 🔙 Back + Title
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),

              const SizedBox(height: 5),

              const Text(
                "Manage information of\nthe day",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 25),

              // 📋 TABLE CARD
              Container(
                height: 280,
                decoration: BoxDecoration(
                  color: const Color.fromARGB(255, 223, 223, 223),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Column(
                  children: [

                    // Header
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: const BoxDecoration(
                        border: Border(
                          bottom: BorderSide(color: Colors.black26),
                        ),
                      ),
                      child: Row(
                        children: const [
                          SizedBox(
                            width: 60,
                            child: Center(
                              child: Text(
                                "ID",
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                          VerticalDivider(
                            width: 1,
                            thickness: 1,
                          ),
                          Expanded(
                            child: Padding(
                              padding: EdgeInsets.only(left: 8),
                              child: Text(
                                "information",
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Rows
                    Expanded(
                      child: _isLoading
                          ? const Center(child: CircularProgressIndicator())
                          : _informationList.isEmpty
                              ? const Center(
                                  child: Text("No information available"),
                                )
                              : ListView.builder(
                                  itemCount: _informationList.length,
                                  itemBuilder: (context, index) {
                                    final item =
                                        _informationList[index];

                                    return Container(
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 10),
                                      decoration: const BoxDecoration(
                                        border: Border(
                                          bottom: BorderSide(
                                              color: Colors.black12),
                                        ),
                                      ),
                                      child: Row(
                                        children: [

                                          // ID column
                                          SizedBox(
                                            width: 60,
                                            child: Center(
                                              child: Text(
                                                item['information_id']
                                                    .toString(),
                                                style: const TextStyle(
                                                  fontSize: 14,
                                                  fontWeight:
                                                      FontWeight.w500,
                                                ),
                                              ),
                                            ),
                                          ),

                                          const VerticalDivider(
                                            width: 1,
                                            thickness: 1,
                                          ),

                                          // Info column
                                          Expanded(
                                            child: Padding(
                                              padding:
                                                  const EdgeInsets.only(
                                                      left: 8),
                                              child: Text(
                                                item[
                                                        'information_text'] ??
                                                    '',
                                                style: const TextStyle(
                                                  fontSize: 14,
                                                ),
                                                maxLines: 1,
                                                overflow:
                                                    TextOverflow.ellipsis,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 35),

              // BUTTONS
              Row(
                mainAxisAlignment:
                    MainAxisAlignment.spaceEvenly,
                children: [

GestureDetector(
  onTap: () async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            const AddInfo(),
      ),
    );

    if (result == true) {
      fetchInformation(); // refresh table after coming back
    }
  },
  child: Container(
    height: 55,
    width: 90,
    decoration: BoxDecoration(
      color: const Color(0xFFF6C445),
      borderRadius: BorderRadius.circular(15),
    ),
    child: const Icon(
      Icons.add_circle_outline,
      color: Colors.black,
      size: 30,
    ),
  ),
),

                  // Delete Button
              GestureDetector(
  onTap: () async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            const DeleteInfo(),
      ),
    );

    // Refresh when coming back
    fetchInformation();
  },
  child: Container(
    height: 55,
    width: 90,
    decoration: BoxDecoration(
      color: const Color(0xFFF6C445),
      borderRadius: BorderRadius.circular(15),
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
            ],
          ),
        ),
      ),
    );
  }
}