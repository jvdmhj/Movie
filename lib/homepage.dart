import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:limo/detailspage.dart';
import 'items.dart';
import 'package:limo/Theme/fonts.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // create controller
  final TextEditingController controller = TextEditingController();
  //picture's list
  late Future<List<Picture>> futurePictures;
// unfocus searchbox
  final FocusNode focusnode=FocusNode();
//fetch picture function
  Future<List<Picture>> fetchPicture() async {
    final response = await http.get(Uri.parse('http://10.0.2.2/limo/get_movies.php'));
    if (response.statusCode == 200) {
      final jsonData = json.decode(response.body);
      if (jsonData is List) {
        return jsonData.map((e) => Picture.fromJson(e)).toList();
      } else {
        throw Exception('Invalid response format');
      }
    } else {
      throw Exception('Failed to load movies');
    }
  }

  @override
  void initState() {
    super.initState();
    futurePictures = fetchPicture();
  }

  @override
  void dispose() {
    controller.dispose();
    focusnode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Star',
          style: TextStyle(color: Color(0xFFffd60a)),
        ),
        backgroundColor: const Color(0xFF01161e),
      ),
      body: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: () {
          FocusScope.of(context).unfocus();
        },
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                  padding:EdgeInsets.symmetric(vertical: 10),
                  child: GestureDetector(
                    onTap: () => FocusScope.of(context).unfocus(),
                    child: TextField(
                      controller: controller,
                      cursorColor: Color(0xFFffffff),
                      style: Fonts.secnormal,
                      decoration: InputDecoration(
                        focusedBorder:  OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(width: 2, color: Color(0xFF778da9)),
                        ),
                        enabledBorder:OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(width: 2, color: Color(0xFF778da9)),
                        ),
                        suffixIcon: IconButton(onPressed: () {}, icon: const Icon(Icons.search)),
                        hintText: 'Search',
                        hintStyle: TextStyle(color: Colors.grey[500]),
                      ),
                    ),
                  )
              ),
              const SizedBox(height: 25),
              Text('New Series', style: Fonts.normal),
              const SizedBox(height: 10),
              FutureBuilder<List<Picture>>(
                future: futurePictures,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  } else if (snapshot.hasError) {
                    return Center(
                      child: Text('Error: ${snapshot.error}', style: Fonts.normal),
                    );
                  } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return const Center(child: Text('No data found.'));
                  }

                  final pictures = snapshot.data!;
                  return  ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: pictures.length,
                      itemBuilder: (context, index) {
                        final pic = pictures[index];
                        return InkWell(
                          onTap: () {
                            Navigator.push(context, MaterialPageRoute(
                              builder: (context)=>DetailsPage(
                                name: pic.name,image:pic.image ,
                                description:pic.description,
                                url: pic.video,),));
                          },
                          child: Card(
                            margin: const EdgeInsets.symmetric(vertical: 8),
                            child: ListTile(
                              leading: SizedBox(
                                height: 80,
                                width: 80,
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Image.network(
                                    pic.image.replaceAll('localhost', '192.168.1.5'),
                                    fit: BoxFit.fitHeight,
                                    errorBuilder: (context, error, stackTrace) =>
                                    const Icon(Icons.broken_image),
                                  ),
                                ),
                              ),
                              title: Text(pic.name, style: Fonts.normal),

                            ),
                          ),
                        );
                      },
                  );
                },
              ),
            ],
          ),
        ),
      )
    );
  }
}
