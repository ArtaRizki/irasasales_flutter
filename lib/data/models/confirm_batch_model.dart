class ConfirmCheckItem {
  final String nonota;
  final String? confirmAt;

  ConfirmCheckItem({
    required this.nonota,
    this.confirmAt,
  });

  factory ConfirmCheckItem.fromJson(Map<String, dynamic> json) {
    return ConfirmCheckItem(
      nonota: json['nonota']?.toString() ?? '',
      confirmAt: json['confirm_at']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'nonota': nonota,
      'confirm_at': confirmAt,
    };
  }

  bool get isConfirmed => confirmAt != null && confirmAt!.isNotEmpty;
}

class ConfirmBatchResponse {
  final bool status;
  final String message;
  final List<ConfirmCheckItem> data;

  ConfirmBatchResponse({
    required this.status,
    required this.message,
    required this.data,
  });

  factory ConfirmBatchResponse.fromJson(Map<String, dynamic> json) {
    return ConfirmBatchResponse(
      status: json['status'] == true || json['status'] == 1,
      message: json['message']?.toString() ?? '',
      data: (json['data'] as List? ?? [])
          .map((item) => ConfirmCheckItem.fromJson(item))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'status': status,
      'message': message,
      'data': data.map((item) => item.toJson()).toList(),
    };
  }
}
