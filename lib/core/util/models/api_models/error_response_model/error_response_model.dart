import 'package:equatable/equatable.dart';

class ErrorResponseModel extends Equatable {
  int? status;
  String? message;
  Map<String, dynamic>? errors;

  ErrorResponseModel({this.status, this.message, this.errors});

  ErrorResponseModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    message = json['message'];
    // The server sends either a list of messages per field or a single text.
    final details = json['errors'];
    errors = details is Map<String, dynamic> ? details : null;
  }

  @override
  // TODO: implement props
  List<Object?> get props => [status, message, errors];
}
