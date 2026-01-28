class ApiResponse<T> {
  final int statusCode;
  final String message;
  final T data;
  final String timestamp;

  ApiResponse({
    required this.statusCode,
    required this.message,
    required this.data,
    required this.timestamp,
  });

  factory ApiResponse.fromJson(
    Map<String, dynamic> json,
    T Function(dynamic) fromJsonT,
  ) {
    return ApiResponse<T>(
      statusCode: json['statusCode'] ?? 200,
      message: json['message'] ?? '',
      data: fromJsonT(json['data']),
      timestamp: json['timestamp'] ?? DateTime.now().toIso8601String(),
    );
  }
}
