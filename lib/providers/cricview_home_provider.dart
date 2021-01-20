import 'package:flutter/material.dart';
import 'package:foodapp_master/models/cric_view_home_model.dart';
import 'package:foodapp_master/models/circ_view_home_model_news_post.dart';

class CricviewHomeProvider extends ChangeNotifier{
  List<CircViewHomeModelNewsPost> _listOfLatestNews = [];
  List<CircViewHomeModelNewsPost> _listOfAllNews = [];
  List<LatestVideos> _listOfVideos;

  void setListOfLatestNews(List<CircViewHomeModelNewsPost> listOfLatestNews){
    _listOfLatestNews = listOfLatestNews;
    notifyListeners();
  }

  List<CircViewHomeModelNewsPost> get getListOfLatestNews{
    return _listOfLatestNews;
  }

  void setListOfAllNews(List<CircViewHomeModelNewsPost> listOfAllNews){
    _listOfAllNews = listOfAllNews;
    notifyListeners();
  }

  List<CircViewHomeModelNewsPost> get getListOfAllNews{
    return _listOfAllNews;
  }

  void setListOfVideos(List<LatestVideos> listOfVideos){
    _listOfVideos = listOfVideos;
    notifyListeners();
  }

  List<LatestVideos> get getListOfVideos{
    return _listOfVideos;
  }




}