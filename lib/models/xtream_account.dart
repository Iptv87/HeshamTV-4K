class XtreamAccount {
  final String id;
  final String name;
  final String host;
  final String username;
  final String password;
  String status;
  String expDate;

  XtreamAccount({
    required this.id,
    required this.name,
    required this.host,
    required this.username,
    required this.password,
    this.status = 'غير مفحوص',
    this.expDate = '-',
  });

  String get cleanHost =>
      host.trim().endsWith('/') ? host.trim().substring(0, host.trim().length - 1) : host.trim();

  String get apiUrl => '$cleanHost/player_api.php?username=$username&password=$password';

  String liveUrl(String streamId, {String ext = 'ts'}) =>
      '$cleanHost/live/$username/$password/$streamId.$ext';

  String vodUrl(String streamId, String ext) =>
      '$cleanHost/movie/$username/$password/$streamId.$ext';

  String seriesUrl(String streamId, String ext) =>
      '$cleanHost/series/$username/$password/$streamId.$ext';

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'host': host,
        'username': username,
        'password': password,
        'status': status,
        'expDate': expDate,
      };

  factory XtreamAccount.fromJson(Map<String, dynamic> json) => XtreamAccount(
        id: json['id'] ?? DateTime.now().millisecondsSinceEpoch.toString(),
        name: json['name'] ?? 'حساب Xtream',
        host: json['host'] ?? '',
        username: json['username'] ?? '',
        password: json['password'] ?? '',
        status: json['status'] ?? 'غير مفحوص',
        expDate: json['expDate'] ?? '-',
      );
}
