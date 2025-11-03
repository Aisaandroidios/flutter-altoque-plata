// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, unnecessary_cast, override_on_non_overriding_member
// ignore_for_file: strict_raw_type, inference_failure_on_untyped_parameter

part of 'ConfirmUserApplyAmountInfoReq.dart';

class ConfirmUserApplyAmountInfoReqMapper
    extends ClassMapperBase<ConfirmUserApplyAmountInfoReq> {
  ConfirmUserApplyAmountInfoReqMapper._();

  static ConfirmUserApplyAmountInfoReqMapper? _instance;
  static ConfirmUserApplyAmountInfoReqMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals
          .use(_instance = ConfirmUserApplyAmountInfoReqMapper._());
      ParamMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'ConfirmUserApplyAmountInfoReq';

  static int _$isResetCountDownTime(ConfirmUserApplyAmountInfoReq v) =>
      v.isResetCountDownTime;
  static const Field<ConfirmUserApplyAmountInfoReq, int>
      _f$isResetCountDownTime =
      Field('isResetCountDownTime', _$isResetCountDownTime);
  static List<Param> _$list(ConfirmUserApplyAmountInfoReq v) => v.list;
  static const Field<ConfirmUserApplyAmountInfoReq, List<Param>> _f$list =
      Field('list', _$list);

  @override
  final MappableFields<ConfirmUserApplyAmountInfoReq> fields = const {
    #isResetCountDownTime: _f$isResetCountDownTime,
    #list: _f$list,
  };

  static ConfirmUserApplyAmountInfoReq _instantiate(DecodingData data) {
    return ConfirmUserApplyAmountInfoReq(
        isResetCountDownTime: data.dec(_f$isResetCountDownTime),
        list: data.dec(_f$list));
  }

  @override
  final Function instantiate = _instantiate;

  static ConfirmUserApplyAmountInfoReq fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<ConfirmUserApplyAmountInfoReq>(map);
  }

  static ConfirmUserApplyAmountInfoReq fromJson(String json) {
    return ensureInitialized().decodeJson<ConfirmUserApplyAmountInfoReq>(json);
  }
}

mixin ConfirmUserApplyAmountInfoReqMappable {
  String toJson() {
    return ConfirmUserApplyAmountInfoReqMapper.ensureInitialized()
        .encodeJson<ConfirmUserApplyAmountInfoReq>(
            this as ConfirmUserApplyAmountInfoReq);
  }

  Map<String, dynamic> toMap() {
    return ConfirmUserApplyAmountInfoReqMapper.ensureInitialized()
        .encodeMap<ConfirmUserApplyAmountInfoReq>(
            this as ConfirmUserApplyAmountInfoReq);
  }

  ConfirmUserApplyAmountInfoReqCopyWith<ConfirmUserApplyAmountInfoReq,
          ConfirmUserApplyAmountInfoReq, ConfirmUserApplyAmountInfoReq>
      get copyWith => _ConfirmUserApplyAmountInfoReqCopyWithImpl<
              ConfirmUserApplyAmountInfoReq, ConfirmUserApplyAmountInfoReq>(
          this as ConfirmUserApplyAmountInfoReq, $identity, $identity);
  @override
  String toString() {
    return ConfirmUserApplyAmountInfoReqMapper.ensureInitialized()
        .stringifyValue(this as ConfirmUserApplyAmountInfoReq);
  }

  @override
  bool operator ==(Object other) {
    return ConfirmUserApplyAmountInfoReqMapper.ensureInitialized()
        .equalsValue(this as ConfirmUserApplyAmountInfoReq, other);
  }

  @override
  int get hashCode {
    return ConfirmUserApplyAmountInfoReqMapper.ensureInitialized()
        .hashValue(this as ConfirmUserApplyAmountInfoReq);
  }
}

