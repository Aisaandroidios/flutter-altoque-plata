// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, unnecessary_cast, override_on_non_overriding_member
// ignore_for_file: strict_raw_type, inference_failure_on_untyped_parameter

part of 'bank_card_data.dart';

class BankCardListResponseMapper extends ClassMapperBase<BankCardListResponse> {
  BankCardListResponseMapper._();

  static BankCardListResponseMapper? _instance;
  static BankCardListResponseMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = BankCardListResponseMapper._());
      BankCardListDataMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'BankCardListResponse';

  static int _$code(BankCardListResponse v) => v.code;
  static const Field<BankCardListResponse, int> _f$code = Field('code', _$code);
  static BankCardListData? _$data(BankCardListResponse v) => v.data;
  static const Field<BankCardListResponse, BankCardListData> _f$data =
      Field('data', _$data, opt: true);
  static String _$msg(BankCardListResponse v) => v.msg;
  static const Field<BankCardListResponse, String> _f$msg = Field('msg', _$msg);

  @override
  final MappableFields<BankCardListResponse> fields = const {
    #code: _f$code,
    #data: _f$data,
    #msg: _f$msg,
  };

  static BankCardListResponse _instantiate(DecodingData data) {
    return BankCardListResponse(
        code: data.dec(_f$code),
        data: data.dec(_f$data),
        msg: data.dec(_f$msg));
  }

  @override
  final Function instantiate = _instantiate;

  static BankCardListResponse fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<BankCardListResponse>(map);
  }

  static BankCardListResponse fromJson(String json) {
    return ensureInitialized().decodeJson<BankCardListResponse>(json);
  }
}

mixin BankCardListResponseMappable {
  String toJson() {
    return BankCardListResponseMapper.ensureInitialized()
        .encodeJson<BankCardListResponse>(this as BankCardListResponse);
  }

  Map<String, dynamic> toMap() {
    return BankCardListResponseMapper.ensureInitialized()
        .encodeMap<BankCardListResponse>(this as BankCardListResponse);
  }

  BankCardListResponseCopyWith<BankCardListResponse, BankCardListResponse,
      BankCardListResponse> get copyWith => _BankCardListResponseCopyWithImpl<
          BankCardListResponse, BankCardListResponse>(
      this as BankCardListResponse, $identity, $identity);
  @override
  String toString() {
    return BankCardListResponseMapper.ensureInitialized()
        .stringifyValue(this as BankCardListResponse);
  }

  @override
  bool operator ==(Object other) {
    return BankCardListResponseMapper.ensureInitialized()
        .equalsValue(this as BankCardListResponse, other);
  }

  @override
  int get hashCode {
    return BankCardListResponseMapper.ensureInitialized()
        .hashValue(this as BankCardListResponse);
  }
}

