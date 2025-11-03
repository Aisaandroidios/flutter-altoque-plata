// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, unnecessary_cast, override_on_non_overriding_member
// ignore_for_file: strict_raw_type, inference_failure_on_untyped_parameter

part of 'HomePageData.dart';

class HomePageDataMapper extends ClassMapperBase<HomePageData> {
  HomePageDataMapper._();

  static HomePageDataMapper? _instance;
  static HomePageDataMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = HomePageDataMapper._());
      HomePageDetailsMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'HomePageData';

  static int _$code(HomePageData v) => v.code;
  static const Field<HomePageData, int> _f$code = Field('code', _$code);
  static String _$msg(HomePageData v) => v.msg;
  static const Field<HomePageData, String> _f$msg = Field('msg', _$msg);
  static HomePageDetails? _$data(HomePageData v) => v.data;
  static const Field<HomePageData, HomePageDetails> _f$data =
      Field('data', _$data, opt: true);

  @override
  final MappableFields<HomePageData> fields = const {
    #code: _f$code,
    #msg: _f$msg,
    #data: _f$data,
  };

  static HomePageData _instantiate(DecodingData data) {
    return HomePageData(
        code: data.dec(_f$code),
        msg: data.dec(_f$msg),
        data: data.dec(_f$data));
  }

  @override
  final Function instantiate = _instantiate;

  static HomePageData fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<HomePageData>(map);
  }

  static HomePageData fromJson(String json) {
    return ensureInitialized().decodeJson<HomePageData>(json);
  }
}

mixin HomePageDataMappable {
  String toJson() {
    return HomePageDataMapper.ensureInitialized()
        .encodeJson<HomePageData>(this as HomePageData);
  }

  Map<String, dynamic> toMap() {
    return HomePageDataMapper.ensureInitialized()
        .encodeMap<HomePageData>(this as HomePageData);
  }

  HomePageDataCopyWith<HomePageData, HomePageData, HomePageData> get copyWith =>
      _HomePageDataCopyWithImpl<HomePageData, HomePageData>(
          this as HomePageData, $identity, $identity);
  @override
  String toString() {
    return HomePageDataMapper.ensureInitialized()
        .stringifyValue(this as HomePageData);
  }

  @override
  bool operator ==(Object other) {
    return HomePageDataMapper.ensureInitialized()
        .equalsValue(this as HomePageData, other);
  }

  @override
  int get hashCode {
    return HomePageDataMapper.ensureInitialized()
        .hashValue(this as HomePageData);
  }
}

