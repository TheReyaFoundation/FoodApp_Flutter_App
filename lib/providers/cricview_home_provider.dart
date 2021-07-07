import 'package:flutter/material.dart';
import 'package:cricview/models/cric_view_home_model.dart';
import 'package:cricview/models/circ_view_home_model_news_post.dart';
import 'package:cricview/models/cricview_new_video_model.dart';
import 'package:cricview/models/youtube_video_model.dart';

class CricviewHomeProvider extends ChangeNotifier {
  List<CircViewHomeModelNewsPost> _listOfLatestNews = [];
  List<CircViewHomeModelNewsPost> _listOfAllNews = [];

  List<CircViewNewVideoPost> _listOfVideos;
  List<CircViewNewVideoPost> _topVideos;
  List<CircViewNewVideoPost> _latestVideos;

  List<LatestPosts> _latestPosts;
  List<YoutubeVideos> _youtubeVideosList;
  List<YoutubeVideos> _youtubeTrendingVideosList;

  void setListOfLatestNews(List<CircViewHomeModelNewsPost> listOfLatestNews) {
    _listOfLatestNews = listOfLatestNews;
    notifyListeners();
  }

  List<CircViewHomeModelNewsPost> get getListOfLatestNews {
    return _listOfLatestNews;
  }

  void setListOfAllNews(List<CircViewHomeModelNewsPost> listOfAllNews) {
    _listOfAllNews = listOfAllNews;
    notifyListeners();
  }

  List<CircViewHomeModelNewsPost> get getListOfAllNews {
    return _listOfAllNews;
  }

  void setListOfVideos(List<CircViewNewVideoPost> listOfVideos) {
    _listOfVideos = listOfVideos;
    notifyListeners();
  }

  List<CircViewNewVideoPost> get getListOfVideos {
    return _listOfVideos;
  }

  void setTopVideos(List<CircViewNewVideoPost> topVideos) {
    _topVideos = topVideos;
    notifyListeners();
  }

  List<CircViewNewVideoPost> get getTopVideos {
    return _topVideos;
  }

  void setLatestVideos(List<CircViewNewVideoPost> latestVideos) {
    _latestVideos = latestVideos;
    notifyListeners();
  }

  List<CircViewNewVideoPost> get getLatestVideos {
    return _latestVideos;
  }

  void setLatestPost(List<LatestPosts> latestPost) {
    _latestPosts = latestPost;
    notifyListeners();
  }

  List<LatestPosts> get getLatestPost {
    return _latestPosts;
  }

  void setYoutubeVideos(List<YoutubeVideos> youtubeVideosList) {
    _youtubeVideosList = youtubeVideosList;
    notifyListeners();
  }

  List<YoutubeVideos> get getYoutubeVideosList {
    return _youtubeVideosList;
  }

  void setYoutubePopularVideos(List<YoutubeVideos> youtubeTrendingVideosList) {
    _youtubeTrendingVideosList = youtubeTrendingVideosList;
    notifyListeners();
  }

  List<YoutubeVideos> get getYoutubePopularVideos {
    return _youtubeTrendingVideosList;
  }
}
