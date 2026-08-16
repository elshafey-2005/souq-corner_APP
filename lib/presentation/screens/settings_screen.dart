import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../data/models/category.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  Category? _defaultCategory;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final catString = prefs.getString('default_category');
    if (catString != null) {
      setState(() {
        _defaultCategory = Category.fromString(catString);
      });
    }
  }

  Future<void> _saveSettings(Category? category) async {
    final prefs = await SharedPreferences.getInstance();
    if (category == null) {
      await prefs.remove('default_category');
    } else {
      await prefs.setString('default_category', category.label);
    }
    setState(() => _defaultCategory = category);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Settings saved!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const ListTile(
            title: Text('Preferences', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          ),
          ListTile(
            title: const Text('Default Category'),
            subtitle: Text(_defaultCategory?.label ?? 'None'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              showDialog(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Select Default Category'),
                  content: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ListTile(
                          title: const Text('None'),
                          onTap: () {
                            _saveSettings(null);
                            Navigator.pop(ctx);
                          },
                        ),
                        ...Category.values.map((cat) => ListTile(
                              title: Text(cat.label),
                              onTap: () {
                                _saveSettings(cat);
                                Navigator.pop(ctx);
                              },
                            )),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
          const Divider(),
          const ListTile(
            title: Text('App Version'),
            subtitle: Text('1.0.0'),
          ),
        ],
      ),
    );
  }
}
