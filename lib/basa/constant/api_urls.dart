class ApiUrls {
  static const String services = "https://www.sikaswift.pro";

  static const String checkACPElementinfoUrl = "/ghqu/erwerb/eingehendeDaten/info";  // 原: /api/user/acquisition/acpElementInfo
  static const String getApplyRouter = "/ghqu/erwerb/prozess";                     // 原: /api/user/acquisition/queryAcquisitionProgress
  static const String submitAcpInfoUrl = "/ghqu/erwerb/eingehendeDaten/speichern";  // 原: /api/user/acquisition/submitAcpInfo
  static const String getBankListUrl = "/ghqu/erwerb/bankkarten/liste";            // 原: /api/user/acquisition/queryBankList
  static const String addBankInfoUrl = "/ghqu/erwerb/bankkarten/info";             // 原: /api/user/acquisition/saveBankCardInfo
  static const String getUserInformationUrl = "/ghqu/benutzerdaten/abrufen";       // 原: /api/user/userInfo
  static const String deleteAccountUrl = "/ghqu/stornierung";                      // 原: /api/user/logout
  static const String sendVerifyCode = "/ghqu/prufcode/senden";                   // 原: /api/user/sendVerifyCode
  static const String loginOrRegister = "/ghqu/registrieren";                     // 原: /api/user/register
  static const String getKYCData = "/ghqu/erwerb/benutzerdaten/info";              // 原: /api/user/acquisition/queryAcqInfo (?)


  static const String getBankCardListUrl = "/ghqu/erwerb/benutzer/bankkarten/liste"; // 原: /api/user/acquisition/queryUserBankCardList
  static const String setDefaultBankCard = "/ghqu/erwerb/bankkarten/standard";       // 原: /api/user/acquisition/setDefaultBankAccount
  static const String editBank = "/ghqu/erwerb/bankcard/update";                    // 原: /api/user/acquisition/updateBankCardInfo
  static const String confirmChangeBank = "/ghqu/verwendet/vertrag/bestatigung";     // 原: /api/order/loanOrder/confirmChangeBank (?)


  static const String getHomeMessageList = "/ghqu/verwendet/nachrichten";         // 原: /api/common/messages
  static const String getBannerUrl = "/ghqu/erwerb/bnr/lst";                       // 原: /api/banner/list
  static const String getHomeV3 = "/ghqu/v3/startseite";                           // 原: /api/v3/home
  static const String getHomeRetryConfig = "/ghqu/startseite/retryConf";           // 原: /api/home/retryConfig
  static const String rejectInfoUrl = "/ghqu/verwendet/rejectionDetails";          // 原: /api/order/loanOrder/rejectInfo


  static const String uploadImage = "/ghqu/verwendet/hochladen";                   // 原: /api/common/uploadFile
  static const String UPLOAD_DATA = "/ghqu/benutzerdaten/hochladen";               // 原: /api/upload/data/submitUserUploadData
  static const String CHECK_UPLOAD_VALID = "/ghqu/benutzerdaten/erkennung";        // 原: /api/upload/data/checkUploadDataValid


  static const String getPCADataUrl = "/ghqu/verwendet/region";                    // 原: /api/common/provincesCitiesArea
  static const String withdrawUrl = "/mars-blc-service/query/v3/loanAPPConfig";
  static const String ocrIdentification = "/ghqu/erwerb/ocr/prufung";             // 原: /api/user/acquisition/ocrVerification
  static const String faceDetection = "/ghqu/erwerb/gesichtserkennung";           // 原: /api/user/acquisition/checkFace
  static const String updateChannelInfo = "/mars-blc-service/user/v3/updateChannelInfo";
  static const String userRepayment = "/ghqu/verwendet/vertrag/v3/ruckzahlung";   // 原: /api/order/loanOrder/v3/userRepayment
  static const String lockGroupOrder = "/ghqu/verwendet/vertrag/verriegelung";    // 原: /api/order/loanOrder/lockGroupOrder
  static const String confirmUserApplyAmountUrl = "/ghqu/verwendet/vertrag/v3/bestatigungsseite"; // 原: /api/order/loanOrder/v3/confirmUserApplyAmountInfo
  static const String billDetail = "/ghqu/verwendet/vertrag/rechnungsdetails";    // 原: /api/order/loanOrder/api/order/billDetails
  static const String channelList = "/ghqu/verwendet/vertrag/kanalliste";         // 原: /api/order/loanOrder/channelList
  static const String generatesUrl = "/ghqu/verwendet/vertrag/link";             // 原: /api/order/loanOrder/generatesUrl
  static const String confirmOrderUrl = "/ghqu/verwendet/vertrag/bestatigung";   // 原: /api/order/loanOrder/confirmOrder
  static const String applyExtensionUrl = "/ghqu/verwendet/vertrag/erweiterung"; // 原: /api/order/loanOrder/api/order/extension
  static const String getCustomerUrl = "/ghqu/verwendet/kundenservice";         // 原: /api/appExtraInfo/customerServiceInfo
  static const String getCouponList = "/ghqu/erwerb/cpn/v2/overview";           // 原: /api/customer/coupon/v2/list
  static const String calculatedAmountaUrl = "/ghqu/erwerb/cpn/check";          // 原: /api/customer/coupon/pre/use
  static const String calculatePostAmount = "/ghqu/erwerb/cpn/confirm";         // 原: /api/customer/coupon/post/use
  static const String getAppSystemConfig = "/ghqu/verwendet/starten/konfiguration"; // 原: /api/common/startup/config
  static const String cancelAutoOrder = "/ghqu/verwendet/cancelAuto";           // 原: /api/order/loanOrder/removeAutoLoan
  static const String removeCountDownTime = "/ghqu/verwendet/cancelTimer";      // 原: /api/order/loanOrder/removeLoanCountDown
  static const String getRejectInfo = "/ghqu/verwendet/rejectionDetails";       // 原: /api/order/loanOrder/rejectInfo
  static const String getAppUpgradeConfig = "/ghqu/verwendet/version";          // 原: /api/common/appVersion
  static const String getPopDialogConfig = "/ghqu/verwendet/pp/konfiguration";  // 原: /api/common/pop/config
  static const String getSettledOrderList = "/ghqu/contract/settledRecords";     // 原: /api/contract/settled/list

  static const String faceCompareUrl = "/ghqu/verwendet/hochladen";  // /api/user/acquisition/checkFace
  static const String ocrUrl = "/ghqu/erwerb/ocr/prufung";  // /api/user/acquisition/ocrVerification
  static const String userSignOut = "/api/user/signOut";    // /ghqu/prufcode/senden  /api/user/signOut
  static const String getRePopDialogConfig = "/api/common/pop/config"; //"/ghqu/verwendet/pp/konfiguration",
}
