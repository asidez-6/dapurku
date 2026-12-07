import 'package:dapurku/models/meal.dart';
import 'package:dapurku/models/meal_category.dart';
import 'package:dapurku/models/meal_summary.dart';
import 'package:dapurku/services/favorites_service.dart';
import 'package:dapurku/widgets/area_info.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  // ---------------- Tes UTS (tetap berlaku) ----------------

  test('MealCategory.fromJson membaca data categories.php', () {
    final category = MealCategory.fromJson({
      'idCategory': '1',
      'strCategory': 'Beef',
      'strCategoryThumb': 'https://www.themealdb.com/images/category/beef.png',
      'strCategoryDescription': 'Beef is the culinary name for meat from cattle.',
    });

    expect(category.id, '1');
    expect(category.name, 'Beef');
  });

  test('MealSummary.fromJson membaca data filter.php', () {
    final meal = MealSummary.fromJson({
      'strMeal': 'Baked salmon with fennel & tomatoes',
      'strMealThumb': 'https://www.themealdb.com/images/media/meals/1548772327.jpg',
      'idMeal': '52959',
    });

    expect(meal.id, '52959');
    expect(meal.category, isNull);
  });

  test('Meal.fromJson merapikan bahan, tag, dan langkah', () {
    final json = <String, dynamic>{
      'idMeal': '52772',
      'strMeal': 'Teriyaki Chicken Casserole',
      'strCategory': 'Chicken',
      'strArea': 'Japanese',
      'strInstructions': 'STEP 1\r\nPreheat oven to 350F.\r\n\r\nSTEP 2\r\nCook the rice.',
      'strMealThumb': 'https://www.themealdb.com/images/media/meals/wvpsxx1468256321.jpg',
      'strTags': 'Meat,Casserole',
      'strYoutube': 'https://www.youtube.com/watch?v=4aZr5hZXP_s',
      'strSource': '',
    };
    for (var i = 1; i <= 20; i++) {
      json['strIngredient$i'] = '';
      json['strMeasure$i'] = '';
    }
    json['strIngredient1'] = 'soy sauce';
    json['strMeasure1'] = '3/4 cup';
    json['strIngredient2'] = 'water';
    json['strMeasure2'] = '1/2 cup';
    json['strIngredient20'] = null;

    final meal = Meal.fromJson(json);

    expect(meal.ingredients.length, 2);
    expect(meal.ingredients.first.measure, '3/4 cup');
    expect(meal.tags, ['Meat', 'Casserole']);
    expect(meal.sourceUrl, isNull);
    expect(meal.steps, ['Preheat oven to 350F.', 'Cook the rice.']);
  });

  // ---------------- Tes baru di UAS ----------------

  test('MealSummary.toJson lalu fromJson menghasilkan data yang sama', () {
    const asli = MealSummary(
      id: '52772',
      name: 'Teriyaki Chicken Casserole',
      thumbnail: 'https://example.com/a.jpg',
      category: 'Chicken',
      area: 'Japanese',
    );

    final salinan = MealSummary.fromJson(asli.toJson());

    expect(salinan.id, asli.id);
    expect(salinan.name, asli.name);
    expect(salinan.category, 'Chicken');
    expect(salinan.area, 'Japanese');
  });

  test('AreaInfo.areaFromCountryCode mengubah kode negara menjadi area API', () {
    expect(AreaInfo.areaFromCountryCode('ID'), 'Indonesian');
    expect(AreaInfo.areaFromCountryCode('jp'), 'Japanese'); // huruf kecil
    expect(AreaInfo.areaFromCountryCode('SG'), isNull); // belum ada di API
    expect(AreaInfo.areaFromCountryCode(null), isNull);
  });

  group('FavoritesService', () {
    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      await FavoritesService.instance.load();
    });

    const meal = MealSummary(id: '1', name: 'Soto', thumbnail: '');

    test('toggle menambah lalu menghapus favorit', () async {
      expect(FavoritesService.instance.isFavorite('1'), isFalse);

      final tambah = await FavoritesService.instance.toggle(meal);
      expect(tambah, isTrue);
      expect(FavoritesService.instance.isFavorite('1'), isTrue);

      final hapus = await FavoritesService.instance.toggle(meal);
      expect(hapus, isFalse);
      expect(FavoritesService.instance.items, isEmpty);
    });

    test('favorit tetap ada setelah dimuat ulang dari penyimpanan', () async {
      await FavoritesService.instance.toggle(meal);

      await FavoritesService.instance.load(); // seperti membuka aplikasi lagi

      expect(FavoritesService.instance.items.length, 1);
      expect(FavoritesService.instance.items.first.name, 'Soto');
    });
  });
}
