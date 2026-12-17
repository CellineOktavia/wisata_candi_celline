import 'package:flutter/material.dart';
import 'package:wisata_candi_celline/models/candi.dart';
import 'package:wisata_candi_celline/screens/detail_screen.dart';

class ItemCard extends StatelessWidget {
  // TODO 1. Deklarasikan variabel yang dibutuhkan dan pasang pada konstruktor
  final Candi candi;
  final String heroTagPrefix;

  const ItemCard({
    super.key,
    required this.candi,
    this.heroTagPrefix = 'home',
  });

  @override
  Widget build(BuildContext context) {
    final heroTag = '${heroTagPrefix}_${candi.imageAsset}';

    // TODO 6. Implementasi routing ke DetailScreen
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => DetailScreen(
              candi: candi,
              heroTag: heroTag,
            ),
          ),
        );
      },
      child: Card(
        // TODO 2. Tetapkan parameter shape, margin, dan elevation dari card
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
        ),
        margin: EdgeInsets.all(4),
        elevation: 1,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // TODO 3. Buat Image sebagai anak dari Column
            Expanded(
              // TODO 7. Implementasi Hero animation
              child: Hero(
                tag: heroTag, // Tag unik yang sama dengan di DetailScreen
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(15),
                  child: Image.asset(
                    candi.imageAsset,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),

            // TODO 4. Buat Text sebagai anak dari Column
            Padding(
              padding: EdgeInsets.only(left: 16, top: 8),
              child: Text(
                candi.name,
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),

            // TODO 5. Buat Text sebagai anak dari Column
            Padding(
              padding: EdgeInsets.only(left: 16, bottom: 8),
              child: Text(candi.type, style: TextStyle(fontSize: 12)),
            ),
          ],
        ),
      ),
    );
  }
}