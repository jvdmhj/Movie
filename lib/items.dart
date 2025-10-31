
class Movie {
   final String name;
   final String description;
   final String image;

  const Movie({required this.name,required this.description,required this.image});

  factory Movie.fromJson(Map<String,dynamic>json){
    return Movie(name: json['name'],
        description:json['description'],
        image:json['image']
    );
  }
}
class Picture {
   final String name;
   final String description;
   final String image;
   final String video;
 Picture({required this.name,required this.image,required this.description,required this.video});
  factory Picture.fromJson(Map<String,dynamic>json){
    return Picture(name: json['name'] ?? "",
        description: json['description'] ?? '',
        image:json['image'] ?? '',
        video: json['video'] ?? ''
    );
  }
}

