import 'package:flutter/material.dart';
import 'package:flutter_first_project/add_friend_screen.dart';
import 'package:flutter_first_project/constants.dart';
import 'package:flutter_first_project/modal/friend_modal.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<FriendModal> friendList = [];
  Box<FriendModal>? box;

  @override
  void initState() {
    super.initState();
    box = Hive.box<FriendModal>(Constants().friendbox);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.green,
        title: const Text('Home Screen'),
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) =>
                  const AddFriendScreen(friendModal: null, index: null),
            ),
          );
        },
        backgroundColor: Colors.green,
        child: const Icon(Icons.add),
      ),
      body: ValueListenableBuilder(
        valueListenable: box!.listenable(),
        builder: (context, _, __) {
          friendList = box!.values.toList().cast<FriendModal>();
          return ListView.builder(
            itemCount: friendList.length,
            itemBuilder: (context, index) {
              final friend = friendList[index];
              return GestureDetector(
                onTap: () => _showFriendDialog(context, friend),
                child: Padding(
                  padding: const EdgeInsets.all(5.0),
                  child: Card(
                    elevation: 5,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: ListTile(
                      leading: CircleAvatar(
                        radius: 25,
                        backgroundImage: friend.image == null
                            ? AssetImage(Constants().logo)
                            : MemoryImage(friend.image!) as ImageProvider,
                      ),
                      title: Text(friend.name ?? 'Unknown'),
                      subtitle: Text(friend.mobile ?? ''),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            onPressed: () {
                              _callFriend(friend.mobile ?? '');
                            },
                            icon: const Icon(Icons.phone, color: Colors.blue),
                          ),
                          IconButton(
                            onPressed: () {
                              _confirmDelete(index);
                            },
                            icon: const Icon(Icons.delete, color: Colors.red),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  // Friend Info Dialog
  void _showFriendDialog(BuildContext context, FriendModal friend) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          title: const Text(
            'Friend Information',
            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.green),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (friend.image != null)
                Center(
                  child: CircleAvatar(
                    radius: 40,
                    backgroundImage: MemoryImage(friend.image!),
                  ),
                ),
              const SizedBox(height: 10),
              Text("👤 Name: ${friend.name ?? '_'}"),
              Text("👨‍👦 Father: ${friend.father ?? '_'}"),
              Text("📞 Mobile: ${friend.mobile ?? '_'}"),
              Text("🏠 Address: ${friend.address ?? '_'}"),
              Text("📝 Description: ${friend.discription ?? '_'}"),
            ],
          ),
          actions: [
            TextButton(
              child: const Text('Close', style: TextStyle(color: Colors.green)),
              onPressed: () => Navigator.pop(context),
            ),
          ],
        );
      },
    );
  }

  // Call friend
  Future<void> _callFriend(String number) async {
    try {
      final url = Uri.parse('tel:$number');
      if (!await launchUrl(url)) {
        throw Exception('Could not launch dialer');
      }
    } catch (e) {
      debugPrint('Error calling friend: $e');
    }
  }

  // Confirm delete dialog
  void _confirmDelete(int index) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Friend'),
        content: const Text('Are you sure you want to delete this friend?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('No'),
          ),
          TextButton(
            onPressed: () {
              _deleteFriend(index);
              Navigator.pop(context);
            },
            child: const Text('Yes', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  // Delete friend
  Future<void> _deleteFriend(int index) async {
    try {
      await box?.deleteAt(index);
    } catch (e) {
      debugPrint('Error deleting friend: $e');
    }
  }
}
