import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

class Retailer extends StatefulWidget {
  const Retailer({super.key});

  @override
  State<Retailer> createState() => _RetailerState();
}

class _RetailerState extends State<Retailer> {
  TextEditingController description = TextEditingController();
  TextEditingController price = TextEditingController();
  TextEditingController brand = TextEditingController();
  XFile? file;
  Uint8List? imagebytes;

  void pickimagefun() async {
    final ImagePicker picker = ImagePicker();
    final XFile? picked = await picker.pickImage(source: ImageSource.gallery);

    if (picked != null) {
      final Uint8List bytes = await picked.readAsBytes(); // <-- Await here
      setState(() {
        imagebytes = bytes;
        file = picked;
      });
    }
  }

  void senddata() async {
    try {
      final result = http.MultipartFile.fromBytes(
        'image',
        imagebytes as List<int>,
        filename: file!.name,
        contentType: MediaType("image", 'jpeg'),
      );
      final uri = Uri.parse('http://localhost:8000/upload');
      final request = http.MultipartRequest("POST", uri);
      request.files.add(result);
      request.fields['description'] = description.text;
      request.fields['price'] = price.text;
      request.fields['brand'] = brand.text;

      final response = await request.send();

      if (response.statusCode == 200) {
        print("Upload successful");
      } else {
        print("Not uploading");
      }
    } catch (err) {}
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: EdgeInsets.all(10),
        child: Column(
          children: [
            imagebytes != null ? Image.memory(imagebytes!) : Text(""),
            ElevatedButton(
              onPressed: () {
                pickimagefun();
              },
              child: Text("Pick Image"),
            ),
            SizedBox(height: 10),
            showtextfield(
              description,
              TextInputType.text,
              "Enter the description",
              5,
              BouncingScrollPhysics(),
            ),
            showtextfield(price, TextInputType.number, "Enter the price"),
            showtextfield(brand, TextInputType.text, "Enter the brand name"),
            ElevatedButton(
              onPressed: () {
                senddata();
              },
              child: Text("Upload"),
            ),
          ],
        ),
      ),
    );
  }

  Widget showtextfield(
    TextEditingController controller,
    TextInputType type,
    String text, [
    int? lines,
    ScrollPhysics? type2,
  ]) {
    return TextField(
      controller: controller,
      keyboardType: type,
      scrollPhysics: type2,
      maxLines: lines,
      decoration: InputDecoration(
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        labelText: text,
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.blue),
        ),
      ),
    );
  }
}
