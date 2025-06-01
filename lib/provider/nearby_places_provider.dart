import 'dart:convert';
import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
const String placesApiKey = 'REMOVED';

class Place {
  final String name;
  final String address;
  final String status;

  Place({required this.name, required this.address,  this.status = 'Open'});
}

class NearbyPlacesProvider extends ChangeNotifier {
  final String _apiKey = placesApiKey; // replace with your key
  List<Place> _places = [];

  final List<Place> _defaultPlaces = [
    Place(name: "Al Mouj Recycling Center", address: "Al Mouj, Muscat, 112"),
    Place(name: "Seeb Eco Station", address: "Seeb, Sultan Qaboos St, 130"),
    Place(name: "Muttrah Recycling Hub", address: "Muttrah Corniche, 210"),
  ];


  bool _isLoading = false;

  List<Place> get places => _places;
  bool get isLoading => _isLoading;

  void loadDefaultPlaces() {
    _places = _defaultPlaces;
    notifyListeners();
  }
  void clearPlaces() {
    _places = [];
    notifyListeners();
  }
  Future<void> searchPlaces(String query) async {
    if (query.isEmpty) return;

    _isLoading = true;
    notifyListeners();

    final url =
        'https://maps.googleapis.com/maps/api/place/textsearch/json?query=$query+recycling+center&key=$_apiKey';

    try {
      print("Sending request to: $url");

      final response = await http.get(Uri.parse(url));
      // print("HTTP Status Code: ${response.statusCode}");
      // print("Response body: ${response.body}");

      final data = json.decode(response.body);

      if (response.statusCode == 200 && data['status'] == 'OK') {
        _places = (data['results'] as List).map((item) {
          bool openNow = true;

          if (item['opening_hours'] != null && item['opening_hours']['open_now'] != null) {
            log('Item $item');
            openNow = item['opening_hours']['open_now'] as bool;
            notifyListeners();
            print('openNow in if $openNow');
          } else {
            openNow = false;
            notifyListeners();
            print('openNow in else $openNow');
          }

          return Place(
            name: item['name'] ?? '',
            address: item['formatted_address'] ?? '',
            status: openNow ? 'Open' : 'Closed',
          );
        }).toList();
      }
      else {
        print("Google API Error: ${data['status']} - ${data['error_message']}");
        _places = []; // or your fallback list
      }
    } catch (e) {
      print("Error fetching places: $e");

      _places = [];
    }

    _isLoading = false;
    notifyListeners();
  }


}