extension ConfirmUserApplyAmountInfoReqValueCopy<$R, $Out>
    on ObjectCopyWith<$R, ConfirmUserApplyAmountInfoReq, $Out> {
  ConfirmUserApplyAmountInfoReqCopyWith<$R, ConfirmUserApplyAmountInfoReq, $Out>
      get $asConfirmUserApplyAmountInfoReq => $base.as((v, t, t2) =>
          _ConfirmUserApplyAmountInfoReqCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class ConfirmUserApplyAmountInfoReqCopyWith<
    $R,
    $In extends ConfirmUserApplyAmountInfoReq,
    $Out> implements ClassCopyWith<$R, $In, $Out> {
  ListCopyWith<$R, Param, ParamCopyWith<$R, Param, Param>> get list;
  $R call({int? isResetCountDownTime, List<Param>? list});
  ConfirmUserApplyAmountInfoReqCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(
      Then<$Out2, $R2> t);
}

class _ConfirmUserApplyAmountInfoReqCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, ConfirmUserApplyAmountInfoReq, $Out>
    implements
        ConfirmUserApplyAmountInfoReqCopyWith<$R, ConfirmUserApplyAmountInfoReq,
            $Out> {
  _ConfirmUserApplyAmountInfoReqCopyWithImpl(
      super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<ConfirmUserApplyAmountInfoReq> $mapper =
      ConfirmUserApplyAmountInfoReqMapper.ensureInitialized();
  @override
  ListCopyWith<$R, Param, ParamCopyWith<$R, Param, Param>> get list =>
      ListCopyWith(
          $value.list, (v, t) => v.copyWith.$chain(t), (v) => call(list: v));
  @override
  $R call({int? isResetCountDownTime, List<Param>? list}) =>
      $apply(FieldCopyWithData({
        if (isResetCountDownTime != null)
          #isResetCountDownTime: isResetCountDownTime,
        if (list != null) #list: list
      }));
  @override
  ConfirmUserApplyAmountInfoReq $make(CopyWithData data) =>
      ConfirmUserApplyAmountInfoReq(
          isResetCountDownTime:
              data.get(#isResetCountDownTime, or: $value.isResetCountDownTime),
          list: data.get(#list, or: $value.list));

  @override
  ConfirmUserApplyAmountInfoReqCopyWith<$R2, ConfirmUserApplyAmountInfoReq,
      $Out2> $chain<$R2, $Out2>(
          Then<$Out2, $R2> t) =>
      _ConfirmUserApplyAmountInfoReqCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class ParamMapper extends ClassMapperBase<Param> {
  ParamMapper._();

  static ParamMapper? _instance;
  static ParamMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = ParamMapper._());
    }
    return _instance!;
  }

  @override
  final String id = 'Param';

  static String? _$appOrderId(Param v) => v.appOrderId;
  static const Field<Param, String> _f$appOrderId =
      Field('appOrderId', _$appOrderId, opt: true);
  static num _$loanAmount(Param v) => v.loanAmount;
  static const Field<Param, num> _f$loanAmount =
      Field('loanAmount', _$loanAmount);
  static String _$productCode(Param v) => v.productCode;
  static const Field<Param, String> _f$productCode =
      Field('productCode', _$productCode);

  @override
  final MappableFields<Param> fields = const {
    #appOrderId: _f$appOrderId,
    #loanAmount: _f$loanAmount,
    #productCode: _f$productCode,
  };

  static Param _instantiate(DecodingData data) {
    return Param(
        appOrderId: data.dec(_f$appOrderId),
        loanAmount: data.dec(_f$loanAmount),
        productCode: data.dec(_f$productCode));
  }

  @override
  final Function instantiate = _instantiate;

  static Param fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<Param>(map);
  }

  static Param fromJson(String json) {
    return ensureInitialized().decodeJson<Param>(json);
  }
}

mixin ParamMappable {
  String toJson() {
    return ParamMapper.ensureInitialized().encodeJson<Param>(this as Param);
  }

  Map<String, dynamic> toMap() {
    return ParamMapper.ensureInitialized().encodeMap<Param>(this as Param);
  }

  ParamCopyWith<Param, Param, Param> get copyWith =>
      _ParamCopyWithImpl<Param, Param>(this as Param, $identity, $identity);
  @override
  String toString() {
    return ParamMapper.ensureInitialized().stringifyValue(this as Param);
  }

  @override
  bool operator ==(Object other) {
    return ParamMapper.ensureInitialized().equalsValue(this as Param, other);
  }

  @override
  int get hashCode {
    return ParamMapper.ensureInitialized().hashValue(this as Param);
  }
}

extension ParamValueCopy<$R, $Out> on ObjectCopyWith<$R, Param, $Out> {
  ParamCopyWith<$R, Param, $Out> get $asParam =>
      $base.as((v, t, t2) => _ParamCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class ParamCopyWith<$R, $In extends Param, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  $R call({String? appOrderId, num? loanAmount, String? productCode});
  ParamCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(Then<$Out2, $R2> t);
}

class _ParamCopyWithImpl<$R, $Out> extends ClassCopyWithBase<$R, Param, $Out>
    implements ParamCopyWith<$R, Param, $Out> {
  _ParamCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<Param> $mapper = ParamMapper.ensureInitialized();
  @override
  $R call({Object? appOrderId = $none, num? loanAmount, String? productCode}) =>
      $apply(FieldCopyWithData({
        if (appOrderId != $none) #appOrderId: appOrderId,
        if (loanAmount != null) #loanAmount: loanAmount,
        if (productCode != null) #productCode: productCode
      }));
  @override
  Param $make(CopyWithData data) => Param(
      appOrderId: data.get(#appOrderId, or: $value.appOrderId),
      loanAmount: data.get(#loanAmount, or: $value.loanAmount),
      productCode: data.get(#productCode, or: $value.productCode));

  @override
  ParamCopyWith<$R2, Param, $Out2> $chain<$R2, $Out2>(Then<$Out2, $R2> t) =>
      _ParamCopyWithImpl<$R2, $Out2>($value, $cast, t);
}
