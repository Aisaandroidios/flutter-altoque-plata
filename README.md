# altoqueplata

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.


Flutter iOS 项目代码文档

1. 代码概述

   名称: SikaSwift
   描述:本项目是一个针对加纳🇬🇭市场现金贷款 基于 Flutter 的 iOS 应用程序，使用 Flutter 框架开发，代码采用 Dart 语言编写。(活体检查功能用原生ios开发写的)
   版本: 1.0.0+1
   SDK: Dart ^3.7.2

2.1 主要流程

	新用户： 声明-》隐私链接-〉权限同意-》手机号登陆-〉KYC流程填写-》home页面-〉申请贷款—-》审批-〉放款-》还款

	老用户登陆状态：有没有完成KYC ？完成-〉home 页面：（没完成） KYC页面

	老用户token失效：登录页面->手机号登陆成功-》有没有完成KYC ? 完成home ：（没完成）KYC页面 

	审核员现成账号 ：  声明-》隐私链接-〉权限同意-》手机号登陆-〉登陆-》 home页面 （登里进去后屏蔽相关违规内容） -〉申请贷款-》放款-〉还款

	审核员需要KYC账号 ：  声明-》隐私链接-〉权限同意-》手机号登陆-〉登陆-》KYC页面 -〉home页面 （登里进去后屏蔽相关违规内容） -〉申请贷款-》放款-〉还款

2.2 主要功能

	功能 1， 用户认证 ：手机号验证
	功能 2， KYC认证 ：基本信息填写-》紧急联系人-〉OCR -》活体检测
	功能 3， 贷款产品详细信息： 
	功能 4， 申请贷款；多个产品申请 ，详细，自动放款等。
	功能 6，还款： 全部订单结清还款，当个订单全部还款，展期
	功能 7，历史订单：所有订单信息列表 包括结清订单
	功能 8， 个人信息

2.3 代码结构

	lib/
	├── basa/                  # 基础模块
	│   ├── constant/          # 常量定义
	│   │   ├── api_urls.dart  # API 地址
	│   │   ├── main_constant.dart
	│   │   └── request_headers.dart
	│   ├── common/            # 通用工具
	│   │   ├── contact_page.dart
	│   │   ├── DashedLinePainter.dart
	│   │   ├── getProjectInfo.dart
	│   │   ├── snackBarHelper.dart
	│   │   └── userDataHelper.dart
	├── models/                # 数据模型
	│   ├── acquisition_progress.dart
	│   ├── acquisition_progress_mapper.dart
	│   ├── bank_card_data.dart
	│   ├── bank_card_data_mapper.dart
	│   ├── bill_details.dart
	│   ├── bill_details_mapper.dart
	│   └── [其他模型文件...]
	├── pages/                 # 页面
	│   ├── bank_card_form_page.dart
	│   ├── bank_card_list_page.dart
	│   ├── extension_request_page.dart
	│   ├── face_liveness_page.dart
	│   ├── face_recognition_page.dart
	│   ├── first_home_page.dart
	│   └── [其他页面文件...]
	├── provider/              # 状态管理
	│   ├── app_state.dart
	├── services/              # 服务层
	│   ├── api_service.dart
	│   ├── bank_card_api_service.dart
	│   ├── CouponApiService.dart
	│   ├── CouponCalcApiService.dart
	│   ├── data_check_service.dart
	│   └── [其他服务文件...]
	├── utils/                 # 工具类
	│   ├── app_colors.dart
	│   ├── apps_flyer_helper.dart
	│   ├── md5.dart
	│   └── validators.dart
	├── widgets/               # 自定义组件
	│   ├── confirm_bank_card_dialog.dart
	│   ├── custom_dialog.dart
	│   ├── date_field.dart
	│   ├── exit_confirmation_dialog.dart
	│   └── [其他组件文件...]
	└── main.dart              # 应用入口

2.2 入口文件

	main.dart: 定义应用入口，初始化主题和路由。

3. 核心模块

3.1 模型层 (models/)

	作用: 定义数据结构，支持 JSON 序列化。
	映射器: ..._mapper.dart 用于数据转换

3.2 页面层 (pages/)

	作用: 实现应用界面，包含贷款申请、认证等页面。
	示例: first_home_page.dart

3.3 服务层 (services/)

	作用: 处理 API 调用和业务逻辑。
	示例: api_service.dart

3.4 工具层 (utils/)

	作用: 提供加密、验证等辅助功能。
	示例: validators.dart
3.5 组件层 (widgets/)

	作用: 封装可复用 UI 组件。
	示例: custom_dialog.dart
4. 插件配置 (pubspec.yaml)

4.1 依赖

核心依赖:

	flutter: Flutter SDK
	dio: ^5.8.0+1 (HTTP 请求)
	provider: ^6.1.4 (状态管理)
	dart_mappable: ^4.5.0 (数据映射)
	...


iOS 相关:

	webview_flutter: ^4.11.0
	webview_flutter_wkwebview: ^3.20.0
	contacts_service: ^0.6.3
	call_log: ^5.0.5
	...


功能插件:

	image_picker: ^1.1.2 (图片选择)
	camera: ^0.11.1 (相机)
	geolocator: ^14.0.0 (定位)
	appsflyer_sdk: ^6.16.2 (应用分析)
	...


开发依赖:

	build_runner: ^2.4.15
	dart_mappable_builder: ^4.5.0
	...

4.2 配置

	Splash Screen:
	flutter_native_splash: 配置启动画面，颜色 #ffffff，图片 assets/images/bg_splash.png。

Assets:

	包含 assets/images/ 和 assets/apps.json。


4.3 环境

	私有包：publish_to: 'none'。
	支持 iOS 和 Android 部署。

5. 关键实现逻辑

5.1 网络请求

	使用 dio 处理 API 调用，api_urls.dart 集中管理端点。
	示例: api_service.dart 中的错误处理。

5.2 状态管理

	使用 provider 实现全局状态管理。
	示例: app_state.dart

5.3 数据映射

	dart_mappable 自动生成映射器，简化 JSON 转换。
	生成命令: flutter pub run build_runner build

5.4 iOS 特有功能

	WebView: 使用 webview_flutter_wkwebview 优化 iOS WebView 性能。
	联系人访问: contacts_service 获取用户联系人数据。
	活体：Flutter平台通道：为了在Flutter中调用iOS的活体检测功能，我们通过平台通道（Platform Channels）实现Dart与原生代码的通信。


6. 开发与测试

   运行前形成启动图： flutter pub run flutter_native_splash:create
   如果数据模型有变化：flutter pub run build_runner watch    ->  选择delete

   运行: flutter run

   iOS 构建: flutter build ios 或通过 Xcode。


7. iOS 特定配置

Info.plist:

	添加相机、相册、定位等权限请求。
	配置 NSPhotoLibraryUsageDescription、NSCameraUsageDescription 等。


Xcode 配置:

	确保 Runner 目标的 Signing & Capabilities 设置正确。
	配置 App Icons 和 Launch Images。

8. 性能优化

   列表优化: 使用 ListView.builder 延迟加载列表项。
   WebView 性能: 在 iOS 上使用 webview_flutter_wkwebview 提高 WebView 性能。