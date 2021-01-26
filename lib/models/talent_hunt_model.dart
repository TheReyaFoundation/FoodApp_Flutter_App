/// name : "Piyush aggarwal"
/// age : "-32"
/// phone : "9711593119"
/// email : "piyush2official@gmail.com"
/// city : "New Delhi"
/// aadharid : "2112"
/// tshirtsize : "S"
/// skills : "Bowling"
/// income : "Moderate"
/// profile : {"data":"{}","src":"blob:http://localhost:3000/f198a356-8e9d-44e8-99db-19ac77f26600"}
/// image : "https://wearetesting.s3-ap-south-1.amazonaws.com/1eff5bd7-8056-49d3-91f5-8b91ab988f6f.jpeg-1610872376002.jpeg"
/// orderCreationId : "order_GQJEohcAuuoxOQ"
/// order_id : "order_GQJEohcAuuoxOQ"
/// razorpayPaymentId : "pay_GQJFATxBMblCSH"
/// razorpaySignature : "dc475cd0580c59257bdd83f31148d87d4b1719555227e2fbd9808d918b5356a0"

class TalentHuntModel {
  String _name;
  String _age;
  String _phone;
  String _email;
  String _city;
  String _aadharid;
  String _tshirtsize;
  String _skills;
  String _income;
  Profile _profile;
  String _image;
  String _orderCreationId;
  String _orderId;
  String _razorpayPaymentId;
  String _razorpaySignature;

  String get name => _name;
  String get age => _age;
  String get phone => _phone;
  String get email => _email;
  String get city => _city;
  String get aadharid => _aadharid;
  String get tshirtsize => _tshirtsize;
  String get skills => _skills;
  String get income => _income;
  Profile get profile => _profile;
  String get image => _image;
  String get orderCreationId => _orderCreationId;
  String get orderId => _orderId;
  String get razorpayPaymentId => _razorpayPaymentId;
  String get razorpaySignature => _razorpaySignature;

  TalentHuntModel({
      String name, 
      String age, 
      String phone, 
      String email, 
      String city, 
      String aadharid, 
      String tshirtsize, 
      String skills, 
      String income, 
      Profile profile, 
      String image, 
      String orderCreationId, 
      String orderId, 
      String razorpayPaymentId, 
      String razorpaySignature}){
    _name = name;
    _age = age;
    _phone = phone;
    _email = email;
    _city = city;
    _aadharid = aadharid;
    _tshirtsize = tshirtsize;
    _skills = skills;
    _income = income;
    _profile = profile;
    _image = image;
    _orderCreationId = orderCreationId;
    _orderId = orderId;
    _razorpayPaymentId = razorpayPaymentId;
    _razorpaySignature = razorpaySignature;
}

  TalentHuntModel.fromJson(dynamic json) {
    _name = json["name"];
    _age = json["age"];
    _phone = json["phone"];
    _email = json["email"];
    _city = json["city"];
    _aadharid = json["aadharid"];
    _tshirtsize = json["tshirtsize"];
    _skills = json["skills"];
    _income = json["income"];
    _profile = json["profile"] != null ? Profile.fromJson(json["profile"]) : null;
    _image = json["image"];
    _orderCreationId = json["orderCreationId"];
    _orderId = json["orderId"];
    _razorpayPaymentId = json["razorpayPaymentId"];
    _razorpaySignature = json["razorpaySignature"];
  }

  Map<String, dynamic> toJson() {
    var map = <String, dynamic>{};
    map["name"] = _name;
    map["age"] = _age;
    map["phone"] = _phone;
    map["email"] = _email;
    map["city"] = _city;
    map["aadharid"] = _aadharid;
    map["tshirtsize"] = _tshirtsize;
    map["skills"] = _skills;
    map["income"] = _income;
    if (_profile != null) {
      map["profile"] = _profile.toJson();
    }
    map["image"] = _image;
    map["orderCreationId"] = _orderCreationId;
    map["orderId"] = _orderId;
    map["razorpayPaymentId"] = _razorpayPaymentId;
    map["razorpaySignature"] = _razorpaySignature;
    return map;
  }

}

/// data : "{}"
/// src : "blob:http://localhost:3000/f198a356-8e9d-44e8-99db-19ac77f26600"

class Profile {
  String _data;
  String _src;

  String get data => _data;
  String get src => _src;

  Profile({
      String data, 
      String src}){
    _data = data;
    _src = src;
}

  Profile.fromJson(dynamic json) {
    _data = json["data"];
    _src = json["src"];
  }

  Map<String, dynamic> toJson() {
    var map = <String, dynamic>{};
    map["data"] = _data;
    map["src"] = _src;
    return map;
  }

}