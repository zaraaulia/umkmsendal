import 'package:google_mlkit_image_labeling/google_mlkit_image_labeling.dart';
import '../../models/product_model.dart';

class VisualSearchService {
  static const Map<String, List<String>> _keywordsMap = {
    '1': ['slide', 'slipper', 'sandal', 'flip', 'foam', 'footwear', 'white'],
    '2': ['clog', 'shoe', 'footwear', 'flower', 'pink', 'sandal'],
    '3': ['slide', 'sandal', 'flip', 'foam', 'yellow', 'footwear'],
    '4': ['flower', 'daisy', 'charm', 'jewelry', 'accessory', 'badge', 'petal', 'yellow'],
    '5': ['strap', 'sandal', 'slide', 'footwear', 'slipper', 'beige'],
  };

  static Future<({List<Product> products, List<String> labels})> matchImageToProducts({
    required String imagePath,
    required List<Product> allProducts,
  }) async {
    final labeler = ImageLabeler(
      options: ImageLabelerOptions(confidenceThreshold: 0.45),
    );

    List<ImageLabel> detectedLabels = [];

    try {
      detectedLabels = await labeler.processImage(InputImage.fromFilePath(imagePath));
    } catch (_) {
      // Jika penembakan model gagal, fallback menampilkan produk standar
    } finally {
      await labeler.close();
    }

    final productScores = <String, double>{};

    for (final product in allProducts) {
      final targetWords = _keywordsMap[product.id] ?? product.name.toLowerCase().split(' ');
      double currentScore = 0.0;

      for (final label in detectedLabels) {
        final labelText = label.label.toLowerCase();
        if (labelText.length < 3) continue;

        if (targetWords.any((w) => w.length >= 3 && (labelText.contains(w) || w.contains(labelText)))) {
          currentScore += label.confidence;
        }
      }
      productScores[product.id] = currentScore;
    }

    final rankedProducts = [...allProducts]..sort((a, b) {
      final scoreA = productScores[a.id] ?? 0.0;
      final scoreB = productScores[b.id] ?? 0.0;
      final scoreComparison = scoreB.compareTo(scoreA);

      return scoreComparison != 0
          ? scoreComparison
          : b.rating.compareTo(a.rating);
    });

    return (
    products: rankedProducts,
    labels: [for (final label in detectedLabels) label.label]
    );
  }
}