import 'package:flutter/material.dart';
import 'package:limo/Theme/fonts.dart';
import 'package:limo/playvideo.dart';
import 'package:video_player/video_player.dart';
class DetailsPage extends StatefulWidget {
  final String name;
  final String image;
  final String description;
  final String url;
  const DetailsPage({super.key,required this.name,required this.image,required this.description,required this.url});

  @override
  State<DetailsPage> createState() => _DetailsPageState();
}

class _DetailsPageState extends State<DetailsPage> {
  late VideoPlayerController videocontroller;
  @override
  void initState() {
    super.initState();
    final url=widget.url.replaceFirst('localhost', '192.168.1.5').replaceAll("'", "");
    videocontroller=VideoPlayerController.networkUrl(Uri.parse(url))
    ..initialize().then((_) {
      setState(() {
        videocontroller.play();
      });
    }).catchError((error) {
      debugPrint('Video load error: $error');
    });
  }
  @override
  void dispose() {
    videocontroller.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.name,
        style: Fonts.large,
        ),
        backgroundColor: Color(0xFF000814),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
             SizedBox(
               height: 400,
               width: double.infinity,
               child:  Image.network(
                   widget.image.replaceAll('localhost', '192.168.1.5').replaceAll("'", ""),
                   fit: BoxFit.fill),
             ),
                Padding(
                    padding:EdgeInsets.all(20),
                  child: Text(widget.description,
                  style: Fonts.normal,
                  ),
                ),

                  Padding(
                      padding:EdgeInsets.all(20),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        InkWell(
                          splashColor: Colors.black,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.grey[900]
                            ),
                              onPressed: (){
                                showDialog(
                                    context: context,
                                    builder:(BuildContext context){
                                      return AlertDialog(
                                        title: Text('Download'),
                                        content: Text('Download With 720p'),
                                        actions: [
                                          TextButton(onPressed: () {
                                            Navigator.pop(context);
                                          }, child: Text('Cancel')),
                                          TextButton(onPressed: () {}, child: Text('Download')),
                                        ],
                                      );
                                    });
                              },
                              child: Text("Download",
                              style:  Fonts.secnormal,
                              )),
                        ),
                        InkWell(splashColor: Colors.yellow,
                          child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.yellow
                              ),
                              onPressed: (){
                               Navigator.push(
                                   context,
                                   MaterialPageRoute(
                                       builder:(_)=>VideoPlay(url: widget.url)
                                   ));
                              },
                              child:Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text("Watch Now",
                                  style: Fonts.thirdnormal,
                                  ),
                                  Icon(Icons.play_arrow,
                                  size: 28,
                                  )
                                ],
                              ) ),
                        ),
                      ],
                    ),
                  ),

          ],
        ),
      ),
    );
  }
}
