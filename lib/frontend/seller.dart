import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class Seller extends StatefulWidget {
  const Seller({super.key});

  @override
  State<Seller> createState() => _SellerState();
}

class _SellerState extends State<Seller> {
  List<Map<String, dynamic>> items = [];

  @override
  void initState() {
    super.initState();
    fetchItems();
  }

  Future<void> fetchItems() async {
    try {
      final uri = Uri.parse('http://localhost:8000/upload'); // Correct URL here
      final response = await http.get(uri);

      if (response.statusCode == 200) {
        List<dynamic> fetch = jsonDecode(response.body);

        setState(() {
          // Convert each element to Map<String, dynamic>
          items = fetch.map<Map<String, dynamic>>((item) => Map<String, dynamic>.from(item)).toList();
        });
      } else {
        print('Failed to fetch items: ${response.statusCode}');
      }
    } catch (err) {
      print('Error fetching items: $err');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: items.isEmpty
          ? Center(child: CircularProgressIndicator())
          : GridView.builder(
              itemCount: items.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
              ),
              padding: EdgeInsets.all(10),
              itemBuilder: (context, index) {
                final item = items[index];
                final imageUrl = 'http://localhost:8000/images/${item['image']}'; // Make sure backend serves static files

                return GridTile(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Image.network(
                          imageUrl,
                          fit: BoxFit.cover,
                          width: double.infinity,
                          errorBuilder: (_, __, ___) => Icon(Icons.broken_image),
                        ),
                      ),
                      SizedBox(height: 5),
                      Text(
                        item['description'] ?? '',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text('Brand: ${item['brand'] ?? ''}'),
                      Text('\$${item['price'] ?? ''}'),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