extension HomePageDataValueCopy<$R, $Out>
    on ObjectCopyWith<$R, HomePageData, $Out> {
  HomePageDataCopyWith<$R, HomePageData, $Out> get $asHomePageData =>
      $base.as((v, t, t2) => _HomePageDataCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class HomePageDataCopyWith<$R, $In extends HomePageData, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  HomePageDetailsCopyWith<$R, HomePageDetails, HomePageDetails>? get data;
  $R call({int? code, String? msg, HomePageDetails? data});
  HomePageDataCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(Then<$Out2, $R2> t);
}

class _HomePageDataCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, HomePageData, $Out>
    implements HomePageDataCopyWith<$R, HomePageData, $Out> {
  _HomePageDataCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<HomePageData> $mapper =
      HomePageDataMapper.ensureInitialized();
  @override
  HomePageDetailsCopyWith<$R, HomePageDetails, HomePageDetails>? get data =>
      $value.data?.copyWith.$chain((v) => call(data: v));
  @override
  $R call({int? code, String? msg, Object? data = $none}) =>
      $apply(FieldCopyWithData({
        if (code != null) #code: code,
        if (msg != null) #msg: msg,
        if (data != $none) #data: data
      }));
  @override
  HomePageData $make(CopyWithData data) => HomePageData(
      code: data.get(#code, or: $value.code),
      msg: data.get(#msg, or: $value.msg),
      data: data.get(#data, or: $value.data));

  @override
  HomePageDataCopyWith<$R2, HomePageData, $Out2> $chain<$R2, $Out2>(
          Then<$Out2, $R2> t) =>
      _HomePageDataCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class HomePageDetailsMapper extends ClassMapperBase<HomePageDetails> {
  HomePageDetailsMapper._();

  static HomePageDetailsMapper? _instance;
  static HomePageDetailsMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = HomePageDetailsMapper._());
      NewUserViewDataMapper.ensureInitialized();
      OrderLockViewDataMapper.ensureInitialized();
      OrderProcessingViewDataMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'HomePageDetails';

  static String? _$couponsTitle(HomePageDetails v) => v.couponsTitle;
  static const Field<HomePageDetails, String> _f$couponsTitle =
      Field('couponsTitle', _$couponsTitle, opt: true);
  static bool? _$hasAvailableCoupons(HomePageDetails v) =>
      v.hasAvailableCoupons;
  static const Field<HomePageDetails, bool> _f$hasAvailableCoupons =
      Field('hasAvailableCoupons', _$hasAvailableCoupons, opt: true);
  static bool? _$isFadeProduct(HomePageDetails v) => v.isFadeProduct;
  static const Field<HomePageDetails, bool> _f$isFadeProduct =
      Field('isFadeProduct', _$isFadeProduct, opt: true);
  static NewUserViewData? _$newUserViewData(HomePageDetails v) =>
      v.newUserViewData;
  static const Field<HomePageDetails, NewUserViewData> _f$newUserViewData =
      Field('newUserViewData', _$newUserViewData, opt: true);
  static OrderLockViewData? _$orderLockViewData(HomePageDetails v) =>
      v.orderLockViewData;
  static const Field<HomePageDetails, OrderLockViewData> _f$orderLockViewData =
      Field('orderLockViewData', _$orderLockViewData, opt: true);
  static OrderProcessingViewData? _$orderProcessingViewData(
          HomePageDetails v) =>
      v.orderProcessingViewData;
  static const Field<HomePageDetails, OrderProcessingViewData>
      _f$orderProcessingViewData =
      Field('orderProcessingViewData', _$orderProcessingViewData, opt: true);
  static int? _$toView(HomePageDetails v) => v.toView;
  static const Field<HomePageDetails, int> _f$toView =
      Field('toView', _$toView, opt: true);

  @override
  final MappableFields<HomePageDetails> fields = const {
    #couponsTitle: _f$couponsTitle,
    #hasAvailableCoupons: _f$hasAvailableCoupons,
    #isFadeProduct: _f$isFadeProduct,
    #newUserViewData: _f$newUserViewData,
    #orderLockViewData: _f$orderLockViewData,
    #orderProcessingViewData: _f$orderProcessingViewData,
    #toView: _f$toView,
  };

  static HomePageDetails _instantiate(DecodingData data) {
    return HomePageDetails(
        couponsTitle: data.dec(_f$couponsTitle),
        hasAvailableCoupons: data.dec(_f$hasAvailableCoupons),
        isFadeProduct: data.dec(_f$isFadeProduct),
        newUserViewData: data.dec(_f$newUserViewData),
        orderLockViewData: data.dec(_f$orderLockViewData),
        orderProcessingViewData: data.dec(_f$orderProcessingViewData),
        toView: data.dec(_f$toView));
  }

  @override
  final Function instantiate = _instantiate;

  static HomePageDetails fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<HomePageDetails>(map);
  }

  static HomePageDetails fromJson(String json) {
    return ensureInitialized().decodeJson<HomePageDetails>(json);
  }
}

mixin HomePageDetailsMappable {
  String toJson() {
    return HomePageDetailsMapper.ensureInitialized()
        .encodeJson<HomePageDetails>(this as HomePageDetails);
  }

  Map<String, dynamic> toMap() {
    return HomePageDetailsMapper.ensureInitialized()
        .encodeMap<HomePageDetails>(this as HomePageDetails);
  }

  HomePageDetailsCopyWith<HomePageDetails, HomePageDetails, HomePageDetails>
      get copyWith =>
          _HomePageDetailsCopyWithImpl<HomePageDetails, HomePageDetails>(
              this as HomePageDetails, $identity, $identity);
  @override
  String toString() {
    return HomePageDetailsMapper.ensureInitialized()
        .stringifyValue(this as HomePageDetails);
  }

  @override
  bool operator ==(Object other) {
    return HomePageDetailsMapper.ensureInitialized()
        .equalsValue(this as HomePageDetails, other);
  }

  @override
  int get hashCode {
    return HomePageDetailsMapper.ensureInitialized()
        .hashValue(this as HomePageDetails);
  }
}

extension HomePageDetailsValueCopy<$R, $Out>
    on ObjectCopyWith<$R, HomePageDetails, $Out> {
  HomePageDetailsCopyWith<$R, HomePageDetails, $Out> get $asHomePageDetails =>
      $base.as((v, t, t2) => _HomePageDetailsCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class HomePageDetailsCopyWith<$R, $In extends HomePageDetails, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  NewUserViewDataCopyWith<$R, NewUserViewData, NewUserViewData>?
      get newUserViewData;
  OrderLockViewDataCopyWith<$R, OrderLockViewData, OrderLockViewData>?
      get orderLockViewData;
  OrderProcessingViewDataCopyWith<$R, OrderProcessingViewData,
      OrderProcessingViewData>? get orderProcessingViewData;
  $R call(
      {String? couponsTitle,
      bool? hasAvailableCoupons,
      bool? isFadeProduct,
      NewUserViewData? newUserViewData,
      OrderLockViewData? orderLockViewData,
      OrderProcessingViewData? orderProcessingViewData,
      int? toView});
  HomePageDetailsCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(
      Then<$Out2, $R2> t);
}

class _HomePageDetailsCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, HomePageDetails, $Out>
    implements HomePageDetailsCopyWith<$R, HomePageDetails, $Out> {
  _HomePageDetailsCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<HomePageDetails> $mapper =
      HomePageDetailsMapper.ensureInitialized();
  @override
  NewUserViewDataCopyWith<$R, NewUserViewData, NewUserViewData>?
      get newUserViewData => $value.newUserViewData?.copyWith
          .$chain((v) => call(newUserViewData: v));
  @override
  OrderLockViewDataCopyWith<$R, OrderLockViewData, OrderLockViewData>?
      get orderLockViewData => $value.orderLockViewData?.copyWith
          .$chain((v) => call(orderLockViewData: v));
  @override
  OrderProcessingViewDataCopyWith<$R, OrderProcessingViewData,
          OrderProcessingViewData>?
      get orderProcessingViewData => $value.orderProcessingViewData?.copyWith
          .$chain((v) => call(orderProcessingViewData: v));
  @override
  $R call(
          {Object? couponsTitle = $none,
          Object? hasAvailableCoupons = $none,
          Object? isFadeProduct = $none,
          Object? newUserViewData = $none,
          Object? orderLockViewData = $none,
          Object? orderProcessingViewData = $none,
          Object? toView = $none}) =>
      $apply(FieldCopyWithData({
        if (couponsTitle != $none) #couponsTitle: couponsTitle,
        if (hasAvailableCoupons != $none)
          #hasAvailableCoupons: hasAvailableCoupons,
        if (isFadeProduct != $none) #isFadeProduct: isFadeProduct,
        if (newUserViewData != $none) #newUserViewData: newUserViewData,
        if (orderLockViewData != $none) #orderLockViewData: orderLockViewData,
        if (orderProcessingViewData != $none)
          #orderProcessingViewData: orderProcessingViewData,
        if (toView != $none) #toView: toView
      }));
  @override
  HomePageDetails $make(CopyWithData data) => HomePageDetails(
      couponsTitle: data.get(#couponsTitle, or: $value.couponsTitle),
      hasAvailableCoupons:
          data.get(#hasAvailableCoupons, or: $value.hasAvailableCoupons),
      isFadeProduct: data.get(#isFadeProduct, or: $value.isFadeProduct),
      newUserViewData: data.get(#newUserViewData, or: $value.newUserViewData),
      orderLockViewData:
          data.get(#orderLockViewData, or: $value.orderLockViewData),
      orderProcessingViewData: data.get(#orderProcessingViewData,
          or: $value.orderProcessingViewData),
      toView: data.get(#toView, or: $value.toView));

  @override
  HomePageDetailsCopyWith<$R2, HomePageDetails, $Out2> $chain<$R2, $Out2>(
          Then<$Out2, $R2> t) =>
      _HomePageDetailsCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class NewUserViewDataMapper extends ClassMapperBase<NewUserViewData> {
  NewUserViewDataMapper._();

  static NewUserViewDataMapper? _instance;
  static NewUserViewDataMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = NewUserViewDataMapper._());
      ProductMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'NewUserViewData';

  static List<Product>? _$lockProductList(NewUserViewData v) =>
      v.lockProductList;
  static const Field<NewUserViewData, List<Product>> _f$lockProductList =
      Field('lockProductList', _$lockProductList, opt: true);
  static int? _$maxLoanAmount(NewUserViewData v) => v.maxLoanAmount;
  static const Field<NewUserViewData, int> _f$maxLoanAmount =
      Field('maxLoanAmount', _$maxLoanAmount, opt: true);

  @override
  final MappableFields<NewUserViewData> fields = const {
    #lockProductList: _f$lockProductList,
    #maxLoanAmount: _f$maxLoanAmount,
  };

  static NewUserViewData _instantiate(DecodingData data) {
    return NewUserViewData(
        lockProductList: data.dec(_f$lockProductList),
        maxLoanAmount: data.dec(_f$maxLoanAmount));
  }

  @override
  final Function instantiate = _instantiate;

  static NewUserViewData fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<NewUserViewData>(map);
  }

  static NewUserViewData fromJson(String json) {
    return ensureInitialized().decodeJson<NewUserViewData>(json);
  }
}

mixin NewUserViewDataMappable {
  String toJson() {
    return NewUserViewDataMapper.ensureInitialized()
        .encodeJson<NewUserViewData>(this as NewUserViewData);
  }

  Map<String, dynamic> toMap() {
    return NewUserViewDataMapper.ensureInitialized()
        .encodeMap<NewUserViewData>(this as NewUserViewData);
  }

  NewUserViewDataCopyWith<NewUserViewData, NewUserViewData, NewUserViewData>
      get copyWith =>
          _NewUserViewDataCopyWithImpl<NewUserViewData, NewUserViewData>(
              this as NewUserViewData, $identity, $identity);
  @override
  String toString() {
    return NewUserViewDataMapper.ensureInitialized()
        .stringifyValue(this as NewUserViewData);
  }

  @override
  bool operator ==(Object other) {
    return NewUserViewDataMapper.ensureInitialized()
        .equalsValue(this as NewUserViewData, other);
  }

  @override
  int get hashCode {
    return NewUserViewDataMapper.ensureInitialized()
        .hashValue(this as NewUserViewData);
  }
}

extension NewUserViewDataValueCopy<$R, $Out>
    on ObjectCopyWith<$R, NewUserViewData, $Out> {
  NewUserViewDataCopyWith<$R, NewUserViewData, $Out> get $asNewUserViewData =>
      $base.as((v, t, t2) => _NewUserViewDataCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class NewUserViewDataCopyWith<$R, $In extends NewUserViewData, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  ListCopyWith<$R, Product, ProductCopyWith<$R, Product, Product>>?
      get lockProductList;
  $R call({List<Product>? lockProductList, int? maxLoanAmount});
  NewUserViewDataCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(
      Then<$Out2, $R2> t);
}

class _NewUserViewDataCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, NewUserViewData, $Out>
    implements NewUserViewDataCopyWith<$R, NewUserViewData, $Out> {
  _NewUserViewDataCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<NewUserViewData> $mapper =
      NewUserViewDataMapper.ensureInitialized();
  @override
  ListCopyWith<$R, Product, ProductCopyWith<$R, Product, Product>>?
      get lockProductList => $value.lockProductList != null
          ? ListCopyWith($value.lockProductList!,
              (v, t) => v.copyWith.$chain(t), (v) => call(lockProductList: v))
          : null;
  @override
  $R call({Object? lockProductList = $none, Object? maxLoanAmount = $none}) =>
      $apply(FieldCopyWithData({
        if (lockProductList != $none) #lockProductList: lockProductList,
        if (maxLoanAmount != $none) #maxLoanAmount: maxLoanAmount
      }));
  @override
  NewUserViewData $make(CopyWithData data) => NewUserViewData(
      lockProductList: data.get(#lockProductList, or: $value.lockProductList),
      maxLoanAmount: data.get(#maxLoanAmount, or: $value.maxLoanAmount));

  @override
  NewUserViewDataCopyWith<$R2, NewUserViewData, $Out2> $chain<$R2, $Out2>(
          Then<$Out2, $R2> t) =>
      _NewUserViewDataCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class ProductMapper extends ClassMapperBase<Product> {
  ProductMapper._();

  static ProductMapper? _instance;
  static ProductMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = ProductMapper._());
    }
    return _instance!;
  }

  @override
  final String id = 'Product';

  static int? _$actualToAccount(Product v) => v.actualToAccount;
  static const Field<Product, int> _f$actualToAccount =
      Field('actualToAccount', _$actualToAccount, opt: true);
  static String? _$appOrderId(Product v) => v.appOrderId;
  static const Field<Product, String> _f$appOrderId =
      Field('appOrderId', _$appOrderId, opt: true);
  static int? _$customerLevelUnlock(Product v) => v.customerLevelUnlock;
  static const Field<Product, int> _f$customerLevelUnlock =
      Field('customerLevelUnlock', _$customerLevelUnlock, opt: true);
  static double? _$dailyInterestRateFrom(Product v) => v.dailyInterestRateFrom;
  static const Field<Product, double> _f$dailyInterestRateFrom =
      Field('dailyInterestRateFrom', _$dailyInterestRateFrom, opt: true);
  static double? _$dailyInterestRateTo(Product v) => v.dailyInterestRateTo;
  static const Field<Product, double> _f$dailyInterestRateTo =
      Field('dailyInterestRateTo', _$dailyInterestRateTo, opt: true);
  static int? _$daysPerTermFrom(Product v) => v.daysPerTermFrom;
  static const Field<Product, int> _f$daysPerTermFrom =
      Field('daysPerTermFrom', _$daysPerTermFrom, opt: true);
  static int? _$daysPerTermTo(Product v) => v.daysPerTermTo;
  static const Field<Product, int> _f$daysPerTermTo =
      Field('daysPerTermTo', _$daysPerTermTo, opt: true);
  static String? _$dueDate(Product v) => v.dueDate;
  static const Field<Product, String> _f$dueDate =
      Field('dueDate', _$dueDate, opt: true);
  static int? _$loanLimitFrom(Product v) => v.loanLimitFrom;
  static const Field<Product, int> _f$loanLimitFrom =
      Field('loanLimitFrom', _$loanLimitFrom, opt: true);
  static int? _$loanLimitTo(Product v) => v.loanLimitTo;
  static const Field<Product, int> _f$loanLimitTo =
      Field('loanLimitTo', _$loanLimitTo, opt: true);
  static num _$productAccount(Product v) => v.productAccount;
  static const Field<Product, num> _f$productAccount =
      Field('productAccount', _$productAccount);
  static String? _$productCode(Product v) => v.productCode;
  static const Field<Product, String> _f$productCode =
      Field('productCode', _$productCode, opt: true);
  static int? _$productInterest(Product v) => v.productInterest;
  static const Field<Product, int> _f$productInterest =
      Field('productInterest', _$productInterest, opt: true);
  static int? _$productLevel(Product v) => v.productLevel;
  static const Field<Product, int> _f$productLevel =
      Field('productLevel', _$productLevel, opt: true);
  static String? _$productLogo(Product v) => v.productLogo;
  static const Field<Product, String> _f$productLogo =
      Field('productLogo', _$productLogo, opt: true);
  static String? _$productName(Product v) => v.productName;
  static const Field<Product, String> _f$productName =
      Field('productName', _$productName, opt: true);
  static int? _$productStatus(Product v) => v.productStatus;
  static const Field<Product, int> _f$productStatus =
      Field('productStatus', _$productStatus, opt: true);
  static int? _$serviceFee(Product v) => v.serviceFee;
  static const Field<Product, int> _f$serviceFee =
      Field('serviceFee', _$serviceFee, opt: true);
  static int? _$totalServiceDays(Product v) => v.totalServiceDays;
  static const Field<Product, int> _f$totalServiceDays =
      Field('totalServiceDays', _$totalServiceDays, opt: true);
  static bool _$isSelected(Product v) => v.isSelected;
  static const Field<Product, bool> _f$isSelected =
      Field('isSelected', _$isSelected, opt: true, def: false);

  @override
  final MappableFields<Product> fields = const {
    #actualToAccount: _f$actualToAccount,
    #appOrderId: _f$appOrderId,
    #customerLevelUnlock: _f$customerLevelUnlock,
    #dailyInterestRateFrom: _f$dailyInterestRateFrom,
    #dailyInterestRateTo: _f$dailyInterestRateTo,
    #daysPerTermFrom: _f$daysPerTermFrom,
    #daysPerTermTo: _f$daysPerTermTo,
    #dueDate: _f$dueDate,
    #loanLimitFrom: _f$loanLimitFrom,
    #loanLimitTo: _f$loanLimitTo,
    #productAccount: _f$productAccount,
    #productCode: _f$productCode,
    #productInterest: _f$productInterest,
    #productLevel: _f$productLevel,
    #productLogo: _f$productLogo,
    #productName: _f$productName,
    #productStatus: _f$productStatus,
    #serviceFee: _f$serviceFee,
    #totalServiceDays: _f$totalServiceDays,
    #isSelected: _f$isSelected,
  };

  static Product _instantiate(DecodingData data) {
    return Product(
        actualToAccount: data.dec(_f$actualToAccount),
        appOrderId: data.dec(_f$appOrderId),
        customerLevelUnlock: data.dec(_f$customerLevelUnlock),
        dailyInterestRateFrom: data.dec(_f$dailyInterestRateFrom),
        dailyInterestRateTo: data.dec(_f$dailyInterestRateTo),
        daysPerTermFrom: data.dec(_f$daysPerTermFrom),
        daysPerTermTo: data.dec(_f$daysPerTermTo),
        dueDate: data.dec(_f$dueDate),
        loanLimitFrom: data.dec(_f$loanLimitFrom),
        loanLimitTo: data.dec(_f$loanLimitTo),
        productAccount: data.dec(_f$productAccount),
        productCode: data.dec(_f$productCode),
        productInterest: data.dec(_f$productInterest),
        productLevel: data.dec(_f$productLevel),
        productLogo: data.dec(_f$productLogo),
        productName: data.dec(_f$productName),
        productStatus: data.dec(_f$productStatus),
        serviceFee: data.dec(_f$serviceFee),
        totalServiceDays: data.dec(_f$totalServiceDays),
        isSelected: data.dec(_f$isSelected));
  }

  @override
  final Function instantiate = _instantiate;

  static Product fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<Product>(map);
  }

  static Product fromJson(String json) {
    return ensureInitialized().decodeJson<Product>(json);
  }
}

mixin ProductMappable {
  String toJson() {
    return ProductMapper.ensureInitialized()
        .encodeJson<Product>(this as Product);
  }

  Map<String, dynamic> toMap() {
    return ProductMapper.ensureInitialized()
        .encodeMap<Product>(this as Product);
  }

  ProductCopyWith<Product, Product, Product> get copyWith =>
      _ProductCopyWithImpl<Product, Product>(
          this as Product, $identity, $identity);
  @override
  String toString() {
    return ProductMapper.ensureInitialized().stringifyValue(this as Product);
  }

  @override
  bool operator ==(Object other) {
    return ProductMapper.ensureInitialized()
        .equalsValue(this as Product, other);
  }

  @override
  int get hashCode {
    return ProductMapper.ensureInitialized().hashValue(this as Product);
  }
}

extension ProductValueCopy<$R, $Out> on ObjectCopyWith<$R, Product, $Out> {
  ProductCopyWith<$R, Product, $Out> get $asProduct =>
      $base.as((v, t, t2) => _ProductCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class ProductCopyWith<$R, $In extends Product, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  $R call(
      {int? actualToAccount,
      String? appOrderId,
      int? customerLevelUnlock,
      double? dailyInterestRateFrom,
      double? dailyInterestRateTo,
      int? daysPerTermFrom,
      int? daysPerTermTo,
      String? dueDate,
      int? loanLimitFrom,
      int? loanLimitTo,
      num? productAccount,
      String? productCode,
      int? productInterest,
      int? productLevel,
      String? productLogo,
      String? productName,
      int? productStatus,
      int? serviceFee,
      int? totalServiceDays,
      bool? isSelected});
  ProductCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(Then<$Out2, $R2> t);
}

class _ProductCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, Product, $Out>
    implements ProductCopyWith<$R, Product, $Out> {
  _ProductCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<Product> $mapper =
      ProductMapper.ensureInitialized();
  @override
  $R call(
          {Object? actualToAccount = $none,
          Object? appOrderId = $none,
          Object? customerLevelUnlock = $none,
          Object? dailyInterestRateFrom = $none,
          Object? dailyInterestRateTo = $none,
          Object? daysPerTermFrom = $none,
          Object? daysPerTermTo = $none,
          Object? dueDate = $none,
          Object? loanLimitFrom = $none,
          Object? loanLimitTo = $none,
          num? productAccount,
          Object? productCode = $none,
          Object? productInterest = $none,
          Object? productLevel = $none,
          Object? productLogo = $none,
          Object? productName = $none,
          Object? productStatus = $none,
          Object? serviceFee = $none,
          Object? totalServiceDays = $none,
          bool? isSelected}) =>
      $apply(FieldCopyWithData({
        if (actualToAccount != $none) #actualToAccount: actualToAccount,
        if (appOrderId != $none) #appOrderId: appOrderId,
        if (customerLevelUnlock != $none)
          #customerLevelUnlock: customerLevelUnlock,
        if (dailyInterestRateFrom != $none)
          #dailyInterestRateFrom: dailyInterestRateFrom,
        if (dailyInterestRateTo != $none)
          #dailyInterestRateTo: dailyInterestRateTo,
        if (daysPerTermFrom != $none) #daysPerTermFrom: daysPerTermFrom,
        if (daysPerTermTo != $none) #daysPerTermTo: daysPerTermTo,
        if (dueDate != $none) #dueDate: dueDate,
        if (loanLimitFrom != $none) #loanLimitFrom: loanLimitFrom,
        if (loanLimitTo != $none) #loanLimitTo: loanLimitTo,
        if (productAccount != null) #productAccount: productAccount,
        if (productCode != $none) #productCode: productCode,
        if (productInterest != $none) #productInterest: productInterest,
        if (productLevel != $none) #productLevel: productLevel,
        if (productLogo != $none) #productLogo: productLogo,
        if (productName != $none) #productName: productName,
        if (productStatus != $none) #productStatus: productStatus,
        if (serviceFee != $none) #serviceFee: serviceFee,
        if (totalServiceDays != $none) #totalServiceDays: totalServiceDays,
        if (isSelected != null) #isSelected: isSelected
      }));
  @override
  Product $make(CopyWithData data) => Product(
      actualToAccount: data.get(#actualToAccount, or: $value.actualToAccount),
      appOrderId: data.get(#appOrderId, or: $value.appOrderId),
      customerLevelUnlock:
          data.get(#customerLevelUnlock, or: $value.customerLevelUnlock),
      dailyInterestRateFrom:
          data.get(#dailyInterestRateFrom, or: $value.dailyInterestRateFrom),
      dailyInterestRateTo:
          data.get(#dailyInterestRateTo, or: $value.dailyInterestRateTo),
      daysPerTermFrom: data.get(#daysPerTermFrom, or: $value.daysPerTermFrom),
      daysPerTermTo: data.get(#daysPerTermTo, or: $value.daysPerTermTo),
      dueDate: data.get(#dueDate, or: $value.dueDate),
      loanLimitFrom: data.get(#loanLimitFrom, or: $value.loanLimitFrom),
      loanLimitTo: data.get(#loanLimitTo, or: $value.loanLimitTo),
      productAccount: data.get(#productAccount, or: $value.productAccount),
      productCode: data.get(#productCode, or: $value.productCode),
      productInterest: data.get(#productInterest, or: $value.productInterest),
      productLevel: data.get(#productLevel, or: $value.productLevel),
      productLogo: data.get(#productLogo, or: $value.productLogo),
      productName: data.get(#productName, or: $value.productName),
      productStatus: data.get(#productStatus, or: $value.productStatus),
      serviceFee: data.get(#serviceFee, or: $value.serviceFee),
      totalServiceDays:
          data.get(#totalServiceDays, or: $value.totalServiceDays),
      isSelected: data.get(#isSelected, or: $value.isSelected));

  @override
  ProductCopyWith<$R2, Product, $Out2> $chain<$R2, $Out2>(Then<$Out2, $R2> t) =>
      _ProductCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class OrderLockViewDataMapper extends ClassMapperBase<OrderLockViewData> {
  OrderLockViewDataMapper._();

  static OrderLockViewDataMapper? _instance;
  static OrderLockViewDataMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = OrderLockViewDataMapper._());
      ConfirmDataMapper.ensureInitialized();
      LockGroupOrderMapper.ensureInitialized();
      ProductMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'OrderLockViewData';

  static int? _$allLockProductAccount(OrderLockViewData v) =>
      v.allLockProductAccount;
  static const Field<OrderLockViewData, int> _f$allLockProductAccount =
      Field('allLockProductAccount', _$allLockProductAccount, opt: true);
  static ConfirmData? _$confirmData(OrderLockViewData v) => v.confirmData;
  static const Field<OrderLockViewData, ConfirmData> _f$confirmData =
      Field('confirmData', _$confirmData, opt: true);
  static List<LockGroupOrder>? _$lockGroupOrder(OrderLockViewData v) =>
      v.lockGroupOrder;
  static const Field<OrderLockViewData, List<LockGroupOrder>>
      _f$lockGroupOrder = Field('lockGroupOrder', _$lockGroupOrder, opt: true);
  static List<Product>? _$lockProductList(OrderLockViewData v) =>
      v.lockProductList;
  static const Field<OrderLockViewData, List<Product>> _f$lockProductList =
      Field('lockProductList', _$lockProductList, opt: true);

  @override
  final MappableFields<OrderLockViewData> fields = const {
    #allLockProductAccount: _f$allLockProductAccount,
    #confirmData: _f$confirmData,
    #lockGroupOrder: _f$lockGroupOrder,
    #lockProductList: _f$lockProductList,
  };

  static OrderLockViewData _instantiate(DecodingData data) {
    return OrderLockViewData(
        allLockProductAccount: data.dec(_f$allLockProductAccount),
        confirmData: data.dec(_f$confirmData),
        lockGroupOrder: data.dec(_f$lockGroupOrder),
        lockProductList: data.dec(_f$lockProductList));
  }

  @override
  final Function instantiate = _instantiate;

  static OrderLockViewData fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<OrderLockViewData>(map);
  }

  static OrderLockViewData fromJson(String json) {
    return ensureInitialized().decodeJson<OrderLockViewData>(json);
  }
}

mixin OrderLockViewDataMappable {
  String toJson() {
    return OrderLockViewDataMapper.ensureInitialized()
        .encodeJson<OrderLockViewData>(this as OrderLockViewData);
  }

  Map<String, dynamic> toMap() {
    return OrderLockViewDataMapper.ensureInitialized()
        .encodeMap<OrderLockViewData>(this as OrderLockViewData);
  }

  OrderLockViewDataCopyWith<OrderLockViewData, OrderLockViewData,
          OrderLockViewData>
      get copyWith =>
          _OrderLockViewDataCopyWithImpl<OrderLockViewData, OrderLockViewData>(
              this as OrderLockViewData, $identity, $identity);
  @override
  String toString() {
    return OrderLockViewDataMapper.ensureInitialized()
        .stringifyValue(this as OrderLockViewData);
  }

  @override
  bool operator ==(Object other) {
    return OrderLockViewDataMapper.ensureInitialized()
        .equalsValue(this as OrderLockViewData, other);
  }

  @override
  int get hashCode {
    return OrderLockViewDataMapper.ensureInitialized()
        .hashValue(this as OrderLockViewData);
  }
}

extension OrderLockViewDataValueCopy<$R, $Out>
    on ObjectCopyWith<$R, OrderLockViewData, $Out> {
  OrderLockViewDataCopyWith<$R, OrderLockViewData, $Out>
      get $asOrderLockViewData => $base
          .as((v, t, t2) => _OrderLockViewDataCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class OrderLockViewDataCopyWith<$R, $In extends OrderLockViewData,
    $Out> implements ClassCopyWith<$R, $In, $Out> {
  ConfirmDataCopyWith<$R, ConfirmData, ConfirmData>? get confirmData;
  ListCopyWith<$R, LockGroupOrder,
          LockGroupOrderCopyWith<$R, LockGroupOrder, LockGroupOrder>>?
      get lockGroupOrder;
  ListCopyWith<$R, Product, ProductCopyWith<$R, Product, Product>>?
      get lockProductList;
  $R call(
      {int? allLockProductAccount,
      ConfirmData? confirmData,
      List<LockGroupOrder>? lockGroupOrder,
      List<Product>? lockProductList});
  OrderLockViewDataCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(
      Then<$Out2, $R2> t);
}

class _OrderLockViewDataCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, OrderLockViewData, $Out>
    implements OrderLockViewDataCopyWith<$R, OrderLockViewData, $Out> {
  _OrderLockViewDataCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<OrderLockViewData> $mapper =
      OrderLockViewDataMapper.ensureInitialized();
  @override
  ConfirmDataCopyWith<$R, ConfirmData, ConfirmData>? get confirmData =>
      $value.confirmData?.copyWith.$chain((v) => call(confirmData: v));
  @override
  ListCopyWith<$R, LockGroupOrder,
          LockGroupOrderCopyWith<$R, LockGroupOrder, LockGroupOrder>>?
      get lockGroupOrder => $value.lockGroupOrder != null
          ? ListCopyWith($value.lockGroupOrder!, (v, t) => v.copyWith.$chain(t),
              (v) => call(lockGroupOrder: v))
          : null;
  @override
  ListCopyWith<$R, Product, ProductCopyWith<$R, Product, Product>>?
      get lockProductList => $value.lockProductList != null
          ? ListCopyWith($value.lockProductList!,
              (v, t) => v.copyWith.$chain(t), (v) => call(lockProductList: v))
          : null;
  @override
  $R call(
          {Object? allLockProductAccount = $none,
          Object? confirmData = $none,
          Object? lockGroupOrder = $none,
          Object? lockProductList = $none}) =>
      $apply(FieldCopyWithData({
        if (allLockProductAccount != $none)
          #allLockProductAccount: allLockProductAccount,
        if (confirmData != $none) #confirmData: confirmData,
        if (lockGroupOrder != $none) #lockGroupOrder: lockGroupOrder,
        if (lockProductList != $none) #lockProductList: lockProductList
      }));
  @override
  OrderLockViewData $make(CopyWithData data) => OrderLockViewData(
      allLockProductAccount:
          data.get(#allLockProductAccount, or: $value.allLockProductAccount),
      confirmData: data.get(#confirmData, or: $value.confirmData),
      lockGroupOrder: data.get(#lockGroupOrder, or: $value.lockGroupOrder),
      lockProductList: data.get(#lockProductList, or: $value.lockProductList));

  @override
  OrderLockViewDataCopyWith<$R2, OrderLockViewData, $Out2> $chain<$R2, $Out2>(
          Then<$Out2, $R2> t) =>
      _OrderLockViewDataCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class ConfirmDataMapper extends ClassMapperBase<ConfirmData> {
  ConfirmDataMapper._();

  static ConfirmDataMapper? _instance;
  static ConfirmDataMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = ConfirmDataMapper._());
      ProductMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'ConfirmData';

  static int? _$actualToAccountMoney(ConfirmData v) => v.actualToAccountMoney;
  static const Field<ConfirmData, int> _f$actualToAccountMoney =
      Field('actualToAccountMoney', _$actualToAccountMoney, opt: true);
  static String? _$autoConfirmTips(ConfirmData v) => v.autoConfirmTips;
  static const Field<ConfirmData, String> _f$autoConfirmTips =
      Field('autoConfirmTips', _$autoConfirmTips, opt: true);
  static int? _$autoLoan(ConfirmData v) => v.autoLoan;
  static const Field<ConfirmData, int> _f$autoLoan =
      Field('autoLoan', _$autoLoan, opt: true);
  static int? _$bankCardId(ConfirmData v) => v.bankCardId;
  static const Field<ConfirmData, int> _f$bankCardId =
      Field('bankCardId', _$bankCardId, opt: true);
  static String? _$bankCardName(ConfirmData v) => v.bankCardName;
  static const Field<ConfirmData, String> _f$bankCardName =
      Field('bankCardName', _$bankCardName, opt: true);
  static String? _$bankCardNo(ConfirmData v) => v.bankCardNo;
  static const Field<ConfirmData, String> _f$bankCardNo =
      Field('bankCardNo', _$bankCardNo, opt: true);
  static String? _$bankCardType(ConfirmData v) => v.bankCardType;
  static const Field<ConfirmData, String> _f$bankCardType =
      Field('bankCardType', _$bankCardType, opt: true);
  static int? _$cancelAutoConfirmSwitch(ConfirmData v) =>
      v.cancelAutoConfirmSwitch;
  static const Field<ConfirmData, int> _f$cancelAutoConfirmSwitch =
      Field('cancelAutoConfirmSwitch', _$cancelAutoConfirmSwitch, opt: true);
  static int? _$countDownTime(ConfirmData v) => v.countDownTime;
  static const Field<ConfirmData, int> _f$countDownTime =
      Field('countDownTime', _$countDownTime, opt: true);
  static List<Product>? _$list(ConfirmData v) => v.list;
  static const Field<ConfirmData, List<Product>> _f$list =
      Field('list', _$list, opt: true);
  static int? _$loanAmount(ConfirmData v) => v.loanAmount;
  static const Field<ConfirmData, int> _f$loanAmount =
      Field('loanAmount', _$loanAmount, opt: true);
  static String? _$payDate(ConfirmData v) => v.payDate;
  static const Field<ConfirmData, String> _f$payDate =
      Field('payDate', _$payDate, opt: true);
  static int? _$rent(ConfirmData v) => v.rent;
  static const Field<ConfirmData, int> _f$rent =
      Field('rent', _$rent, opt: true);
  static String? _$repayDate(ConfirmData v) => v.repayDate;
  static const Field<ConfirmData, String> _f$repayDate =
      Field('repayDate', _$repayDate, opt: true);
  static int? _$serviceFee(ConfirmData v) => v.serviceFee;
  static const Field<ConfirmData, int> _f$serviceFee =
      Field('serviceFee', _$serviceFee, opt: true);

  @override
  final MappableFields<ConfirmData> fields = const {
    #actualToAccountMoney: _f$actualToAccountMoney,
    #autoConfirmTips: _f$autoConfirmTips,
    #autoLoan: _f$autoLoan,
    #bankCardId: _f$bankCardId,
    #bankCardName: _f$bankCardName,
    #bankCardNo: _f$bankCardNo,
    #bankCardType: _f$bankCardType,
    #cancelAutoConfirmSwitch: _f$cancelAutoConfirmSwitch,
    #countDownTime: _f$countDownTime,
    #list: _f$list,
    #loanAmount: _f$loanAmount,
    #payDate: _f$payDate,
    #rent: _f$rent,
    #repayDate: _f$repayDate,
    #serviceFee: _f$serviceFee,
  };

  static ConfirmData _instantiate(DecodingData data) {
    return ConfirmData(
        actualToAccountMoney: data.dec(_f$actualToAccountMoney),
        autoConfirmTips: data.dec(_f$autoConfirmTips),
        autoLoan: data.dec(_f$autoLoan),
        bankCardId: data.dec(_f$bankCardId),
        bankCardName: data.dec(_f$bankCardName),
        bankCardNo: data.dec(_f$bankCardNo),
        bankCardType: data.dec(_f$bankCardType),
        cancelAutoConfirmSwitch: data.dec(_f$cancelAutoConfirmSwitch),
        countDownTime: data.dec(_f$countDownTime),
        list: data.dec(_f$list),
        loanAmount: data.dec(_f$loanAmount),
        payDate: data.dec(_f$payDate),
        rent: data.dec(_f$rent),
        repayDate: data.dec(_f$repayDate),
        serviceFee: data.dec(_f$serviceFee));
  }

  @override
  final Function instantiate = _instantiate;

  static ConfirmData fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<ConfirmData>(map);
  }

  static ConfirmData fromJson(String json) {
    return ensureInitialized().decodeJson<ConfirmData>(json);
  }
}

mixin ConfirmDataMappable {
  String toJson() {
    return ConfirmDataMapper.ensureInitialized()
        .encodeJson<ConfirmData>(this as ConfirmData);
  }

  Map<String, dynamic> toMap() {
    return ConfirmDataMapper.ensureInitialized()
        .encodeMap<ConfirmData>(this as ConfirmData);
  }

  ConfirmDataCopyWith<ConfirmData, ConfirmData, ConfirmData> get copyWith =>
      _ConfirmDataCopyWithImpl<ConfirmData, ConfirmData>(
          this as ConfirmData, $identity, $identity);
  @override
  String toString() {
    return ConfirmDataMapper.ensureInitialized()
        .stringifyValue(this as ConfirmData);
  }

  @override
  bool operator ==(Object other) {
    return ConfirmDataMapper.ensureInitialized()
        .equalsValue(this as ConfirmData, other);
  }

  @override
  int get hashCode {
    return ConfirmDataMapper.ensureInitialized().hashValue(this as ConfirmData);
  }
}

extension ConfirmDataValueCopy<$R, $Out>
    on ObjectCopyWith<$R, ConfirmData, $Out> {
  ConfirmDataCopyWith<$R, ConfirmData, $Out> get $asConfirmData =>
      $base.as((v, t, t2) => _ConfirmDataCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class ConfirmDataCopyWith<$R, $In extends ConfirmData, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  ListCopyWith<$R, Product, ProductCopyWith<$R, Product, Product>>? get list;
  $R call(
      {int? actualToAccountMoney,
      String? autoConfirmTips,
      int? autoLoan,
      int? bankCardId,
      String? bankCardName,
      String? bankCardNo,
      String? bankCardType,
      int? cancelAutoConfirmSwitch,
      int? countDownTime,
      List<Product>? list,
      int? loanAmount,
      String? payDate,
      int? rent,
      String? repayDate,
      int? serviceFee});
  ConfirmDataCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(Then<$Out2, $R2> t);
}

class _ConfirmDataCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, ConfirmData, $Out>
    implements ConfirmDataCopyWith<$R, ConfirmData, $Out> {
  _ConfirmDataCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<ConfirmData> $mapper =
      ConfirmDataMapper.ensureInitialized();
  @override
  ListCopyWith<$R, Product, ProductCopyWith<$R, Product, Product>>? get list =>
      $value.list != null
          ? ListCopyWith($value.list!, (v, t) => v.copyWith.$chain(t),
              (v) => call(list: v))
          : null;
  @override
  $R call(
          {Object? actualToAccountMoney = $none,
          Object? autoConfirmTips = $none,
          Object? autoLoan = $none,
          Object? bankCardId = $none,
          Object? bankCardName = $none,
          Object? bankCardNo = $none,
          Object? bankCardType = $none,
          Object? cancelAutoConfirmSwitch = $none,
          Object? countDownTime = $none,
          Object? list = $none,
          Object? loanAmount = $none,
          Object? payDate = $none,
          Object? rent = $none,
          Object? repayDate = $none,
          Object? serviceFee = $none}) =>
      $apply(FieldCopyWithData({
        if (actualToAccountMoney != $none)
          #actualToAccountMoney: actualToAccountMoney,
        if (autoConfirmTips != $none) #autoConfirmTips: autoConfirmTips,
        if (autoLoan != $none) #autoLoan: autoLoan,
        if (bankCardId != $none) #bankCardId: bankCardId,
        if (bankCardName != $none) #bankCardName: bankCardName,
        if (bankCardNo != $none) #bankCardNo: bankCardNo,
        if (bankCardType != $none) #bankCardType: bankCardType,
        if (cancelAutoConfirmSwitch != $none)
          #cancelAutoConfirmSwitch: cancelAutoConfirmSwitch,
        if (countDownTime != $none) #countDownTime: countDownTime,
        if (list != $none) #list: list,
        if (loanAmount != $none) #loanAmount: loanAmount,
        if (payDate != $none) #payDate: payDate,
        if (rent != $none) #rent: rent,
        if (repayDate != $none) #repayDate: repayDate,
        if (serviceFee != $none) #serviceFee: serviceFee
      }));
  @override
  ConfirmData $make(CopyWithData data) => ConfirmData(
      actualToAccountMoney:
          data.get(#actualToAccountMoney, or: $value.actualToAccountMoney),
      autoConfirmTips: data.get(#autoConfirmTips, or: $value.autoConfirmTips),
      autoLoan: data.get(#autoLoan, or: $value.autoLoan),
      bankCardId: data.get(#bankCardId, or: $value.bankCardId),
      bankCardName: data.get(#bankCardName, or: $value.bankCardName),
      bankCardNo: data.get(#bankCardNo, or: $value.bankCardNo),
      bankCardType: data.get(#bankCardType, or: $value.bankCardType),
      cancelAutoConfirmSwitch: data.get(#cancelAutoConfirmSwitch,
          or: $value.cancelAutoConfirmSwitch),
      countDownTime: data.get(#countDownTime, or: $value.countDownTime),
      list: data.get(#list, or: $value.list),
      loanAmount: data.get(#loanAmount, or: $value.loanAmount),
      payDate: data.get(#payDate, or: $value.payDate),
      rent: data.get(#rent, or: $value.rent),
      repayDate: data.get(#repayDate, or: $value.repayDate),
      serviceFee: data.get(#serviceFee, or: $value.serviceFee));

  @override
  ConfirmDataCopyWith<$R2, ConfirmData, $Out2> $chain<$R2, $Out2>(
          Then<$Out2, $R2> t) =>
      _ConfirmDataCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class LockGroupOrderMapper extends ClassMapperBase<LockGroupOrder> {
  LockGroupOrderMapper._();

  static LockGroupOrderMapper? _instance;
  static LockGroupOrderMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = LockGroupOrderMapper._());
      LockGroupOrderItemMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'LockGroupOrder';

  static int? _$countDownTime(LockGroupOrder v) => v.countDownTime;
  static const Field<LockGroupOrder, int> _f$countDownTime =
      Field('countDownTime', _$countDownTime, opt: true);
  static List<LockGroupOrderItem>? _$list(LockGroupOrder v) => v.list;
  static const Field<LockGroupOrder, List<LockGroupOrderItem>> _f$list =
      Field('list', _$list, opt: true);
  static int? _$total(LockGroupOrder v) => v.total;
  static const Field<LockGroupOrder, int> _f$total =
      Field('total', _$total, opt: true);

  @override
  final MappableFields<LockGroupOrder> fields = const {
    #countDownTime: _f$countDownTime,
    #list: _f$list,
    #total: _f$total,
  };

  static LockGroupOrder _instantiate(DecodingData data) {
    return LockGroupOrder(
        countDownTime: data.dec(_f$countDownTime),
        list: data.dec(_f$list),
        total: data.dec(_f$total));
  }

  @override
  final Function instantiate = _instantiate;

  static LockGroupOrder fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<LockGroupOrder>(map);
  }

  static LockGroupOrder fromJson(String json) {
    return ensureInitialized().decodeJson<LockGroupOrder>(json);
  }
}

mixin LockGroupOrderMappable {
  String toJson() {
    return LockGroupOrderMapper.ensureInitialized()
        .encodeJson<LockGroupOrder>(this as LockGroupOrder);
  }

  Map<String, dynamic> toMap() {
    return LockGroupOrderMapper.ensureInitialized()
        .encodeMap<LockGroupOrder>(this as LockGroupOrder);
  }

  LockGroupOrderCopyWith<LockGroupOrder, LockGroupOrder, LockGroupOrder>
      get copyWith =>
          _LockGroupOrderCopyWithImpl<LockGroupOrder, LockGroupOrder>(
              this as LockGroupOrder, $identity, $identity);
  @override
  String toString() {
    return LockGroupOrderMapper.ensureInitialized()
        .stringifyValue(this as LockGroupOrder);
  }

  @override
  bool operator ==(Object other) {
    return LockGroupOrderMapper.ensureInitialized()
        .equalsValue(this as LockGroupOrder, other);
  }

  @override
  int get hashCode {
    return LockGroupOrderMapper.ensureInitialized()
        .hashValue(this as LockGroupOrder);
  }
}

extension LockGroupOrderValueCopy<$R, $Out>
    on ObjectCopyWith<$R, LockGroupOrder, $Out> {
  LockGroupOrderCopyWith<$R, LockGroupOrder, $Out> get $asLockGroupOrder =>
      $base.as((v, t, t2) => _LockGroupOrderCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class LockGroupOrderCopyWith<$R, $In extends LockGroupOrder, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  ListCopyWith<
      $R,
      LockGroupOrderItem,
      LockGroupOrderItemCopyWith<$R, LockGroupOrderItem,
          LockGroupOrderItem>>? get list;
  $R call({int? countDownTime, List<LockGroupOrderItem>? list, int? total});
  LockGroupOrderCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(
      Then<$Out2, $R2> t);
}

class _LockGroupOrderCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, LockGroupOrder, $Out>
    implements LockGroupOrderCopyWith<$R, LockGroupOrder, $Out> {
  _LockGroupOrderCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<LockGroupOrder> $mapper =
      LockGroupOrderMapper.ensureInitialized();
  @override
  ListCopyWith<
      $R,
      LockGroupOrderItem,
      LockGroupOrderItemCopyWith<$R, LockGroupOrderItem,
          LockGroupOrderItem>>? get list => $value.list != null
      ? ListCopyWith(
          $value.list!, (v, t) => v.copyWith.$chain(t), (v) => call(list: v))
      : null;
  @override
  $R call(
          {Object? countDownTime = $none,
          Object? list = $none,
          Object? total = $none}) =>
      $apply(FieldCopyWithData({
        if (countDownTime != $none) #countDownTime: countDownTime,
        if (list != $none) #list: list,
        if (total != $none) #total: total
      }));
  @override
  LockGroupOrder $make(CopyWithData data) => LockGroupOrder(
      countDownTime: data.get(#countDownTime, or: $value.countDownTime),
      list: data.get(#list, or: $value.list),
      total: data.get(#total, or: $value.total));

  @override
  LockGroupOrderCopyWith<$R2, LockGroupOrder, $Out2> $chain<$R2, $Out2>(
          Then<$Out2, $R2> t) =>
      _LockGroupOrderCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class LockGroupOrderItemMapper extends ClassMapperBase<LockGroupOrderItem> {
  LockGroupOrderItemMapper._();

  static LockGroupOrderItemMapper? _instance;
  static LockGroupOrderItemMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = LockGroupOrderItemMapper._());
    }
    return _instance!;
  }

  @override
  final String id = 'LockGroupOrderItem';

  static String? _$appOrderId(LockGroupOrderItem v) => v.appOrderId;
  static const Field<LockGroupOrderItem, String> _f$appOrderId =
      Field('appOrderId', _$appOrderId, opt: true);
  static String? _$feeId(LockGroupOrderItem v) => v.feeId;
  static const Field<LockGroupOrderItem, String> _f$feeId =
      Field('feeId', _$feeId, opt: true);
  static int? _$loanAmount(LockGroupOrderItem v) => v.loanAmount;
  static const Field<LockGroupOrderItem, int> _f$loanAmount =
      Field('loanAmount', _$loanAmount, opt: true);
  static String? _$productCode(LockGroupOrderItem v) => v.productCode;
  static const Field<LockGroupOrderItem, String> _f$productCode =
      Field('productCode', _$productCode, opt: true);
  static String? _$productLogo(LockGroupOrderItem v) => v.productLogo;
  static const Field<LockGroupOrderItem, String> _f$productLogo =
      Field('productLogo', _$productLogo, opt: true);
  static String? _$productName(LockGroupOrderItem v) => v.productName;
  static const Field<LockGroupOrderItem, String> _f$productName =
      Field('productName', _$productName, opt: true);

  @override
  final MappableFields<LockGroupOrderItem> fields = const {
    #appOrderId: _f$appOrderId,
    #feeId: _f$feeId,
    #loanAmount: _f$loanAmount,
    #productCode: _f$productCode,
    #productLogo: _f$productLogo,
    #productName: _f$productName,
  };

  static LockGroupOrderItem _instantiate(DecodingData data) {
    return LockGroupOrderItem(
        appOrderId: data.dec(_f$appOrderId),
        feeId: data.dec(_f$feeId),
        loanAmount: data.dec(_f$loanAmount),
        productCode: data.dec(_f$productCode),
        productLogo: data.dec(_f$productLogo),
        productName: data.dec(_f$productName));
  }

  @override
  final Function instantiate = _instantiate;

  static LockGroupOrderItem fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<LockGroupOrderItem>(map);
  }

  static LockGroupOrderItem fromJson(String json) {
    return ensureInitialized().decodeJson<LockGroupOrderItem>(json);
  }
}

mixin LockGroupOrderItemMappable {
  String toJson() {
    return LockGroupOrderItemMapper.ensureInitialized()
        .encodeJson<LockGroupOrderItem>(this as LockGroupOrderItem);
  }

  Map<String, dynamic> toMap() {
    return LockGroupOrderItemMapper.ensureInitialized()
        .encodeMap<LockGroupOrderItem>(this as LockGroupOrderItem);
  }

  LockGroupOrderItemCopyWith<LockGroupOrderItem, LockGroupOrderItem,
          LockGroupOrderItem>
      get copyWith => _LockGroupOrderItemCopyWithImpl<LockGroupOrderItem,
          LockGroupOrderItem>(this as LockGroupOrderItem, $identity, $identity);
  @override
  String toString() {
    return LockGroupOrderItemMapper.ensureInitialized()
        .stringifyValue(this as LockGroupOrderItem);
  }

  @override
  bool operator ==(Object other) {
    return LockGroupOrderItemMapper.ensureInitialized()
        .equalsValue(this as LockGroupOrderItem, other);
  }

  @override
  int get hashCode {
    return LockGroupOrderItemMapper.ensureInitialized()
        .hashValue(this as LockGroupOrderItem);
  }
}

extension LockGroupOrderItemValueCopy<$R, $Out>
    on ObjectCopyWith<$R, LockGroupOrderItem, $Out> {
  LockGroupOrderItemCopyWith<$R, LockGroupOrderItem, $Out>
      get $asLockGroupOrderItem => $base.as(
          (v, t, t2) => _LockGroupOrderItemCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class LockGroupOrderItemCopyWith<$R, $In extends LockGroupOrderItem,
    $Out> implements ClassCopyWith<$R, $In, $Out> {
  $R call(
      {String? appOrderId,
      String? feeId,
      int? loanAmount,
      String? productCode,
      String? productLogo,
      String? productName});
  LockGroupOrderItemCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(
      Then<$Out2, $R2> t);
}

class _LockGroupOrderItemCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, LockGroupOrderItem, $Out>
    implements LockGroupOrderItemCopyWith<$R, LockGroupOrderItem, $Out> {
  _LockGroupOrderItemCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<LockGroupOrderItem> $mapper =
      LockGroupOrderItemMapper.ensureInitialized();
  @override
  $R call(
          {Object? appOrderId = $none,
          Object? feeId = $none,
          Object? loanAmount = $none,
          Object? productCode = $none,
          Object? productLogo = $none,
          Object? productName = $none}) =>
      $apply(FieldCopyWithData({
        if (appOrderId != $none) #appOrderId: appOrderId,
        if (feeId != $none) #feeId: feeId,
        if (loanAmount != $none) #loanAmount: loanAmount,
        if (productCode != $none) #productCode: productCode,
        if (productLogo != $none) #productLogo: productLogo,
        if (productName != $none) #productName: productName
      }));
  @override
  LockGroupOrderItem $make(CopyWithData data) => LockGroupOrderItem(
      appOrderId: data.get(#appOrderId, or: $value.appOrderId),
      feeId: data.get(#feeId, or: $value.feeId),
      loanAmount: data.get(#loanAmount, or: $value.loanAmount),
      productCode: data.get(#productCode, or: $value.productCode),
      productLogo: data.get(#productLogo, or: $value.productLogo),
      productName: data.get(#productName, or: $value.productName));

  @override
  LockGroupOrderItemCopyWith<$R2, LockGroupOrderItem, $Out2> $chain<$R2, $Out2>(
          Then<$Out2, $R2> t) =>
      _LockGroupOrderItemCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class OrderProcessingViewDataMapper
    extends ClassMapperBase<OrderProcessingViewData> {
  OrderProcessingViewDataMapper._();

  static OrderProcessingViewDataMapper? _instance;
  static OrderProcessingViewDataMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals
          .use(_instance = OrderProcessingViewDataMapper._());
      ConfirmDataMapper.ensureInitialized();
      ProductMapper.ensureInitialized();
      OrderMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'OrderProcessingViewData';

  static int? _$allLockProductAccount(OrderProcessingViewData v) =>
      v.allLockProductAccount;
  static const Field<OrderProcessingViewData, int> _f$allLockProductAccount =
      Field('allLockProductAccount', _$allLockProductAccount, opt: true);
  static ConfirmData? _$confirmData(OrderProcessingViewData v) => v.confirmData;
  static const Field<OrderProcessingViewData, ConfirmData> _f$confirmData =
      Field('confirmData', _$confirmData, opt: true);
  static List<Product>? _$lockProductList(OrderProcessingViewData v) =>
      v.lockProductList;
  static const Field<OrderProcessingViewData, List<Product>>
      _f$lockProductList =
      Field('lockProductList', _$lockProductList, opt: true);
  static List<Order>? _$orderListDue(OrderProcessingViewData v) =>
      v.orderListDue;
  static const Field<OrderProcessingViewData, List<Order>> _f$orderListDue =
      Field('orderListDue', _$orderListDue, opt: true);
  static List<Order>? _$orderListProcessing(OrderProcessingViewData v) =>
      v.orderListProcessing;
  static const Field<OrderProcessingViewData, List<Order>>
      _f$orderListProcessing =
      Field('orderListProcessing', _$orderListProcessing, opt: true);
  static List<Order>? _$processingOrderList(OrderProcessingViewData v) =>
      v.processingOrderList;
  static const Field<OrderProcessingViewData, List<Order>>
      _f$processingOrderList =
      Field('processingOrderList', _$processingOrderList, opt: true);

  @override
  final MappableFields<OrderProcessingViewData> fields = const {
    #allLockProductAccount: _f$allLockProductAccount,
    #confirmData: _f$confirmData,
    #lockProductList: _f$lockProductList,
    #orderListDue: _f$orderListDue,
    #orderListProcessing: _f$orderListProcessing,
    #processingOrderList: _f$processingOrderList,
  };

  static OrderProcessingViewData _instantiate(DecodingData data) {
    return OrderProcessingViewData(
        allLockProductAccount: data.dec(_f$allLockProductAccount),
        confirmData: data.dec(_f$confirmData),
        lockProductList: data.dec(_f$lockProductList),
        orderListDue: data.dec(_f$orderListDue),
        orderListProcessing: data.dec(_f$orderListProcessing),
        processingOrderList: data.dec(_f$processingOrderList));
  }

  @override
  final Function instantiate = _instantiate;

  static OrderProcessingViewData fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<OrderProcessingViewData>(map);
  }

  static OrderProcessingViewData fromJson(String json) {
    return ensureInitialized().decodeJson<OrderProcessingViewData>(json);
  }
}

mixin OrderProcessingViewDataMappable {
  String toJson() {
    return OrderProcessingViewDataMapper.ensureInitialized()
        .encodeJson<OrderProcessingViewData>(this as OrderProcessingViewData);
  }

  Map<String, dynamic> toMap() {
    return OrderProcessingViewDataMapper.ensureInitialized()
        .encodeMap<OrderProcessingViewData>(this as OrderProcessingViewData);
  }

  OrderProcessingViewDataCopyWith<OrderProcessingViewData,
          OrderProcessingViewData, OrderProcessingViewData>
      get copyWith => _OrderProcessingViewDataCopyWithImpl<
              OrderProcessingViewData, OrderProcessingViewData>(
          this as OrderProcessingViewData, $identity, $identity);
  @override
  String toString() {
    return OrderProcessingViewDataMapper.ensureInitialized()
        .stringifyValue(this as OrderProcessingViewData);
  }

  @override
  bool operator ==(Object other) {
    return OrderProcessingViewDataMapper.ensureInitialized()
        .equalsValue(this as OrderProcessingViewData, other);
  }

  @override
  int get hashCode {
    return OrderProcessingViewDataMapper.ensureInitialized()
        .hashValue(this as OrderProcessingViewData);
  }
}

extension OrderProcessingViewDataValueCopy<$R, $Out>
    on ObjectCopyWith<$R, OrderProcessingViewData, $Out> {
  OrderProcessingViewDataCopyWith<$R, OrderProcessingViewData, $Out>
      get $asOrderProcessingViewData => $base.as((v, t, t2) =>
          _OrderProcessingViewDataCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class OrderProcessingViewDataCopyWith<
    $R,
    $In extends OrderProcessingViewData,
    $Out> implements ClassCopyWith<$R, $In, $Out> {
  ConfirmDataCopyWith<$R, ConfirmData, ConfirmData>? get confirmData;
  ListCopyWith<$R, Product, ProductCopyWith<$R, Product, Product>>?
      get lockProductList;
  ListCopyWith<$R, Order, OrderCopyWith<$R, Order, Order>>? get orderListDue;
  ListCopyWith<$R, Order, OrderCopyWith<$R, Order, Order>>?
      get orderListProcessing;
  ListCopyWith<$R, Order, OrderCopyWith<$R, Order, Order>>?
      get processingOrderList;
  $R call(
      {int? allLockProductAccount,
      ConfirmData? confirmData,
      List<Product>? lockProductList,
      List<Order>? orderListDue,
      List<Order>? orderListProcessing,
      List<Order>? processingOrderList});
  OrderProcessingViewDataCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(
      Then<$Out2, $R2> t);
}

class _OrderProcessingViewDataCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, OrderProcessingViewData, $Out>
    implements
        OrderProcessingViewDataCopyWith<$R, OrderProcessingViewData, $Out> {
  _OrderProcessingViewDataCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<OrderProcessingViewData> $mapper =
      OrderProcessingViewDataMapper.ensureInitialized();
  @override
  ConfirmDataCopyWith<$R, ConfirmData, ConfirmData>? get confirmData =>
      $value.confirmData?.copyWith.$chain((v) => call(confirmData: v));
  @override
  ListCopyWith<$R, Product, ProductCopyWith<$R, Product, Product>>?
      get lockProductList => $value.lockProductList != null
          ? ListCopyWith($value.lockProductList!,
              (v, t) => v.copyWith.$chain(t), (v) => call(lockProductList: v))
          : null;
  @override
  ListCopyWith<$R, Order, OrderCopyWith<$R, Order, Order>>? get orderListDue =>
      $value.orderListDue != null
          ? ListCopyWith($value.orderListDue!, (v, t) => v.copyWith.$chain(t),
              (v) => call(orderListDue: v))
          : null;
  @override
  ListCopyWith<$R, Order, OrderCopyWith<$R, Order, Order>>?
      get orderListProcessing => $value.orderListProcessing != null
          ? ListCopyWith(
              $value.orderListProcessing!,
              (v, t) => v.copyWith.$chain(t),
              (v) => call(orderListProcessing: v))
          : null;
  @override
  ListCopyWith<$R, Order, OrderCopyWith<$R, Order, Order>>?
      get processingOrderList => $value.processingOrderList != null
          ? ListCopyWith(
              $value.processingOrderList!,
              (v, t) => v.copyWith.$chain(t),
              (v) => call(processingOrderList: v))
          : null;
  @override
  $R call(
          {Object? allLockProductAccount = $none,
          Object? confirmData = $none,
          Object? lockProductList = $none,
          Object? orderListDue = $none,
          Object? orderListProcessing = $none,
          Object? processingOrderList = $none}) =>
      $apply(FieldCopyWithData({
        if (allLockProductAccount != $none)
          #allLockProductAccount: allLockProductAccount,
        if (confirmData != $none) #confirmData: confirmData,
        if (lockProductList != $none) #lockProductList: lockProductList,
        if (orderListDue != $none) #orderListDue: orderListDue,
        if (orderListProcessing != $none)
          #orderListProcessing: orderListProcessing,
        if (processingOrderList != $none)
          #processingOrderList: processingOrderList
      }));
  @override
  OrderProcessingViewData $make(CopyWithData data) => OrderProcessingViewData(
      allLockProductAccount:
          data.get(#allLockProductAccount, or: $value.allLockProductAccount),
      confirmData: data.get(#confirmData, or: $value.confirmData),
      lockProductList: data.get(#lockProductList, or: $value.lockProductList),
      orderListDue: data.get(#orderListDue, or: $value.orderListDue),
      orderListProcessing:
          data.get(#orderListProcessing, or: $value.orderListProcessing),
      processingOrderList:
          data.get(#processingOrderList, or: $value.processingOrderList));

  @override
  OrderProcessingViewDataCopyWith<$R2, OrderProcessingViewData, $Out2>
      $chain<$R2, $Out2>(Then<$Out2, $R2> t) =>
          _OrderProcessingViewDataCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class OrderMapper extends ClassMapperBase<Order> {
  OrderMapper._();

  static OrderMapper? _instance;
  static OrderMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = OrderMapper._());
    }
    return _instance!;
  }

  @override
  final String id = 'Order';

  static String? _$acqChannel(Order v) => v.acqChannel;
  static const Field<Order, String> _f$acqChannel =
      Field('acqChannel', _$acqChannel, opt: true);
  static String? _$appOrderId(Order v) => v.appOrderId;
  static const Field<Order, String> _f$appOrderId =
      Field('appOrderId', _$appOrderId, opt: true);
  static String? _$bankCardName(Order v) => v.bankCardName;
  static const Field<Order, String> _f$bankCardName =
      Field('bankCardName', _$bankCardName, opt: true);
  static String? _$bankCardNo(Order v) => v.bankCardNo;
  static const Field<Order, String> _f$bankCardNo =
      Field('bankCardNo', _$bankCardNo, opt: true);
  static String? _$bankCardType(Order v) => v.bankCardType;
  static const Field<Order, String> _f$bankCardType =
      Field('bankCardType', _$bankCardType, opt: true);
  static int? _$closeTime(Order v) => v.closeTime;
  static const Field<Order, int> _f$closeTime =
      Field('closeTime', _$closeTime, opt: true);
  static int? _$countdownTime(Order v) => v.countdownTime;
  static const Field<Order, int> _f$countdownTime =
      Field('countdownTime', _$countdownTime, opt: true);
  static String? _$createTime(Order v) => v.createTime;
  static const Field<Order, String> _f$createTime =
      Field('createTime', _$createTime, opt: true);
  static int? _$interest(Order v) => v.interest;
  static const Field<Order, int> _f$interest =
      Field('interest', _$interest, opt: true);
  static bool? _$isExtensionSwitch(Order v) => v.isExtensionSwitch;
  static const Field<Order, bool> _f$isExtensionSwitch =
      Field('isExtensionSwitch', _$isExtensionSwitch, opt: true);
  static int? _$loanAmount(Order v) => v.loanAmount;
  static const Field<Order, int> _f$loanAmount =
      Field('loanAmount', _$loanAmount, opt: true);
  static int? _$orderStatus(Order v) => v.orderStatus;
  static const Field<Order, int> _f$orderStatus =
      Field('orderStatus', _$orderStatus, opt: true);
  static String? _$orderStatusStr(Order v) => v.orderStatusStr;
  static const Field<Order, String> _f$orderStatusStr =
      Field('orderStatusStr', _$orderStatusStr, opt: true);
  static int? _$productLevel(Order v) => v.productLevel;
  static const Field<Order, int> _f$productLevel =
      Field('productLevel', _$productLevel, opt: true);
  static String? _$productLogo(Order v) => v.productLogo;
  static const Field<Order, String> _f$productLogo =
      Field('productLogo', _$productLogo, opt: true);
  static String? _$productName(Order v) => v.productName;
  static const Field<Order, String> _f$productName =
      Field('productName', _$productName, opt: true);
  static String? _$productSetCode(Order v) => v.productSetCode;
  static const Field<Order, String> _f$productSetCode =
      Field('productSetCode', _$productSetCode, opt: true);
  static int? _$rejectTime(Order v) => v.rejectTime;
  static const Field<Order, int> _f$rejectTime =
      Field('rejectTime', _$rejectTime, opt: true);
  static int? _$remainingDays(Order v) => v.remainingDays;
  static const Field<Order, int> _f$remainingDays =
      Field('remainingDays', _$remainingDays, opt: true);
  static int? _$repaidAmount(Order v) => v.repaidAmount;
  static const Field<Order, int> _f$repaidAmount =
      Field('repaidAmount', _$repaidAmount, opt: true);
  static int? _$repayAmount(Order v) => v.repayAmount;
  static const Field<Order, int> _f$repayAmount =
      Field('repayAmount', _$repayAmount, opt: true);
  static String? _$repayDate(Order v) => v.repayDate;
  static const Field<Order, String> _f$repayDate =
      Field('repayDate', _$repayDate, opt: true);
  static String? _$repayDateStr(Order v) => v.repayDateStr;
  static const Field<Order, String> _f$repayDateStr =
      Field('repayDateStr', _$repayDateStr, opt: true);
  static int? _$sort(Order v) => v.sort;
  static const Field<Order, int> _f$sort = Field('sort', _$sort, opt: true);
  static int? _$term(Order v) => v.term;
  static const Field<Order, int> _f$term = Field('term', _$term, opt: true);
  static int? _$totalServiceDays(Order v) => v.totalServiceDays;
  static const Field<Order, int> _f$totalServiceDays =
      Field('totalServiceDays', _$totalServiceDays, opt: true);
  static String? _$updateTime(Order v) => v.updateTime;
  static const Field<Order, String> _f$updateTime =
      Field('updateTime', _$updateTime, opt: true);

  @override
  final MappableFields<Order> fields = const {
    #acqChannel: _f$acqChannel,
    #appOrderId: _f$appOrderId,
    #bankCardName: _f$bankCardName,
    #bankCardNo: _f$bankCardNo,
    #bankCardType: _f$bankCardType,
    #closeTime: _f$closeTime,
    #countdownTime: _f$countdownTime,
    #createTime: _f$createTime,
    #interest: _f$interest,
    #isExtensionSwitch: _f$isExtensionSwitch,
    #loanAmount: _f$loanAmount,
    #orderStatus: _f$orderStatus,
    #orderStatusStr: _f$orderStatusStr,
    #productLevel: _f$productLevel,
    #productLogo: _f$productLogo,
    #productName: _f$productName,
    #productSetCode: _f$productSetCode,
    #rejectTime: _f$rejectTime,
    #remainingDays: _f$remainingDays,
    #repaidAmount: _f$repaidAmount,
    #repayAmount: _f$repayAmount,
    #repayDate: _f$repayDate,
    #repayDateStr: _f$repayDateStr,
    #sort: _f$sort,
    #term: _f$term,
    #totalServiceDays: _f$totalServiceDays,
    #updateTime: _f$updateTime,
  };

  static Order _instantiate(DecodingData data) {
    return Order(
        acqChannel: data.dec(_f$acqChannel),
        appOrderId: data.dec(_f$appOrderId),
        bankCardName: data.dec(_f$bankCardName),
        bankCardNo: data.dec(_f$bankCardNo),
        bankCardType: data.dec(_f$bankCardType),
        closeTime: data.dec(_f$closeTime),
        countdownTime: data.dec(_f$countdownTime),
        createTime: data.dec(_f$createTime),
        interest: data.dec(_f$interest),
        isExtensionSwitch: data.dec(_f$isExtensionSwitch),
        loanAmount: data.dec(_f$loanAmount),
        orderStatus: data.dec(_f$orderStatus),
        orderStatusStr: data.dec(_f$orderStatusStr),
        productLevel: data.dec(_f$productLevel),
        productLogo: data.dec(_f$productLogo),
        productName: data.dec(_f$productName),
        productSetCode: data.dec(_f$productSetCode),
        rejectTime: data.dec(_f$rejectTime),
        remainingDays: data.dec(_f$remainingDays),
        repaidAmount: data.dec(_f$repaidAmount),
        repayAmount: data.dec(_f$repayAmount),
        repayDate: data.dec(_f$repayDate),
        repayDateStr: data.dec(_f$repayDateStr),
        sort: data.dec(_f$sort),
        term: data.dec(_f$term),
        totalServiceDays: data.dec(_f$totalServiceDays),
        updateTime: data.dec(_f$updateTime));
  }

  @override
  final Function instantiate = _instantiate;

  static Order fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<Order>(map);
  }

  static Order fromJson(String json) {
    return ensureInitialized().decodeJson<Order>(json);
  }
}

mixin OrderMappable {
  String toJson() {
    return OrderMapper.ensureInitialized().encodeJson<Order>(this as Order);
  }

  Map<String, dynamic> toMap() {
    return OrderMapper.ensureInitialized().encodeMap<Order>(this as Order);
  }

  OrderCopyWith<Order, Order, Order> get copyWith =>
      _OrderCopyWithImpl<Order, Order>(this as Order, $identity, $identity);
  @override
  String toString() {
    return OrderMapper.ensureInitialized().stringifyValue(this as Order);
  }

  @override
  bool operator ==(Object other) {
    return OrderMapper.ensureInitialized().equalsValue(this as Order, other);
  }

  @override
  int get hashCode {
    return OrderMapper.ensureInitialized().hashValue(this as Order);
  }
}

extension OrderValueCopy<$R, $Out> on ObjectCopyWith<$R, Order, $Out> {
  OrderCopyWith<$R, Order, $Out> get $asOrder =>
      $base.as((v, t, t2) => _OrderCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class OrderCopyWith<$R, $In extends Order, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  $R call(
      {String? acqChannel,
      String? appOrderId,
      String? bankCardName,
      String? bankCardNo,
      String? bankCardType,
      int? closeTime,
      int? countdownTime,
      String? createTime,
      int? interest,
      bool? isExtensionSwitch,
      int? loanAmount,
      int? orderStatus,
      String? orderStatusStr,
      int? productLevel,
      String? productLogo,
      String? productName,
      String? productSetCode,
      int? rejectTime,
      int? remainingDays,
      int? repaidAmount,
      int? repayAmount,
      String? repayDate,
      String? repayDateStr,
      int? sort,
      int? term,
      int? totalServiceDays,
      String? updateTime});
  OrderCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(Then<$Out2, $R2> t);
}

class _OrderCopyWithImpl<$R, $Out> extends ClassCopyWithBase<$R, Order, $Out>
    implements OrderCopyWith<$R, Order, $Out> {
  _OrderCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<Order> $mapper = OrderMapper.ensureInitialized();
  @override
  $R call(
          {Object? acqChannel = $none,
          Object? appOrderId = $none,
          Object? bankCardName = $none,
          Object? bankCardNo = $none,
          Object? bankCardType = $none,
          Object? closeTime = $none,
          Object? countdownTime = $none,
          Object? createTime = $none,
          Object? interest = $none,
          Object? isExtensionSwitch = $none,
          Object? loanAmount = $none,
          Object? orderStatus = $none,
          Object? orderStatusStr = $none,
          Object? productLevel = $none,
          Object? productLogo = $none,
          Object? productName = $none,
          Object? productSetCode = $none,
          Object? rejectTime = $none,
          Object? remainingDays = $none,
          Object? repaidAmount = $none,
          Object? repayAmount = $none,
          Object? repayDate = $none,
          Object? repayDateStr = $none,
          Object? sort = $none,
          Object? term = $none,
          Object? totalServiceDays = $none,
          Object? updateTime = $none}) =>
      $apply(FieldCopyWithData({
        if (acqChannel != $none) #acqChannel: acqChannel,
        if (appOrderId != $none) #appOrderId: appOrderId,
        if (bankCardName != $none) #bankCardName: bankCardName,
        if (bankCardNo != $none) #bankCardNo: bankCardNo,
        if (bankCardType != $none) #bankCardType: bankCardType,
        if (closeTime != $none) #closeTime: closeTime,
        if (countdownTime != $none) #countdownTime: countdownTime,
        if (createTime != $none) #createTime: createTime,
        if (interest != $none) #interest: interest,
        if (isExtensionSwitch != $none) #isExtensionSwitch: isExtensionSwitch,
        if (loanAmount != $none) #loanAmount: loanAmount,
        if (orderStatus != $none) #orderStatus: orderStatus,
        if (orderStatusStr != $none) #orderStatusStr: orderStatusStr,
        if (productLevel != $none) #productLevel: productLevel,
        if (productLogo != $none) #productLogo: productLogo,
        if (productName != $none) #productName: productName,
        if (productSetCode != $none) #productSetCode: productSetCode,
        if (rejectTime != $none) #rejectTime: rejectTime,
        if (remainingDays != $none) #remainingDays: remainingDays,
        if (repaidAmount != $none) #repaidAmount: repaidAmount,
        if (repayAmount != $none) #repayAmount: repayAmount,
        if (repayDate != $none) #repayDate: repayDate,
        if (repayDateStr != $none) #repayDateStr: repayDateStr,
        if (sort != $none) #sort: sort,
        if (term != $none) #term: term,
        if (totalServiceDays != $none) #totalServiceDays: totalServiceDays,
        if (updateTime != $none) #updateTime: updateTime
      }));
  @override
  Order $make(CopyWithData data) => Order(
      acqChannel: data.get(#acqChannel, or: $value.acqChannel),
      appOrderId: data.get(#appOrderId, or: $value.appOrderId),
      bankCardName: data.get(#bankCardName, or: $value.bankCardName),
      bankCardNo: data.get(#bankCardNo, or: $value.bankCardNo),
      bankCardType: data.get(#bankCardType, or: $value.bankCardType),
      closeTime: data.get(#closeTime, or: $value.closeTime),
      countdownTime: data.get(#countdownTime, or: $value.countdownTime),
      createTime: data.get(#createTime, or: $value.createTime),
      interest: data.get(#interest, or: $value.interest),
      isExtensionSwitch:
          data.get(#isExtensionSwitch, or: $value.isExtensionSwitch),
      loanAmount: data.get(#loanAmount, or: $value.loanAmount),
      orderStatus: data.get(#orderStatus, or: $value.orderStatus),
      orderStatusStr: data.get(#orderStatusStr, or: $value.orderStatusStr),
      productLevel: data.get(#productLevel, or: $value.productLevel),
      productLogo: data.get(#productLogo, or: $value.productLogo),
      productName: data.get(#productName, or: $value.productName),
      productSetCode: data.get(#productSetCode, or: $value.productSetCode),
      rejectTime: data.get(#rejectTime, or: $value.rejectTime),
      remainingDays: data.get(#remainingDays, or: $value.remainingDays),
      repaidAmount: data.get(#repaidAmount, or: $value.repaidAmount),
      repayAmount: data.get(#repayAmount, or: $value.repayAmount),
      repayDate: data.get(#repayDate, or: $value.repayDate),
      repayDateStr: data.get(#repayDateStr, or: $value.repayDateStr),
      sort: data.get(#sort, or: $value.sort),
      term: data.get(#term, or: $value.term),
      totalServiceDays:
          data.get(#totalServiceDays, or: $value.totalServiceDays),
      updateTime: data.get(#updateTime, or: $value.updateTime));

  @override
  OrderCopyWith<$R2, Order, $Out2> $chain<$R2, $Out2>(Then<$Out2, $R2> t) =>
      _OrderCopyWithImpl<$R2, $Out2>($value, $cast, t);
}
