import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../providers/person_provider.dart';
import '../models/person_model.dart';
import 'add_person_screen.dart';

class AdminPanelScreen extends StatefulWidget {
  const AdminPanelScreen({super.key});

  @override
  _AdminPanelScreenState createState() => _AdminPanelScreenState();
}

class _AdminPanelScreenState extends State<AdminPanelScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PersonProvider>().loadAllPersons();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _showPersonDetails(Person person) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(person.name),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (person.imageUrl != null)
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  image: DecorationImage(
                    image: NetworkImage(person.imageUrl!),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            const SizedBox(height: 16),
            Text('ID: ${person.personId}'),
            Text('List: ${person.listType.toUpperCase()}'),
            Text('Added: ${person.createdAt.toString().split(' ')[0]}'),
            Text('Status: ${person.isActive ? 'Active' : 'Inactive'}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showImageDialog(Person person) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppBar(
              title: Text(person.name),
              backgroundColor: Colors.transparent,
              elevation: 0,
              actions: [
                IconButton(
                  icon: const Icon(Icons.edit),
                  onPressed: () => _changePersonImage(person),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  Container(
                    width: 250,
                    height: 250,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      color: Colors.grey[200],
                    ),
                    child: person.imageUrl != null
                        ? ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Image.network(
                        person.imageUrl!,
                        width: 250,
                        height: 250,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Icon(
                            Icons.person,
                            size: 80,
                            color: Colors.grey[600],
                          );
                        },
                      ),
                    )
                        : Icon(
                      Icons.person,
                      size: 80,
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    person.name,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'ID: ${person.personId}',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: () => _changePersonImage(person),
                    icon: const Icon(Icons.camera_alt),
                    label: const Text('Change Photo'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showEditDialog(Person person) {
    final nameController = TextEditingController(text: person.name);
    String selectedListType = person.listType;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Person'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (person.imageUrl != null)
              Container(
                width: 80,
                height: 80,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(40),
                  image: DecorationImage(
                    image: NetworkImage(person.imageUrl!),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'Full Name',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: selectedListType,
              decoration: const InputDecoration(
                labelText: 'List Type',
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(
                  value: 'white',
                  child: Row(
                    children: [
                      Icon(Icons.verified_user, color: Colors.green),
                      SizedBox(width: 8),
                      Text('White List'),
                    ],
                  ),
                ),
                DropdownMenuItem(
                  value: 'black',
                  child: Row(
                    children: [
                      Icon(Icons.block, color: Colors.red),
                      SizedBox(width: 8),
                      Text('Black List'),
                    ],
                  ),
                ),
                DropdownMenuItem(
                  value: 'old',
                  child: Row(
                    children: [
                      Icon(Icons.history, color: Colors.orange),
                      SizedBox(width: 8),
                      Text('Old List'),
                    ],
                  ),
                ),
              ],
              onChanged: (value) {
                selectedListType = value!;
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              _updatePerson(person, nameController.text, selectedListType);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _updatePerson(Person person, String newName, String newListType) async {
    try {
      final updatedPerson = person.copyWith(
        name: newName,
        listType: newListType,
      );
      await context.read<PersonProvider>().updatePerson(updatedPerson);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('$newName updated successfully'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error updating person: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _showMoveDialog(Person person) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Move Person'),
        content: const Text('Select destination list:'),
        actions: [
          TextButton(
            onPressed: () => _movePerson(person, 'white'),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.verified_user, color: Colors.green),
                SizedBox(width: 8),
                Text('White List'),
              ],
            ),
          ),
          TextButton(
            onPressed: () => _movePerson(person, 'black'),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.block, color: Colors.red),
                SizedBox(width: 8),
                Text('Black List'),
              ],
            ),
          ),
          TextButton(
            onPressed: () => _movePerson(person, 'old'),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.history, color: Colors.orange),
                SizedBox(width: 8),
                Text('Old List'),
              ],
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  void _movePerson(Person person, String newListType) {
    Navigator.of(context).pop();
    context.read<PersonProvider>().updatePersonListType(person, newListType);
  }

  void _showDeleteDialog(Person person) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Person'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (person.imageUrl != null)
              Container(
                width: 80,
                height: 80,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(40),
                  image: DecorationImage(
                    image: NetworkImage(person.imageUrl!),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            Text('Are you sure you want to delete ${person.name}?'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              _deletePerson(person);
            },
            child: const Text(
              'Delete',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  void _deletePerson(Person person) async {
    try {
      await context.read<PersonProvider>().deletePerson(person);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${person.name} deleted successfully'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error deleting person: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Widget _buildPersonList(List<Person> persons) {
    if (persons.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.people_outline, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              'No persons found',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => context.read<PersonProvider>().loadAllPersons(),
      child: ListView.builder(
        itemCount: persons.length,
        itemBuilder: (context, index) {
          final person = persons[index];
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: ListTile(
              leading: GestureDetector(
                onTap: () => _showImageDialog(person),
                child: CircleAvatar(
                  backgroundColor: _getListColor(person.listType),
                  backgroundImage: person.imageUrl != null
                      ? NetworkImage(person.imageUrl!)
                      : null,
                  child: person.imageUrl == null
                      ? Icon(
                    Icons.person,
                    color: Colors.white,
                  )
                      : null,
                ),
              ),
              title: Text(
                person.name,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('ID: ${person.personId}'),
                  Text(
                    '${person.listType.toUpperCase()} LIST',
                    style: TextStyle(
                      color: _getListColor(person.listType),
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              trailing: PopupMenuButton<String>(
                onSelected: (value) {
                  switch (value) {
                    case 'details':
                      _showPersonDetails(person);
                      break;
                    case 'edit':
                      _showEditDialog(person);
                      break;
                    case 'image':
                      _showImageDialog(person);
                      break;
                    case 'move':
                      _showMoveDialog(person);
                      break;
                    case 'delete':
                      _showDeleteDialog(person);
                      break;
                  }
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'details',
                    child: ListTile(
                      leading: Icon(Icons.info),
                      title: Text('Details'),
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'edit',
                    child: ListTile(
                      leading: Icon(Icons.edit),
                      title: Text('Edit Info'),
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'image',
                    child: ListTile(
                      leading: Icon(Icons.photo),
                      title: Text('View Photo'),
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'move',
                    child: ListTile(
                      leading: Icon(Icons.move_to_inbox),
                      title: Text('Move to...'),
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'delete',
                    child: ListTile(
                      leading: Icon(Icons.delete, color: Colors.red),
                      title: Text('Delete'),
                    ),
                  ),
                ],
              ),
              onTap: () => _showPersonDetails(person),
            ),
          );
        },
      ),
    );
  }

  Color _getListColor(String listType) {
    switch (listType) {
      case 'white':
        return Colors.green;
      case 'black':
        return Colors.red;
      case 'old':
        return Colors.orange;
      default:
        return Colors.blue;
    }
  }

  @override
  Widget build(BuildContext context) {
    final personProvider = context.watch<PersonProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Panel'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => personProvider.loadAllPersons(),
            tooltip: 'Refresh',
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(
              icon: Icon(Icons.verified_user),
              text: 'White List',
            ),
            Tab(
              icon: Icon(Icons.block),
              text: 'Black List',
            ),
            Tab(
              icon: Icon(Icons.history),
              text: 'Old List',
            ),
          ],
        ),
      ),
      body: personProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : personProvider.error != null
          ? Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text(
              'Error: ${personProvider.error}',
              style: const TextStyle(fontSize: 16, color: Colors.red),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => personProvider.loadAllPersons(),
              child: const Text('Retry'),
            ),
          ],
        ),
      )
          : TabBarView(
        controller: _tabController,
        children: [
          _buildPersonList(personProvider.whiteList),
          _buildPersonList(personProvider.blackList),
          _buildPersonList(personProvider.oldList),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (context) => const AddPersonScreen()),
          );
        },
        backgroundColor: Colors.blue,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }


  Future<void> _changePersonImage(Person person) async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.camera,
        preferredCameraDevice: CameraDevice.front,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 80,
      );

      if (image != null) {
        Navigator.of(context).pop(); // Закрываем диалог просмотра фото

        // Показываем индикатор загрузки
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => const AlertDialog(
            content: Row(
              children: [
                CircularProgressIndicator(),
                SizedBox(width: 16),
                Text('Updating photo...'),
              ],
            ),
          ),
        );

        try {
          await context.read<PersonProvider>().updatePersonImage(person, File(image.path));

          Navigator.of(context).pop(); // Закрываем индикатор загрузки

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Photo updated successfully!'),
              backgroundColor: Colors.green,
            ),
          );
        } catch (e) {
          Navigator.of(context).pop(); // Закрываем индикатор загрузки
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error updating photo: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error picking image: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }




}