/// All server URLs live here. Never type a URL inline in code or log prints.
/// Same server and paths as Simpson SiDia (lib/api/app_urls.dart).
class ApiUrls {
  ApiUrls._();

  static const String baseUrl = "http://192.9.205.123/api/v1";
  //static const String baseUrl = "https://sidia.simpsons.in/api/v1";

  // Auth (only used to get the JWT token)
  static const String login = "$baseUrl/accounts/new1/login/";

  // Data
  static const String models = "$baseUrl/models/get-models/";
  static const String listNumber = "$baseUrl/variant/prodbud-variant/list";
  static const String pidDataset = "$baseUrl/datasets/get-pid-datasets/";
  static const String dtcDataset = "$baseUrl/datasets/get-dtc-datasets/";
}
