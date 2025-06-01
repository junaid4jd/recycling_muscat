import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:recycle_muscat_app_flutter/constants/content.dart';

class ArticleDetailScreen extends StatelessWidget {
  final CustomContent content;
  final String image;

  const ArticleDetailScreen({super.key, required this.content, required this.image});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Scaffold(
      appBar: AppBar(
        title: Text( content.title, style: TextStyle(fontSize: 14,fontWeight: FontWeight.bold),overflow: TextOverflow.ellipsis,),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(10),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.asset(
                      image,
                      width: double.infinity,
                      height: size.height*0.2,
                      fit: BoxFit.cover,
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    '${content.time} • ${content.date}',
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 12),
              Html(
                data: content.body,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
