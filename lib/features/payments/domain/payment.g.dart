// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'payment.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Payment _$PaymentFromJson(Map<String, dynamic> json) => _Payment(
  id: json['id'] as String,
  uid: json['uid'] as String,
  amountXof: (json['amountXof'] as num).toInt(),
  method: $enumDecode(_$PaymentMethodEnumMap, json['method']),
  payerPhone: json['payerPhone'] as String?,
  status: $enumDecode(_$PaymentStatusEnumMap, json['status']),
  createdAt: DateTime.parse(json['createdAt'] as String),
  failureReason: json['failureReason'] as String?,
  coversUntil: json['coversUntil'] == null
      ? null
      : DateTime.parse(json['coversUntil'] as String),
  completedAt: json['completedAt'] == null
      ? null
      : DateTime.parse(json['completedAt'] as String),
);

Map<String, dynamic> _$PaymentToJson(_Payment instance) => <String, dynamic>{
  'id': instance.id,
  'uid': instance.uid,
  'amountXof': instance.amountXof,
  'method': _$PaymentMethodEnumMap[instance.method]!,
  'payerPhone': instance.payerPhone,
  'status': _$PaymentStatusEnumMap[instance.status]!,
  'createdAt': instance.createdAt.toIso8601String(),
  'failureReason': instance.failureReason,
  'coversUntil': instance.coversUntil?.toIso8601String(),
  'completedAt': instance.completedAt?.toIso8601String(),
};

const _$PaymentMethodEnumMap = {
  PaymentMethod.cash: 'cash',
  PaymentMethod.tmoney: 'tmoney',
  PaymentMethod.moov: 'moov',
};

const _$PaymentStatusEnumMap = {
  PaymentStatus.pending: 'pending',
  PaymentStatus.succeeded: 'succeeded',
  PaymentStatus.failed: 'failed',
};
