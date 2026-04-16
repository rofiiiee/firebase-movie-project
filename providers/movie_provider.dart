import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/movie_model.dart';

class MovieProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  List<Movie> _movies = [];
  List<Movie> _searchedMovies = [];
  List<String> _favoriteIds = [];
  bool _isLoading = false;
  String _searchQuery = '';

  List<Movie> get movies => _searchQuery.isEmpty ? _movies : _searchedMovies;
  bool get isLoading => _isLoading;
  List<String> get favoriteIds => _favoriteIds;

  MovieProvider() {
    loadFavorites(); 
  }

  Future<void> loadFavorites() async {
    final user = _auth.currentUser;
    if (user != null) {
      final doc = await _firestore.collection('users').doc(user.uid).get();
      if (doc.exists && doc.data()?['favorites'] != null) {
        _favoriteIds = List<String>.from(doc.data()!['favorites']);
      } else {
        _favoriteIds = [];
      }
    } else {
      _favoriteIds = [];
    }
    notifyListeners();
  }

  void clearData() {
    _favoriteIds = [];
    _movies = [];
    _searchedMovies = [];
    notifyListeners();
  }

  Future<void> fetchTrendingMovies() async {
    _isLoading = true;
    notifyListeners();
    try {
      final QuerySnapshot snapshot = await _firestore.collection('movies').get();
      _movies = snapshot.docs.map((doc) {
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
        data['id'] = doc.id;
        return Movie.fromJson(data);
      }).toList();
    } catch (e) {
      debugPrint("Fetch Error: $e");
    }
    _isLoading = false;
    notifyListeners();
  }

  void searchMovies(String query) {
    _searchQuery = query;
    if (query.isEmpty) {
      _searchedMovies = [];
    } else {
      _searchedMovies = _movies
          .where((movie) =>
              movie.title.toLowerCase().contains(query.toLowerCase()))
          .toList();
    }
    notifyListeners();
  }

  Future<void> toggleFavorite(String movieId) async {
    final user = _auth.currentUser;
    if (user == null) return;

    final userDoc = _firestore.collection('users').doc(user.uid);

    if (_favoriteIds.contains(movieId)) {
      _favoriteIds.remove(movieId);
      await userDoc.update({
        'favorites': FieldValue.arrayRemove([movieId])
      });
    } else {
      _favoriteIds.add(movieId);
      await userDoc.set({
        'favorites': FieldValue.arrayUnion([movieId])
      }, SetOptions(merge: true));
    }
    notifyListeners();
  }

  bool isFavorite(String movieId) => _favoriteIds.contains(movieId);

  List<Movie> get favoriteMovies {
    return _movies.where((movie) => _favoriteIds.contains(movie.id)).toList();
  }
}