extension BankCardListResponseValueCopy<$R, $Out>
    on ObjectCopyWith<$R, BankCardListResponse, $Out> {
  BankCardListResponseCopyWith<$R, BankCardListResponse, $Out>
      get $asBankCardListResponse => $base.as(
          (v, t, t2) => _BankCardListResponseCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class BankCardListResponseCopyWith<
    $R,
    $In extends BankCardListResponse,
    $Out> implements ClassCopyWith<$R, $In, $Out> {
  BankCardListDataCopyWith<$R, BankCardListData, BankCardListData>? get data;
  $R call({int? code, BankCardListData? data, String? msg});
  BankCardListResponseCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(
      Then<$Out2, $R2> t);
}

class _BankCardListResponseCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, BankCardListResponse, $Out>
    implements BankCardListResponseCopyWith<$R, BankCardListResponse, $Out> {
  _BankCardListResponseCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<BankCardListResponse> $mapper =
      BankCardListResponseMapper.ensureInitialized();
  @override
  BankCardListDataCopyWith<$R, BankCardListData, BankCardListData>? get data =>
      $value.data?.copyWith.$chain((v) => call(data: v));
  @override
  $R call({int? code, Object? data = $none, String? msg}) =>
      $apply(FieldCopyWithData({
        if (code != null) #code: code,
        if (data != $none) #data: data,
        if (msg != null) #msg: msg
      }));
  @override
  BankCardListResponse $make(CopyWithData data) => BankCardListResponse(
      code: data.get(#code, or: $value.code),
      data: data.get(#data, or: $value.data),
      msg: data.get(#msg, or: $value.msg));

  @override
  BankCardListResponseCopyWith<$R2, BankCardListResponse, $Out2>
      $chain<$R2, $Out2>(Then<$Out2, $R2> t) =>
          _BankCardListResponseCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class BankCardListDataMapper extends ClassMapperBase<BankCardListData> {
  BankCardListDataMapper._();

  static BankCardListDataMapper? _instance;
  static BankCardListDataMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = BankCardListDataMapper._());
      BankCardInfoMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'BankCardListData';

  static int _$bankCardMaxNum(BankCardListData v) => v.bankCardMaxNum;
  static const Field<BankCardListData, int> _f$bankCardMaxNum =
      Field('bankCardMaxNum', _$bankCardMaxNum);
  static List<BankCardInfo> _$userBankCardInfoRespList(BankCardListData v) =>
      v.userBankCardInfoRespList;
  static const Field<BankCardListData, List<BankCardInfo>>
      _f$userBankCardInfoRespList =
      Field('userBankCardInfoRespList', _$userBankCardInfoRespList);

  @override
  final MappableFields<BankCardListData> fields = const {
    #bankCardMaxNum: _f$bankCardMaxNum,
    #userBankCardInfoRespList: _f$userBankCardInfoRespList,
  };

  static BankCardListData _instantiate(DecodingData data) {
    return BankCardListData(
        bankCardMaxNum: data.dec(_f$bankCardMaxNum),
        userBankCardInfoRespList: data.dec(_f$userBankCardInfoRespList));
  }

  @override
  final Function instantiate = _instantiate;

  static BankCardListData fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<BankCardListData>(map);
  }

  static BankCardListData fromJson(String json) {
    return ensureInitialized().decodeJson<BankCardListData>(json);
  }
}

mixin BankCardListDataMappable {
  String toJson() {
    return BankCardListDataMapper.ensureInitialized()
        .encodeJson<BankCardListData>(this as BankCardListData);
  }

  Map<String, dynamic> toMap() {
    return BankCardListDataMapper.ensureInitialized()
        .encodeMap<BankCardListData>(this as BankCardListData);
  }

  BankCardListDataCopyWith<BankCardListData, BankCardListData, BankCardListData>
      get copyWith =>
          _BankCardListDataCopyWithImpl<BankCardListData, BankCardListData>(
              this as BankCardListData, $identity, $identity);
  @override
  String toString() {
    return BankCardListDataMapper.ensureInitialized()
        .stringifyValue(this as BankCardListData);
  }

  @override
  bool operator ==(Object other) {
    return BankCardListDataMapper.ensureInitialized()
        .equalsValue(this as BankCardListData, other);
  }

  @override
  int get hashCode {
    return BankCardListDataMapper.ensureInitialized()
        .hashValue(this as BankCardListData);
  }
}

extension BankCardListDataValueCopy<$R, $Out>
    on ObjectCopyWith<$R, BankCardListData, $Out> {
  BankCardListDataCopyWith<$R, BankCardListData, $Out>
      get $asBankCardListData => $base
          .as((v, t, t2) => _BankCardListDataCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class BankCardListDataCopyWith<$R, $In extends BankCardListData, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  ListCopyWith<$R, BankCardInfo,
          BankCardInfoCopyWith<$R, BankCardInfo, BankCardInfo>>
      get userBankCardInfoRespList;
  $R call({int? bankCardMaxNum, List<BankCardInfo>? userBankCardInfoRespList});
  BankCardListDataCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(
      Then<$Out2, $R2> t);
}

class _BankCardListDataCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, BankCardListData, $Out>
    implements BankCardListDataCopyWith<$R, BankCardListData, $Out> {
  _BankCardListDataCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<BankCardListData> $mapper =
      BankCardListDataMapper.ensureInitialized();
  @override
  ListCopyWith<$R, BankCardInfo,
          BankCardInfoCopyWith<$R, BankCardInfo, BankCardInfo>>
      get userBankCardInfoRespList => ListCopyWith(
          $value.userBankCardInfoRespList,
          (v, t) => v.copyWith.$chain(t),
          (v) => call(userBankCardInfoRespList: v));
  @override
  $R call(
          {int? bankCardMaxNum,
          List<BankCardInfo>? userBankCardInfoRespList}) =>
      $apply(FieldCopyWithData({
        if (bankCardMaxNum != null) #bankCardMaxNum: bankCardMaxNum,
        if (userBankCardInfoRespList != null)
          #userBankCardInfoRespList: userBankCardInfoRespList
      }));
  @override
  BankCardListData $make(CopyWithData data) => BankCardListData(
      bankCardMaxNum: data.get(#bankCardMaxNum, or: $value.bankCardMaxNum),
      userBankCardInfoRespList: data.get(#userBankCardInfoRespList,
          or: $value.userBankCardInfoRespList));

  @override
  BankCardListDataCopyWith<$R2, BankCardListData, $Out2> $chain<$R2, $Out2>(
          Then<$Out2, $R2> t) =>
      _BankCardListDataCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class BankCardInfoMapper extends ClassMapperBase<BankCardInfo> {
  BankCardInfoMapper._();

  static BankCardInfoMapper? _instance;
  static BankCardInfoMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = BankCardInfoMapper._());
    }
    return _instance!;
  }

  @override
  final String id = 'BankCardInfo';

  static String? _$bankAccountCCI(BankCardInfo v) => v.bankAccountCCI;
  static const Field<BankCardInfo, String> _f$bankAccountCCI =
      Field('bankAccountCCI', _$bankAccountCCI, opt: true);
  static String _$bankCardNo(BankCardInfo v) => v.bankCardNo;
  static const Field<BankCardInfo, String> _f$bankCardNo =
      Field('bankCardNo', _$bankCardNo);
  static int _$bankId(BankCardInfo v) => v.bankId;
  static const Field<BankCardInfo, int> _f$bankId = Field('bankId', _$bankId);
  static String _$bankName(BankCardInfo v) => v.bankName;
  static const Field<BankCardInfo, String> _f$bankName =
      Field('bankName', _$bankName);
  static int? _$bankType(BankCardInfo v) => v.bankType;
  static const Field<BankCardInfo, int> _f$bankType =
      Field('bankType', _$bankType, opt: true);
  static String? _$bankTypeDesc(BankCardInfo v) => v.bankTypeDesc;
  static const Field<BankCardInfo, String> _f$bankTypeDesc =
      Field('bankTypeDesc', _$bankTypeDesc, opt: true);
  static String? _$holderIdCardNumber(BankCardInfo v) => v.holderIdCardNumber;
  static const Field<BankCardInfo, String> _f$holderIdCardNumber =
      Field('holderIdCardNumber', _$holderIdCardNumber, opt: true);
  static String? _$holderName(BankCardInfo v) => v.holderName;
  static const Field<BankCardInfo, String> _f$holderName =
      Field('holderName', _$holderName, opt: true);
  static int _$id(BankCardInfo v) => v.id;
  static const Field<BankCardInfo, int> _f$id = Field('id', _$id);
  static int _$priority(BankCardInfo v) => v.priority;
  static const Field<BankCardInfo, int> _f$priority =
      Field('priority', _$priority);

  @override
  final MappableFields<BankCardInfo> fields = const {
    #bankAccountCCI: _f$bankAccountCCI,
    #bankCardNo: _f$bankCardNo,
    #bankId: _f$bankId,
    #bankName: _f$bankName,
    #bankType: _f$bankType,
    #bankTypeDesc: _f$bankTypeDesc,
    #holderIdCardNumber: _f$holderIdCardNumber,
    #holderName: _f$holderName,
    #id: _f$id,
    #priority: _f$priority,
  };

  static BankCardInfo _instantiate(DecodingData data) {
    return BankCardInfo(
        bankAccountCCI: data.dec(_f$bankAccountCCI),
        bankCardNo: data.dec(_f$bankCardNo),
        bankId: data.dec(_f$bankId),
        bankName: data.dec(_f$bankName),
        bankType: data.dec(_f$bankType),
        bankTypeDesc: data.dec(_f$bankTypeDesc),
        holderIdCardNumber: data.dec(_f$holderIdCardNumber),
        holderName: data.dec(_f$holderName),
        id: data.dec(_f$id),
        priority: data.dec(_f$priority));
  }

  @override
  final Function instantiate = _instantiate;

  static BankCardInfo fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<BankCardInfo>(map);
  }

  static BankCardInfo fromJson(String json) {
    return ensureInitialized().decodeJson<BankCardInfo>(json);
  }
}

mixin BankCardInfoMappable {
  String toJson() {
    return BankCardInfoMapper.ensureInitialized()
        .encodeJson<BankCardInfo>(this as BankCardInfo);
  }

  Map<String, dynamic> toMap() {
    return BankCardInfoMapper.ensureInitialized()
        .encodeMap<BankCardInfo>(this as BankCardInfo);
  }

  BankCardInfoCopyWith<BankCardInfo, BankCardInfo, BankCardInfo> get copyWith =>
      _BankCardInfoCopyWithImpl<BankCardInfo, BankCardInfo>(
          this as BankCardInfo, $identity, $identity);
  @override
  String toString() {
    return BankCardInfoMapper.ensureInitialized()
        .stringifyValue(this as BankCardInfo);
  }

  @override
  bool operator ==(Object other) {
    return BankCardInfoMapper.ensureInitialized()
        .equalsValue(this as BankCardInfo, other);
  }

  @override
  int get hashCode {
    return BankCardInfoMapper.ensureInitialized()
        .hashValue(this as BankCardInfo);
  }
}

extension BankCardInfoValueCopy<$R, $Out>
    on ObjectCopyWith<$R, BankCardInfo, $Out> {
  BankCardInfoCopyWith<$R, BankCardInfo, $Out> get $asBankCardInfo =>
      $base.as((v, t, t2) => _BankCardInfoCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class BankCardInfoCopyWith<$R, $In extends BankCardInfo, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  $R call(
      {String? bankAccountCCI,
      String? bankCardNo,
      int? bankId,
      String? bankName,
      int? bankType,
      String? bankTypeDesc,
      String? holderIdCardNumber,
      String? holderName,
      int? id,
      int? priority});
  BankCardInfoCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(Then<$Out2, $R2> t);
}

class _BankCardInfoCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, BankCardInfo, $Out>
    implements BankCardInfoCopyWith<$R, BankCardInfo, $Out> {
  _BankCardInfoCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<BankCardInfo> $mapper =
      BankCardInfoMapper.ensureInitialized();
  @override
  $R call(
          {Object? bankAccountCCI = $none,
          String? bankCardNo,
          int? bankId,
          String? bankName,
          Object? bankType = $none,
          Object? bankTypeDesc = $none,
          Object? holderIdCardNumber = $none,
          Object? holderName = $none,
          int? id,
          int? priority}) =>
      $apply(FieldCopyWithData({
        if (bankAccountCCI != $none) #bankAccountCCI: bankAccountCCI,
        if (bankCardNo != null) #bankCardNo: bankCardNo,
        if (bankId != null) #bankId: bankId,
        if (bankName != null) #bankName: bankName,
        if (bankType != $none) #bankType: bankType,
        if (bankTypeDesc != $none) #bankTypeDesc: bankTypeDesc,
        if (holderIdCardNumber != $none)
          #holderIdCardNumber: holderIdCardNumber,
        if (holderName != $none) #holderName: holderName,
        if (id != null) #id: id,
        if (priority != null) #priority: priority
      }));
  @override
  BankCardInfo $make(CopyWithData data) => BankCardInfo(
      bankAccountCCI: data.get(#bankAccountCCI, or: $value.bankAccountCCI),
      bankCardNo: data.get(#bankCardNo, or: $value.bankCardNo),
      bankId: data.get(#bankId, or: $value.bankId),
      bankName: data.get(#bankName, or: $value.bankName),
      bankType: data.get(#bankType, or: $value.bankType),
      bankTypeDesc: data.get(#bankTypeDesc, or: $value.bankTypeDesc),
      holderIdCardNumber:
          data.get(#holderIdCardNumber, or: $value.holderIdCardNumber),
      holderName: data.get(#holderName, or: $value.holderName),
      id: data.get(#id, or: $value.id),
      priority: data.get(#priority, or: $value.priority));

  @override
  BankCardInfoCopyWith<$R2, BankCardInfo, $Out2> $chain<$R2, $Out2>(
          Then<$Out2, $R2> t) =>
      _BankCardInfoCopyWithImpl<$R2, $Out2>($value, $cast, t);
}
