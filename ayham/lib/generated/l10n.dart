// GENERATED CODE - DO NOT MODIFY BY HAND
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'intl/messages_all.dart';

// **************************************************************************
// Generator: Flutter Intl IDE plugin
// Made by Localizely
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, lines_longer_than_80_chars
// ignore_for_file: join_return_with_assignment, prefer_final_in_for_each
// ignore_for_file: avoid_redundant_argument_values, avoid_escaping_inner_quotes

class S {
  S();

  static S? _current;

  static S get current {
    assert(_current != null,
        'No instance of S was loaded. Try to initialize the S delegate before accessing S.current.');
    return _current!;
  }

  static const AppLocalizationDelegate delegate = AppLocalizationDelegate();

  static Future<S> load(Locale locale) {
    final name = (locale.countryCode?.isEmpty ?? false)
        ? locale.languageCode
        : locale.toString();
    final localeName = Intl.canonicalizedLocale(name);
    return initializeMessages(localeName).then((_) {
      Intl.defaultLocale = localeName;
      final instance = S();
      S._current = instance;

      return instance;
    });
  }

  static S of(BuildContext context) {
    final instance = S.maybeOf(context);
    assert(instance != null,
        'No instance of S present in the widget tree. Did you add S.delegate in localizationsDelegates?');
    return instance!;
  }

  static S? maybeOf(BuildContext context) {
    return Localizations.of<S>(context, S);
  }

  /// `نظام إدارة السكن`
  String get appName {
    return Intl.message(
      'نظام إدارة السكن',
      name: 'appName',
      desc: '',
      args: [],
    );
  }

  /// `مرحباً بعودتك`
  String get welcomeBack {
    return Intl.message(
      'مرحباً بعودتك',
      name: 'welcomeBack',
      desc: '',
      args: [],
    );
  }

  /// `نظام إدارة السكن والموظفين`
  String get appDescription {
    return Intl.message(
      'نظام إدارة السكن والموظفين',
      name: 'appDescription',
      desc: '',
      args: [],
    );
  }

  /// `اسم المستخدم أو البريد الإلكتروني`
  String get usernameOrEmail {
    return Intl.message(
      'اسم المستخدم أو البريد الإلكتروني',
      name: 'usernameOrEmail',
      desc: '',
      args: [],
    );
  }

  /// `أدخل اسم المستخدم أو البريد الإلكتروني`
  String get enterUsername {
    return Intl.message(
      'أدخل اسم المستخدم أو البريد الإلكتروني',
      name: 'enterUsername',
      desc: '',
      args: [],
    );
  }

  /// `كلمة المرور`
  String get password {
    return Intl.message(
      'كلمة المرور',
      name: 'password',
      desc: '',
      args: [],
    );
  }

  /// `تذكرني`
  String get rememberMe {
    return Intl.message(
      'تذكرني',
      name: 'rememberMe',
      desc: '',
      args: [],
    );
  }

  /// `العنوان`
  String get address {
    return Intl.message(
      'العنوان',
      name: 'address',
      desc: '',
      args: [],
    );
  }

  /// `نسيت كلمة المرور؟`
  String get forgotPassword {
    return Intl.message(
      'نسيت كلمة المرور؟',
      name: 'forgotPassword',
      desc: '',
      args: [],
    );
  }

  /// `تسجيل الدخول`
  String get signIn {
    return Intl.message(
      'تسجيل الدخول',
      name: 'signIn',
      desc: '',
      args: [],
    );
  }

  /// `استخدام حساب آخر`
  String get useAnotherAccount {
    return Intl.message(
      'استخدام حساب آخر',
      name: 'useAnotherAccount',
      desc: '',
      args: [],
    );
  }

  /// `الدخول باسم {email}`
  String loginAs(Object email) {
    return Intl.message(
      'الدخول باسم $email',
      name: 'loginAs',
      desc: 'Quick login button',
      args: [email],
    );
  }

  /// `مطلوب`
  String get required {
    return Intl.message(
      'مطلوب',
      name: 'required',
      desc: '',
      args: [],
    );
  }

  /// `انتهت الجلسة`
  String get sessionExpired {
    return Intl.message(
      'انتهت الجلسة',
      name: 'sessionExpired',
      desc: '',
      args: [],
    );
  }

  /// `© 2025 | تم التطوير بواسطة أحمد العتوم`
  String get copyright {
    return Intl.message(
      '© 2025 | تم التطوير بواسطة أحمد العتوم',
      name: 'copyright',
      desc: '',
      args: [],
    );
  }

  /// `لوحة التحكم`
  String get dashboardTitle {
    return Intl.message(
      'لوحة التحكم',
      name: 'dashboardTitle',
      desc: '',
      args: [],
    );
  }

  /// `المستخدمين`
  String get usersTitle {
    return Intl.message(
      'المستخدمين',
      name: 'usersTitle',
      desc: '',
      args: [],
    );
  }

  /// `الموظفين`
  String get employeesTitle {
    return Intl.message(
      'الموظفين',
      name: 'employeesTitle',
      desc: '',
      args: [],
    );
  }

  /// `العدادات`
  String get metersTitle {
    return Intl.message(
      'العدادات',
      name: 'metersTitle',
      desc: '',
      args: [],
    );
  }

  /// `تنبيهات الدفع`
  String get paymentRemindersTitle {
    return Intl.message(
      'تنبيهات الدفع',
      name: 'paymentRemindersTitle',
      desc: '',
      args: [],
    );
  }

  /// `المولدات`
  String get generatorsTitle {
    return Intl.message(
      'المولدات',
      name: 'generatorsTitle',
      desc: '',
      args: [],
    );
  }

  /// `تغيير كلمة المرور`
  String get changePassword {
    return Intl.message(
      'تغيير كلمة المرور',
      name: 'changePassword',
      desc: '',
      args: [],
    );
  }

  /// `إدارة السكن`
  String get housingTitle {
    return Intl.message(
      'إدارة السكن',
      name: 'housingTitle',
      desc: '',
      args: [],
    );
  }

  /// `المباني`
  String get buildingsTitle {
    return Intl.message(
      'المباني',
      name: 'buildingsTitle',
      desc: '',
      args: [],
    );
  }

  /// `الغرف`
  String get roomsTitle {
    return Intl.message(
      'الغرف',
      name: 'roomsTitle',
      desc: '',
      args: [],
    );
  }

  /// `المشاريع`
  String get projectsTitle {
    return Intl.message(
      'المشاريع',
      name: 'projectsTitle',
      desc: '',
      args: [],
    );
  }

  /// `ليس لديك صلاحية للوصول لهذه الصفحة`
  String get accessDenied {
    return Intl.message(
      'ليس لديك صلاحية للوصول لهذه الصفحة',
      name: 'accessDenied',
      desc: '',
      args: [],
    );
  }

  /// `ليس لديك صلاحية لطباعة الموظفين`
  String get forbidden_print {
    return Intl.message(
      'ليس لديك صلاحية لطباعة الموظفين',
      name: 'forbidden_print',
      desc: '',
      args: [],
    );
  }

  /// `ليس لديك صلاحية لاستيراد الموظفين`
  String get forbidden_import {
    return Intl.message(
      'ليس لديك صلاحية لاستيراد الموظفين',
      name: 'forbidden_import',
      desc: '',
      args: [],
    );
  }

  /// `ليس لديك صلاحية لتصدير الموظفين`
  String get forbidden_export {
    return Intl.message(
      'ليس لديك صلاحية لتصدير الموظفين',
      name: 'forbidden_export',
      desc: '',
      args: [],
    );
  }

  /// `ليس لديك صلاحية لإضافة موظفين`
  String get forbidden_add {
    return Intl.message(
      'ليس لديك صلاحية لإضافة موظفين',
      name: 'forbidden_add',
      desc: '',
      args: [],
    );
  }

  /// `ليس لديك صلاحية لحذف الموظفين`
  String get forbidden_delete {
    return Intl.message(
      'ليس لديك صلاحية لحذف الموظفين',
      name: 'forbidden_delete',
      desc: '',
      args: [],
    );
  }

  /// `ليس لديك صلاحية لعرض هذا المورد`
  String get forbidden_view {
    return Intl.message(
      'ليس لديك صلاحية لعرض هذا المورد',
      name: 'forbidden_view',
      desc: '',
      args: [],
    );
  }

  /// `ليس لديك صلاحية لتعديل هذا المورد`
  String get forbidden_edit {
    return Intl.message(
      'ليس لديك صلاحية لتعديل هذا المورد',
      name: 'forbidden_edit',
      desc: '',
      args: [],
    );
  }

  /// `إلغاء`
  String get cancel {
    return Intl.message(
      'إلغاء',
      name: 'cancel',
      desc: '',
      args: [],
    );
  }

  /// `إغلاق`
  String get close {
    return Intl.message(
      'إغلاق',
      name: 'close',
      desc: '',
      args: [],
    );
  }

  /// `حفظ الموظف`
  String get saveEmployee {
    return Intl.message(
      'حفظ الموظف',
      name: 'saveEmployee',
      desc: '',
      args: [],
    );
  }

  /// `تفاصيل الموظف`
  String get employeeDetails {
    return Intl.message(
      'تفاصيل الموظف',
      name: 'employeeDetails',
      desc: '',
      args: [],
    );
  }

  /// `إضافة موظف جديد`
  String get addNewEmployee {
    return Intl.message(
      'إضافة موظف جديد',
      name: 'addNewEmployee',
      desc: '',
      args: [],
    );
  }

  /// `تعديل بيانات الموظف`
  String get editEmployee {
    return Intl.message(
      'تعديل بيانات الموظف',
      name: 'editEmployee',
      desc: '',
      args: [],
    );
  }

  /// `الاسم الكامل`
  String get fullName {
    return Intl.message(
      'الاسم الكامل',
      name: 'fullName',
      desc: '',
      args: [],
    );
  }

  /// `الجنس`
  String get gender {
    return Intl.message(
      'الجنس',
      name: 'gender',
      desc: '',
      args: [],
    );
  }

  /// `رقم الإقامة`
  String get iqamahNumber {
    return Intl.message(
      'رقم الإقامة',
      name: 'iqamahNumber',
      desc: '',
      args: [],
    );
  }

  /// `رقم الهوية`
  String get idNumber {
    return Intl.message(
      'رقم الهوية',
      name: 'idNumber',
      desc: '',
      args: [],
    );
  }

  /// `الجنسية`
  String get nationality {
    return Intl.message(
      'الجنسية',
      name: 'nationality',
      desc: '',
      args: [],
    );
  }

  /// `رقم الجواز`
  String get passportNumber {
    return Intl.message(
      'رقم الجواز',
      name: 'passportNumber',
      desc: '',
      args: [],
    );
  }

  /// `المسمى الوظيفي`
  String get jobTitle {
    return Intl.message(
      'المسمى الوظيفي',
      name: 'jobTitle',
      desc: '',
      args: [],
    );
  }

  /// `السكن`
  String get housing {
    return Intl.message(
      'السكن',
      name: 'housing',
      desc: '',
      args: [],
    );
  }

  /// `اسم المشروع`
  String get projectName {
    return Intl.message(
      'اسم المشروع',
      name: 'projectName',
      desc: '',
      args: [],
    );
  }

  /// `الهاتف`
  String get phone {
    return Intl.message(
      'الهاتف',
      name: 'phone',
      desc: '',
      args: [],
    );
  }

  /// `ملاحظات`
  String get notes {
    return Intl.message(
      'ملاحظات',
      name: 'notes',
      desc: '',
      args: [],
    );
  }

  /// `تاريخ الانضمام`
  String get joiningDate {
    return Intl.message(
      'تاريخ الانضمام',
      name: 'joiningDate',
      desc: '',
      args: [],
    );
  }

  /// `تاريخ المغادرة`
  String get leavingDate {
    return Intl.message(
      'تاريخ المغادرة',
      name: 'leavingDate',
      desc: '',
      args: [],
    );
  }

  /// `الرقم التسلسلي`
  String get serialNumber {
    return Intl.message(
      'الرقم التسلسلي',
      name: 'serialNumber',
      desc: '',
      args: [],
    );
  }

  /// `القضايا / المشاكل`
  String get casesIssues {
    return Intl.message(
      'القضايا / المشاكل',
      name: 'casesIssues',
      desc: '',
      args: [],
    );
  }

  /// `خطأ في الطباعة: {error}`
  String error_print(Object error) {
    return Intl.message(
      'خطأ في الطباعة: $error',
      name: 'error_print',
      desc: '',
      args: [error],
    );
  }

  /// `خطأ: {error}`
  String error_generic(Object error) {
    return Intl.message(
      'خطأ: $error',
      name: 'error_generic',
      desc: '',
      args: [error],
    );
  }

  /// `تم الحفظ بنجاح`
  String get snack_save_success {
    return Intl.message(
      'تم الحفظ بنجاح',
      name: 'snack_save_success',
      desc: '',
      args: [],
    );
  }

  /// `فشل الحفظ`
  String get snack_save_failed {
    return Intl.message(
      'فشل الحفظ',
      name: 'snack_save_failed',
      desc: '',
      args: [],
    );
  }

  /// `تصفية الموظفين`
  String get filterEmployeesTitle {
    return Intl.message(
      'تصفية الموظفين',
      name: 'filterEmployeesTitle',
      desc: '',
      args: [],
    );
  }

  /// `مسح الفلاتر`
  String get clearFilters {
    return Intl.message(
      'مسح الفلاتر',
      name: 'clearFilters',
      desc: '',
      args: [],
    );
  }

  /// `بحث`
  String get search {
    return Intl.message(
      'بحث',
      name: 'search',
      desc: '',
      args: [],
    );
  }

  /// `ابحث بالاسم، الهوية أو الوظيفة...`
  String get searchHint {
    return Intl.message(
      'ابحث بالاسم، الهوية أو الوظيفة...',
      name: 'searchHint',
      desc: '',
      args: [],
    );
  }

  /// `إدارة المستخدمين`
  String get usersManagementTitle {
    return Intl.message(
      'إدارة المستخدمين',
      name: 'usersManagementTitle',
      desc: '',
      args: [],
    );
  }

  /// `العودة للوحة التحكم`
  String get backToDashboard {
    return Intl.message(
      'العودة للوحة التحكم',
      name: 'backToDashboard',
      desc: '',
      args: [],
    );
  }

  /// `إضافة مستخدم`
  String get addUser {
    return Intl.message(
      'إضافة مستخدم',
      name: 'addUser',
      desc: '',
      args: [],
    );
  }

  /// `تحديث القائمة`
  String get refreshList {
    return Intl.message(
      'تحديث القائمة',
      name: 'refreshList',
      desc: '',
      args: [],
    );
  }

  /// `تسجيل الخروج`
  String get logout {
    return Intl.message(
      'تسجيل الخروج',
      name: 'logout',
      desc: '',
      args: [],
    );
  }

  /// `لا يوجد مستخدمين حالياً`
  String get noUsersYet {
    return Intl.message(
      'لا يوجد مستخدمين حالياً',
      name: 'noUsersYet',
      desc: '',
      args: [],
    );
  }

  /// `اضغط (+) لإضافة مستخدم جديد`
  String get pressAddToCreateUser {
    return Intl.message(
      'اضغط (+) لإضافة مستخدم جديد',
      name: 'pressAddToCreateUser',
      desc: '',
      args: [],
    );
  }

  /// `تم إضافة المستخدم بنجاح`
  String get userAddedSuccess {
    return Intl.message(
      'تم إضافة المستخدم بنجاح',
      name: 'userAddedSuccess',
      desc: '',
      args: [],
    );
  }

  /// `تم تحديث المستخدم بنجاح`
  String get userUpdatedSuccess {
    return Intl.message(
      'تم تحديث المستخدم بنجاح',
      name: 'userUpdatedSuccess',
      desc: '',
      args: [],
    );
  }

  /// `حذف مستخدم`
  String get confirmDeleteUserTitle {
    return Intl.message(
      'حذف مستخدم',
      name: 'confirmDeleteUserTitle',
      desc: '',
      args: [],
    );
  }

  /// `هل أنت متأكد من حذف هذا المستخدم؟`
  String get confirmDeleteUserContent {
    return Intl.message(
      'هل أنت متأكد من حذف هذا المستخدم؟',
      name: 'confirmDeleteUserContent',
      desc: '',
      args: [],
    );
  }

  /// `حذف`
  String get delete {
    return Intl.message(
      'حذف',
      name: 'delete',
      desc: '',
      args: [],
    );
  }

  /// `تم حذف المستخدم بنجاح`
  String get userDeletedSuccess {
    return Intl.message(
      'تم حذف المستخدم بنجاح',
      name: 'userDeletedSuccess',
      desc: '',
      args: [],
    );
  }

  /// `المعرف`
  String get col_id {
    return Intl.message(
      'المعرف',
      name: 'col_id',
      desc: '',
      args: [],
    );
  }

  /// `م`
  String get col_sn {
    return Intl.message(
      'م',
      name: 'col_sn',
      desc: '',
      args: [],
    );
  }

  /// `الاسم`
  String get col_name {
    return Intl.message(
      'الاسم',
      name: 'col_name',
      desc: '',
      args: [],
    );
  }

  /// `الإقامة`
  String get col_iqamah {
    return Intl.message(
      'الإقامة',
      name: 'col_iqamah',
      desc: '',
      args: [],
    );
  }

  /// `رقم الهوية`
  String get col_id_number {
    return Intl.message(
      'رقم الهوية',
      name: 'col_id_number',
      desc: '',
      args: [],
    );
  }

  /// `الجنسية`
  String get col_nationality {
    return Intl.message(
      'الجنسية',
      name: 'col_nationality',
      desc: '',
      args: [],
    );
  }

  /// `الهاتف`
  String get col_phone {
    return Intl.message(
      'الهاتف',
      name: 'col_phone',
      desc: '',
      args: [],
    );
  }

  /// `الإجراءات`
  String get col_actions {
    return Intl.message(
      'الإجراءات',
      name: 'col_actions',
      desc: '',
      args: [],
    );
  }

  /// `تعديل`
  String get action_edit {
    return Intl.message(
      'تعديل',
      name: 'action_edit',
      desc: '',
      args: [],
    );
  }

  /// `حذف`
  String get action_delete {
    return Intl.message(
      'حذف',
      name: 'action_delete',
      desc: '',
      args: [],
    );
  }

  /// `المرفقات`
  String get action_attachments {
    return Intl.message(
      'المرفقات',
      name: 'action_attachments',
      desc: '',
      args: [],
    );
  }

  /// `عرض التفاصيل`
  String get action_view_details {
    return Intl.message(
      'عرض التفاصيل',
      name: 'action_view_details',
      desc: '',
      args: [],
    );
  }

  /// `لم يتم العثور على موظفين`
  String get noEmployeesFound {
    return Intl.message(
      'لم يتم العثور على موظفين',
      name: 'noEmployeesFound',
      desc: '',
      args: [],
    );
  }

  /// `إدارة الموظفين`
  String get employeeManagement {
    return Intl.message(
      'إدارة الموظفين',
      name: 'employeeManagement',
      desc: '',
      args: [],
    );
  }

  /// `المحدد: {count}`
  String selectedEmployees(Object count) {
    return Intl.message(
      'المحدد: $count',
      name: 'selectedEmployees',
      desc: '',
      args: [count],
    );
  }

  /// `طباعة الموظفين`
  String get printEmployees {
    return Intl.message(
      'طباعة الموظفين',
      name: 'printEmployees',
      desc: '',
      args: [],
    );
  }

  /// `حذف الكل`
  String get deleteAll {
    return Intl.message(
      'حذف الكل',
      name: 'deleteAll',
      desc: '',
      args: [],
    );
  }

  /// `استيراد Excel`
  String get importExcel {
    return Intl.message(
      'استيراد Excel',
      name: 'importExcel',
      desc: '',
      args: [],
    );
  }

  /// `تصدير Excel`
  String get exportExcel {
    return Intl.message(
      'تصدير Excel',
      name: 'exportExcel',
      desc: '',
      args: [],
    );
  }

  /// `إضافة موظف`
  String get addEmployee {
    return Intl.message(
      'إضافة موظف',
      name: 'addEmployee',
      desc: '',
      args: [],
    );
  }

  /// `إغلاق البحث`
  String get closeSearch {
    return Intl.message(
      'إغلاق البحث',
      name: 'closeSearch',
      desc: '',
      args: [],
    );
  }

  /// `تحديد متعدد`
  String get selectMultiple {
    return Intl.message(
      'تحديد متعدد',
      name: 'selectMultiple',
      desc: '',
      args: [],
    );
  }

  /// `إلغاء التحديد`
  String get cancelSelection {
    return Intl.message(
      'إلغاء التحديد',
      name: 'cancelSelection',
      desc: '',
      args: [],
    );
  }

  /// `بحث بالاسم، الإقامة، الهوية أو الوظيفة...`
  String get searchHintDetailed {
    return Intl.message(
      'بحث بالاسم، الإقامة، الهوية أو الوظيفة...',
      name: 'searchHintDetailed',
      desc: '',
      args: [],
    );
  }

  /// `تحديد الكل`
  String get selectAll {
    return Intl.message(
      'تحديد الكل',
      name: 'selectAll',
      desc: '',
      args: [],
    );
  }

  /// `إلغاء تحديد الكل`
  String get deselectAll {
    return Intl.message(
      'إلغاء تحديد الكل',
      name: 'deselectAll',
      desc: '',
      args: [],
    );
  }

  /// `تحديث السكن`
  String get updateHousing {
    return Intl.message(
      'تحديث السكن',
      name: 'updateHousing',
      desc: '',
      args: [],
    );
  }

  /// `حذف المحدد`
  String get deleteSelected {
    return Intl.message(
      'حذف المحدد',
      name: 'deleteSelected',
      desc: '',
      args: [],
    );
  }

  /// `تحديث`
  String get refresh {
    return Intl.message(
      'تحديث',
      name: 'refresh',
      desc: '',
      args: [],
    );
  }

  /// `إجمالي الموظفين: {count}`
  String totalEmployees(Object count) {
    return Intl.message(
      'إجمالي الموظفين: $count',
      name: 'totalEmployees',
      desc: '',
      args: [count],
    );
  }

  /// `صفحة {page}`
  String page(Object page) {
    return Intl.message(
      'صفحة $page',
      name: 'page',
      desc: '',
      args: [page],
    );
  }

  /// `تأكيد حذف الكل`
  String get confirmDeleteAll {
    return Intl.message(
      'تأكيد حذف الكل',
      name: 'confirmDeleteAll',
      desc: '',
      args: [],
    );
  }

  /// `هل أنت متأكد من حذف جميع الموظفين؟ لا يمكن التراجع عن هذا الإجراء.`
  String get confirmDeleteAllMessage {
    return Intl.message(
      'هل أنت متأكد من حذف جميع الموظفين؟ لا يمكن التراجع عن هذا الإجراء.',
      name: 'confirmDeleteAllMessage',
      desc: '',
      args: [],
    );
  }

  /// `إلغاء`
  String get cancelBtn {
    return Intl.message(
      'إلغاء',
      name: 'cancelBtn',
      desc: '',
      args: [],
    );
  }

  /// `حذف`
  String get deleteBtn {
    return Intl.message(
      'حذف',
      name: 'deleteBtn',
      desc: '',
      args: [],
    );
  }

  /// `تأكيد الحذف`
  String get confirmBatchDelete {
    return Intl.message(
      'تأكيد الحذف',
      name: 'confirmBatchDelete',
      desc: '',
      args: [],
    );
  }

  /// `هل أنت متأكد من حذف {count} موظف؟`
  String confirmBatchDeleteMessage(Object count) {
    return Intl.message(
      'هل أنت متأكد من حذف $count موظف؟',
      name: 'confirmBatchDeleteMessage',
      desc: '',
      args: [count],
    );
  }

  /// `تحديث السكن`
  String get updateHousingDialog {
    return Intl.message(
      'تحديث السكن',
      name: 'updateHousingDialog',
      desc: '',
      args: [],
    );
  }

  /// `اسم السكن الجديد`
  String get newHousing {
    return Intl.message(
      'اسم السكن الجديد',
      name: 'newHousing',
      desc: '',
      args: [],
    );
  }

  /// `مثال: سكن المزاحمية`
  String get newHousingHint {
    return Intl.message(
      'مثال: سكن المزاحمية',
      name: 'newHousingHint',
      desc: '',
      args: [],
    );
  }

  /// `تأكيد التحديث`
  String get confirmHousingUpdate {
    return Intl.message(
      'تأكيد التحديث',
      name: 'confirmHousingUpdate',
      desc: '',
      args: [],
    );
  }

  /// `تحديث السكن لـ {count} موظف إلى "{housing}"؟`
  String confirmHousingUpdateMessage(Object count, Object housing) {
    return Intl.message(
      'تحديث السكن لـ $count موظف إلى "$housing"؟',
      name: 'confirmHousingUpdateMessage',
      desc: '',
      args: [count, housing],
    );
  }

  /// `تحديث`
  String get updateBtn {
    return Intl.message(
      'تحديث',
      name: 'updateBtn',
      desc: '',
      args: [],
    );
  }

  /// `الاسم`
  String get employeeName {
    return Intl.message(
      'الاسم',
      name: 'employeeName',
      desc: '',
      args: [],
    );
  }

  /// `الإقامة`
  String get iqamah {
    return Intl.message(
      'الإقامة',
      name: 'iqamah',
      desc: '',
      args: [],
    );
  }

  /// `الهوية الوطنية`
  String get nationalId {
    return Intl.message(
      'الهوية الوطنية',
      name: 'nationalId',
      desc: '',
      args: [],
    );
  }

  /// `الهاتف`
  String get phoneNumber {
    return Intl.message(
      'الهاتف',
      name: 'phoneNumber',
      desc: '',
      args: [],
    );
  }

  /// `الإجراءات`
  String get actions {
    return Intl.message(
      'الإجراءات',
      name: 'actions',
      desc: '',
      args: [],
    );
  }

  /// `تعديل`
  String get modify {
    return Intl.message(
      'تعديل',
      name: 'modify',
      desc: '',
      args: [],
    );
  }

  /// `المرفقات`
  String get attachments {
    return Intl.message(
      'المرفقات',
      name: 'attachments',
      desc: '',
      args: [],
    );
  }

  /// `قضايا الموظف`
  String get employeeCases {
    return Intl.message(
      'قضايا الموظف',
      name: 'employeeCases',
      desc: '',
      args: [],
    );
  }

  /// `لا يوجد موظفين`
  String get noEmployees {
    return Intl.message(
      'لا يوجد موظفين',
      name: 'noEmployees',
      desc: '',
      args: [],
    );
  }

  /// `تأكيد الحذف`
  String get deleteConfirmation {
    return Intl.message(
      'تأكيد الحذف',
      name: 'deleteConfirmation',
      desc: '',
      args: [],
    );
  }

  /// `هل أنت متأكد من حذف الموظف "{name}"؟`
  String deleteEmployeeMessage(Object name) {
    return Intl.message(
      'هل أنت متأكد من حذف الموظف "$name"؟',
      name: 'deleteEmployeeMessage',
      desc: '',
      args: [name],
    );
  }

  /// `البحث عن موظفين`
  String get searchEmployees {
    return Intl.message(
      'البحث عن موظفين',
      name: 'searchEmployees',
      desc: '',
      args: [],
    );
  }

  /// `بحث`
  String get searchBtn {
    return Intl.message(
      'بحث',
      name: 'searchBtn',
      desc: '',
      args: [],
    );
  }

  /// `محدد`
  String get selected {
    return Intl.message(
      'محدد',
      name: 'selected',
      desc: '',
      args: [],
    );
  }

  /// `غير معروف`
  String get unknown {
    return Intl.message(
      'غير معروف',
      name: 'unknown',
      desc: '',
      args: [],
    );
  }

  /// `خطأ في الطباعة:`
  String get printError {
    return Intl.message(
      'خطأ في الطباعة:',
      name: 'printError',
      desc: '',
      args: [],
    );
  }

  /// `تم حذف جميع الموظفين بنجاح`
  String get allEmployeesDeleted {
    return Intl.message(
      'تم حذف جميع الموظفين بنجاح',
      name: 'allEmployeesDeleted',
      desc: '',
      args: [],
    );
  }

  /// `فشل في حذف الموظفين`
  String get deleteEmployeesFailed {
    return Intl.message(
      'فشل في حذف الموظفين',
      name: 'deleteEmployeesFailed',
      desc: '',
      args: [],
    );
  }

  /// `خطأ أثناء حذف الكل:`
  String get deleteAllError {
    return Intl.message(
      'خطأ أثناء حذف الكل:',
      name: 'deleteAllError',
      desc: '',
      args: [],
    );
  }

  /// `هل أنت متأكد من حذف`
  String get deleteConfirmationMessage {
    return Intl.message(
      'هل أنت متأكد من حذف',
      name: 'deleteConfirmationMessage',
      desc: '',
      args: [],
    );
  }

  /// `إلى`
  String get to {
    return Intl.message(
      'إلى',
      name: 'to',
      desc: '',
      args: [],
    );
  }

  /// `موظف`
  String get employee {
    return Intl.message(
      'موظف',
      name: 'employee',
      desc: '',
      args: [],
    );
  }

  /// `عدد المساكن`
  String get numberOfHousings {
    return Intl.message(
      'عدد المساكن',
      name: 'numberOfHousings',
      desc: '',
      args: [],
    );
  }

  /// `رقم السكن`
  String get housingNumber {
    return Intl.message(
      'رقم السكن',
      name: 'housingNumber',
      desc: '',
      args: [],
    );
  }

  /// `مرخص`
  String get licensed {
    return Intl.message(
      'مرخص',
      name: 'licensed',
      desc: '',
      args: [],
    );
  }

  /// `الإيجار المستحق`
  String get rentDue {
    return Intl.message(
      'الإيجار المستحق',
      name: 'rentDue',
      desc: '',
      args: [],
    );
  }

  /// `إضافة سكن جديد`
  String get addNewHousing {
    return Intl.message(
      'إضافة سكن جديد',
      name: 'addNewHousing',
      desc: '',
      args: [],
    );
  }

  /// `اسم السكن`
  String get housingName {
    return Intl.message(
      'اسم السكن',
      name: 'housingName',
      desc: '',
      args: [],
    );
  }

  /// `نوع السكن`
  String get housingType {
    return Intl.message(
      'نوع السكن',
      name: 'housingType',
      desc: '',
      args: [],
    );
  }

  /// `ملك`
  String get ownership {
    return Intl.message(
      'ملك',
      name: 'ownership',
      desc: '',
      args: [],
    );
  }

  /// `إيجار`
  String get rental {
    return Intl.message(
      'إيجار',
      name: 'rental',
      desc: '',
      args: [],
    );
  }

  /// `عدد الغرف`
  String get roomsCount {
    return Intl.message(
      'عدد الغرف',
      name: 'roomsCount',
      desc: '',
      args: [],
    );
  }

  /// `قيمة السكن`
  String get housingValue {
    return Intl.message(
      'قيمة السكن',
      name: 'housingValue',
      desc: '',
      args: [],
    );
  }

  /// `تاريخ استحقاق الإيجار`
  String get rentDueDate {
    return Intl.message(
      'تاريخ استحقاق الإيجار',
      name: 'rentDueDate',
      desc: '',
      args: [],
    );
  }

  /// `الإيجار المدفوع`
  String get rentPaid {
    return Intl.message(
      'الإيجار المدفوع',
      name: 'rentPaid',
      desc: '',
      args: [],
    );
  }

  /// `رخصة السكن`
  String get housingLicense {
    return Intl.message(
      'رخصة السكن',
      name: 'housingLicense',
      desc: '',
      args: [],
    );
  }

  /// `اختر ملف الرخصة`
  String get chooseLicenseFile {
    return Intl.message(
      'اختر ملف الرخصة',
      name: 'chooseLicenseFile',
      desc: '',
      args: [],
    );
  }

  /// `الأنواع المسموحة: PDF, JPG, JPEG, PNG`
  String get allowedFileTypes {
    return Intl.message(
      'الأنواع المسموحة: PDF, JPG, JPEG, PNG',
      name: 'allowedFileTypes',
      desc: '',
      args: [],
    );
  }

  /// `لم يتم اختيار ملف رخصة`
  String get noLicenseFileChosen {
    return Intl.message(
      'لم يتم اختيار ملف رخصة',
      name: 'noLicenseFileChosen',
      desc: '',
      args: [],
    );
  }

  /// `إضافة سكن`
  String get addHousing {
    return Intl.message(
      'إضافة سكن',
      name: 'addHousing',
      desc: '',
      args: [],
    );
  }

  /// `تعديل سكن`
  String get editHousing {
    return Intl.message(
      'تعديل سكن',
      name: 'editHousing',
      desc: '',
      args: [],
    );
  }

  /// `اختر ملف جديد`
  String get chooseNewFile {
    return Intl.message(
      'اختر ملف جديد',
      name: 'chooseNewFile',
      desc: '',
      args: [],
    );
  }

  /// `الرخصة الحالية`
  String get existingLicense {
    return Intl.message(
      'الرخصة الحالية',
      name: 'existingLicense',
      desc: '',
      args: [],
    );
  }

  /// `لا توجد رخصة حالياً`
  String get noLicenseCurrently {
    return Intl.message(
      'لا توجد رخصة حالياً',
      name: 'noLicenseCurrently',
      desc: '',
      args: [],
    );
  }

  /// `حفظ التغييرات`
  String get saveChanges {
    return Intl.message(
      'حفظ التغييرات',
      name: 'saveChanges',
      desc: '',
      args: [],
    );
  }

  /// `الرجاء إدخال`
  String get pleaseEnter {
    return Intl.message(
      'الرجاء إدخال',
      name: 'pleaseEnter',
      desc: '',
      args: [],
    );
  }

  /// `الرجاء إدخال قيمة صحيحة لـ`
  String get pleaseEnterValid {
    return Intl.message(
      'الرجاء إدخال قيمة صحيحة لـ',
      name: 'pleaseEnterValid',
      desc: '',
      args: [],
    );
  }

  /// `خطأ أثناء اختيار ملف الرخصة`
  String get errorPickingLicenseFile {
    return Intl.message(
      'خطأ أثناء اختيار ملف الرخصة',
      name: 'errorPickingLicenseFile',
      desc: '',
      args: [],
    );
  }

  /// `إدارة المباني`
  String get manageBuildings {
    return Intl.message(
      'إدارة المباني',
      name: 'manageBuildings',
      desc: '',
      args: [],
    );
  }

  /// `بحث في المباني:`
  String get searchBuildings {
    return Intl.message(
      'بحث في المباني:',
      name: 'searchBuildings',
      desc: '',
      args: [],
    );
  }

  /// `ابحث باسم المبنى أو السكن التابع له`
  String get searchBuildingsHint {
    return Intl.message(
      'ابحث باسم المبنى أو السكن التابع له',
      name: 'searchBuildingsHint',
      desc: '',
      args: [],
    );
  }

  /// `لا يوجد مباني حالياً`
  String get noBuildingsYet {
    return Intl.message(
      'لا يوجد مباني حالياً',
      name: 'noBuildingsYet',
      desc: '',
      args: [],
    );
  }

  /// `إضافة أول مبنى`
  String get addFirstBuilding {
    return Intl.message(
      'إضافة أول مبنى',
      name: 'addFirstBuilding',
      desc: '',
      args: [],
    );
  }

  /// `إضافة مبنى جديد`
  String get addNewBuilding {
    return Intl.message(
      'إضافة مبنى جديد',
      name: 'addNewBuilding',
      desc: '',
      args: [],
    );
  }

  /// `تعديل المبنى`
  String get editBuilding {
    return Intl.message(
      'تعديل المبنى',
      name: 'editBuilding',
      desc: '',
      args: [],
    );
  }

  /// `اسم المبنى`
  String get buildingName {
    return Intl.message(
      'اسم المبنى',
      name: 'buildingName',
      desc: '',
      args: [],
    );
  }

  /// `عدد الطوابق`
  String get floorsCount {
    return Intl.message(
      'عدد الطوابق',
      name: 'floorsCount',
      desc: '',
      args: [],
    );
  }

  /// `الغرف الفعلية`
  String get actualRooms {
    return Intl.message(
      'الغرف الفعلية',
      name: 'actualRooms',
      desc: '',
      args: [],
    );
  }

  /// `حذف المبنى`
  String get deleteBuilding {
    return Intl.message(
      'حذف المبنى',
      name: 'deleteBuilding',
      desc: '',
      args: [],
    );
  }

  /// `هل أنت متأكد من حذف هذا المبنى؟`
  String get confirmDeleteBuilding {
    return Intl.message(
      'هل أنت متأكد من حذف هذا المبنى؟',
      name: 'confirmDeleteBuilding',
      desc: '',
      args: [],
    );
  }

  /// `تم إضافة المبنى بنجاح`
  String get buildingAddedSuccess {
    return Intl.message(
      'تم إضافة المبنى بنجاح',
      name: 'buildingAddedSuccess',
      desc: '',
      args: [],
    );
  }

  /// `تم تحديث المبنى بنجاح`
  String get buildingUpdatedSuccess {
    return Intl.message(
      'تم تحديث المبنى بنجاح',
      name: 'buildingUpdatedSuccess',
      desc: '',
      args: [],
    );
  }

  /// `تم حذف المبنى بنجاح`
  String get buildingDeletedSuccess {
    return Intl.message(
      'تم حذف المبنى بنجاح',
      name: 'buildingDeletedSuccess',
      desc: '',
      args: [],
    );
  }

  /// `يرجى اختيار سكن`
  String get selectHousing {
    return Intl.message(
      'يرجى اختيار سكن',
      name: 'selectHousing',
      desc: '',
      args: [],
    );
  }

  /// `عدد المباني: `
  String get buildingsCount {
    return Intl.message(
      'عدد المباني: ',
      name: 'buildingsCount',
      desc: '',
      args: [],
    );
  }

  /// `عدد المباني`
  String get buildingsCountTitle {
    return Intl.message(
      'عدد المباني',
      name: 'buildingsCountTitle',
      desc: '',
      args: [],
    );
  }

  /// `إدارة الغرف`
  String get roomsManagement {
    return Intl.message(
      'إدارة الغرف',
      name: 'roomsManagement',
      desc: '',
      args: [],
    );
  }

  /// `تصفية الغرف`
  String get filterRooms {
    return Intl.message(
      'تصفية الغرف',
      name: 'filterRooms',
      desc: '',
      args: [],
    );
  }

  /// `تصفية حسب المبنى`
  String get filterByBuilding {
    return Intl.message(
      'تصفية حسب المبنى',
      name: 'filterByBuilding',
      desc: '',
      args: [],
    );
  }

  /// `جميع المباني`
  String get allBuildings {
    return Intl.message(
      'جميع المباني',
      name: 'allBuildings',
      desc: '',
      args: [],
    );
  }

  /// `ابحث باسم الغرفة أو المبنى أو الحالة`
  String get searchRoomsHint {
    return Intl.message(
      'ابحث باسم الغرفة أو المبنى أو الحالة',
      name: 'searchRoomsHint',
      desc: '',
      args: [],
    );
  }

  /// `عدد الغرف:`
  String get numberOfRooms {
    return Intl.message(
      'عدد الغرف:',
      name: 'numberOfRooms',
      desc: '',
      args: [],
    );
  }

  /// `لا توجد غرف بعد`
  String get noRoomsYet {
    return Intl.message(
      'لا توجد غرف بعد',
      name: 'noRoomsYet',
      desc: '',
      args: [],
    );
  }

  /// `إضافة أول غرفة`
  String get addFirstRoom {
    return Intl.message(
      'إضافة أول غرفة',
      name: 'addFirstRoom',
      desc: '',
      args: [],
    );
  }

  /// `إضافة غرفة جديدة`
  String get addNewRoom {
    return Intl.message(
      'إضافة غرفة جديدة',
      name: 'addNewRoom',
      desc: '',
      args: [],
    );
  }

  /// `تعديل الغرفة`
  String get editRoom {
    return Intl.message(
      'تعديل الغرفة',
      name: 'editRoom',
      desc: '',
      args: [],
    );
  }

  /// `اسم الغرفة`
  String get roomName {
    return Intl.message(
      'اسم الغرفة',
      name: 'roomName',
      desc: '',
      args: [],
    );
  }

  /// `المبنى`
  String get building {
    return Intl.message(
      'المبنى',
      name: 'building',
      desc: '',
      args: [],
    );
  }

  /// `حالة الغرفة`
  String get roomStatus {
    return Intl.message(
      'حالة الغرفة',
      name: 'roomStatus',
      desc: '',
      args: [],
    );
  }

  /// `عدد الأسرة`
  String get bedsCount {
    return Intl.message(
      'عدد الأسرة',
      name: 'bedsCount',
      desc: '',
      args: [],
    );
  }

  /// `المقيمين`
  String get residentsCount {
    return Intl.message(
      'المقيمين',
      name: 'residentsCount',
      desc: '',
      args: [],
    );
  }

  /// `ملاحظات الغرفة`
  String get roomNotes {
    return Intl.message(
      'ملاحظات الغرفة',
      name: 'roomNotes',
      desc: '',
      args: [],
    );
  }

  /// `حذف الغرفة`
  String get deleteRoom {
    return Intl.message(
      'حذف الغرفة',
      name: 'deleteRoom',
      desc: '',
      args: [],
    );
  }

  /// `هل أنت متأكد من حذف هذه الغرفة؟`
  String get confirmDeleteRoom {
    return Intl.message(
      'هل أنت متأكد من حذف هذه الغرفة؟',
      name: 'confirmDeleteRoom',
      desc: '',
      args: [],
    );
  }

  /// `تم إضافة الغرفة بنجاح`
  String get roomAddedSuccess {
    return Intl.message(
      'تم إضافة الغرفة بنجاح',
      name: 'roomAddedSuccess',
      desc: '',
      args: [],
    );
  }

  /// `تم تحديث الغرفة بنجاح`
  String get roomUpdatedSuccess {
    return Intl.message(
      'تم تحديث الغرفة بنجاح',
      name: 'roomUpdatedSuccess',
      desc: '',
      args: [],
    );
  }

  /// `تم حذف الغرفة بنجاح`
  String get roomDeletedSuccess {
    return Intl.message(
      'تم حذف الغرفة بنجاح',
      name: 'roomDeletedSuccess',
      desc: '',
      args: [],
    );
  }

  /// `مشغولة`
  String get occupiedStatus {
    return Intl.message(
      'مشغولة',
      name: 'occupiedStatus',
      desc: '',
      args: [],
    );
  }

  /// `فارغة`
  String get emptyStatus {
    return Intl.message(
      'فارغة',
      name: 'emptyStatus',
      desc: '',
      args: [],
    );
  }

  /// `تحت الصيانة`
  String get underMaintenanceStatus {
    return Intl.message(
      'تحت الصيانة',
      name: 'underMaintenanceStatus',
      desc: '',
      args: [],
    );
  }

  /// `مغلقة`
  String get closedStatus {
    return Intl.message(
      'مغلقة',
      name: 'closedStatus',
      desc: '',
      args: [],
    );
  }

  /// `يجب إضافة مبنى أولاً`
  String get mustAddBuildingFirst {
    return Intl.message(
      'يجب إضافة مبنى أولاً',
      name: 'mustAddBuildingFirst',
      desc: '',
      args: [],
    );
  }

  /// `الذهاب إلى المباني`
  String get goToBuildings {
    return Intl.message(
      'الذهاب إلى المباني',
      name: 'goToBuildings',
      desc: '',
      args: [],
    );
  }

  /// `إضافة غرفة`
  String get addRoom {
    return Intl.message(
      'إضافة غرفة',
      name: 'addRoom',
      desc: '',
      args: [],
    );
  }

  /// `لا توجد مباني متاحة. يرجى إضافة مبنى أولاً.`
  String get roomsMustAddBuildingFirst {
    return Intl.message(
      'لا توجد مباني متاحة. يرجى إضافة مبنى أولاً.',
      name: 'roomsMustAddBuildingFirst',
      desc: '',
      args: [],
    );
  }

  /// `لا توجد مباني متاحة.`
  String get roomsNoBuildings {
    return Intl.message(
      'لا توجد مباني متاحة.',
      name: 'roomsNoBuildings',
      desc: '',
      args: [],
    );
  }

  /// `يرجى اختيار مبنى`
  String get roomsSelectBuilding {
    return Intl.message(
      'يرجى اختيار مبنى',
      name: 'roomsSelectBuilding',
      desc: '',
      args: [],
    );
  }

  /// `تصفية حسب المبنى`
  String get roomsBuildingFilter {
    return Intl.message(
      'تصفية حسب المبنى',
      name: 'roomsBuildingFilter',
      desc: '',
      args: [],
    );
  }

  /// `البحث في الغرف...`
  String get roomsSearchHint {
    return Intl.message(
      'البحث في الغرف...',
      name: 'roomsSearchHint',
      desc: '',
      args: [],
    );
  }

  /// `إدارة المشاريع`
  String get projectsManagement {
    return Intl.message(
      'إدارة المشاريع',
      name: 'projectsManagement',
      desc: '',
      args: [],
    );
  }

  /// `بحث في المشاريع:`
  String get searchProjects {
    return Intl.message(
      'بحث في المشاريع:',
      name: 'searchProjects',
      desc: '',
      args: [],
    );
  }

  /// `ابحث باسم المشروع أو الكود أو المدير`
  String get searchProjectsHint {
    return Intl.message(
      'ابحث باسم المشروع أو الكود أو المدير',
      name: 'searchProjectsHint',
      desc: '',
      args: [],
    );
  }

  /// `عدد المشاريع:`
  String get numberOfProjects {
    return Intl.message(
      'عدد المشاريع:',
      name: 'numberOfProjects',
      desc: '',
      args: [],
    );
  }

  /// `لا يوجد مشاريع بعد`
  String get noProjectsYet {
    return Intl.message(
      'لا يوجد مشاريع بعد',
      name: 'noProjectsYet',
      desc: '',
      args: [],
    );
  }

  /// `إضافة أول مشروع`
  String get addFirstProject {
    return Intl.message(
      'إضافة أول مشروع',
      name: 'addFirstProject',
      desc: '',
      args: [],
    );
  }

  /// `إضافة مشروع جديد`
  String get addNewProject {
    return Intl.message(
      'إضافة مشروع جديد',
      name: 'addNewProject',
      desc: '',
      args: [],
    );
  }

  /// `تعديل المشروع`
  String get editProject {
    return Intl.message(
      'تعديل المشروع',
      name: 'editProject',
      desc: '',
      args: [],
    );
  }

  /// `كود المشروع`
  String get projectCode {
    return Intl.message(
      'كود المشروع',
      name: 'projectCode',
      desc: '',
      args: [],
    );
  }

  /// `حالة المشروع`
  String get projectStatus {
    return Intl.message(
      'حالة المشروع',
      name: 'projectStatus',
      desc: '',
      args: [],
    );
  }

  /// `موقع المشروع`
  String get projectLocation {
    return Intl.message(
      'موقع المشروع',
      name: 'projectLocation',
      desc: '',
      args: [],
    );
  }

  /// `مدير المشروع`
  String get projectManager {
    return Intl.message(
      'مدير المشروع',
      name: 'projectManager',
      desc: '',
      args: [],
    );
  }

  /// `حذف المشروع`
  String get deleteProject {
    return Intl.message(
      'حذف المشروع',
      name: 'deleteProject',
      desc: '',
      args: [],
    );
  }

  /// `هل أنت متأكد من حذف هذا المشروع؟`
  String get confirmDeleteProject {
    return Intl.message(
      'هل أنت متأكد من حذف هذا المشروع؟',
      name: 'confirmDeleteProject',
      desc: '',
      args: [],
    );
  }

  /// `تم إضافة المشروع بنجاح`
  String get projectAddedSuccess {
    return Intl.message(
      'تم إضافة المشروع بنجاح',
      name: 'projectAddedSuccess',
      desc: '',
      args: [],
    );
  }

  /// `تم تحديث المشروع بنجاح`
  String get projectUpdatedSuccess {
    return Intl.message(
      'تم تحديث المشروع بنجاح',
      name: 'projectUpdatedSuccess',
      desc: '',
      args: [],
    );
  }

  /// `تم حذف المشروع بنجاح`
  String get projectDeletedSuccess {
    return Intl.message(
      'تم حذف المشروع بنجاح',
      name: 'projectDeletedSuccess',
      desc: '',
      args: [],
    );
  }

  /// `منتهي`
  String get projectStatusCompleted {
    return Intl.message(
      'منتهي',
      name: 'projectStatusCompleted',
      desc: '',
      args: [],
    );
  }

  /// `قائم`
  String get projectStatusActive {
    return Intl.message(
      'قائم',
      name: 'projectStatusActive',
      desc: '',
      args: [],
    );
  }

  /// `تم التسليم`
  String get projectStatusHandedOver {
    return Intl.message(
      'تم التسليم',
      name: 'projectStatusHandedOver',
      desc: '',
      args: [],
    );
  }

  /// `تم التمديد`
  String get projectStatusExtended {
    return Intl.message(
      'تم التمديد',
      name: 'projectStatusExtended',
      desc: '',
      args: [],
    );
  }

  /// `اضغط على زر (+) لإضافة مشروع جديد`
  String get pressAddToCreateProject {
    return Intl.message(
      'اضغط على زر (+) لإضافة مشروع جديد',
      name: 'pressAddToCreateProject',
      desc: '',
      args: [],
    );
  }

  /// `إضافة المشروع`
  String get addProject {
    return Intl.message(
      'إضافة المشروع',
      name: 'addProject',
      desc: '',
      args: [],
    );
  }

  /// `المشروع`
  String get projectsFilter {
    return Intl.message(
      'المشروع',
      name: 'projectsFilter',
      desc: '',
      args: [],
    );
  }

  /// `المبنى`
  String get buildingsFilter {
    return Intl.message(
      'المبنى',
      name: 'buildingsFilter',
      desc: '',
      args: [],
    );
  }

  /// `السكن`
  String get housingFilter {
    return Intl.message(
      'السكن',
      name: 'housingFilter',
      desc: '',
      args: [],
    );
  }

  /// `نوع العقد`
  String get contractTypeFilter {
    return Intl.message(
      'نوع العقد',
      name: 'contractTypeFilter',
      desc: '',
      args: [],
    );
  }

  /// `ترتيب حسب`
  String get sortBy {
    return Intl.message(
      'ترتيب حسب',
      name: 'sortBy',
      desc: '',
      args: [],
    );
  }

  /// `الاسم`
  String get sortByName {
    return Intl.message(
      'الاسم',
      name: 'sortByName',
      desc: '',
      args: [],
    );
  }

  /// `تاريخ الالتحاق`
  String get sortByJoiningDate {
    return Intl.message(
      'تاريخ الالتحاق',
      name: 'sortByJoiningDate',
      desc: '',
      args: [],
    );
  }

  /// `تاريخ الإنشاء`
  String get sortByCreatedAt {
    return Intl.message(
      'تاريخ الإنشاء',
      name: 'sortByCreatedAt',
      desc: '',
      args: [],
    );
  }

  /// `إجمالي`
  String get total {
    return Intl.message(
      'إجمالي',
      name: 'total',
      desc: '',
      args: [],
    );
  }

  /// `أصلي`
  String get originalContract {
    return Intl.message(
      'أصلي',
      name: 'originalContract',
      desc: '',
      args: [],
    );
  }

  /// `إيجار`
  String get rentalContract {
    return Intl.message(
      'إيجار',
      name: 'rentalContract',
      desc: '',
      args: [],
    );
  }

  /// `خارجي`
  String get externalContract {
    return Intl.message(
      'خارجي',
      name: 'externalContract',
      desc: '',
      args: [],
    );
  }

  /// `الفلاتر النشطة`
  String get filtersActive {
    return Intl.message(
      'الفلاتر النشطة',
      name: 'filtersActive',
      desc: '',
      args: [],
    );
  }

  /// `مشغولة`
  String get roomStatusOccupied {
    return Intl.message(
      'مشغولة',
      name: 'roomStatusOccupied',
      desc: '',
      args: [],
    );
  }

  /// `فارغة`
  String get roomStatusEmpty {
    return Intl.message(
      'فارغة',
      name: 'roomStatusEmpty',
      desc: '',
      args: [],
    );
  }

  /// `صيانة`
  String get roomStatusMaintenance {
    return Intl.message(
      'صيانة',
      name: 'roomStatusMaintenance',
      desc: '',
      args: [],
    );
  }

  /// `مغلقة`
  String get roomStatusClosed {
    return Intl.message(
      'مغلقة',
      name: 'roomStatusClosed',
      desc: '',
      args: [],
    );
  }

  /// `إدارة العدادات`
  String get metersManagement {
    return Intl.message(
      'إدارة العدادات',
      name: 'metersManagement',
      desc: '',
      args: [],
    );
  }

  /// `الإشعارات`
  String get notifications {
    return Intl.message(
      'الإشعارات',
      name: 'notifications',
      desc: '',
      args: [],
    );
  }

  /// `الكل`
  String get all {
    return Intl.message(
      'الكل',
      name: 'all',
      desc: '',
      args: [],
    );
  }

  /// `مسدد`
  String get paid {
    return Intl.message(
      'مسدد',
      name: 'paid',
      desc: '',
      args: [],
    );
  }

  /// `غير مسدد`
  String get unpaid {
    return Intl.message(
      'غير مسدد',
      name: 'unpaid',
      desc: '',
      args: [],
    );
  }

  /// `مستحق`
  String get due {
    return Intl.message(
      'مستحق',
      name: 'due',
      desc: '',
      args: [],
    );
  }

  /// `إعادة المحاولة`
  String get retry {
    return Intl.message(
      'إعادة المحاولة',
      name: 'retry',
      desc: '',
      args: [],
    );
  }

  /// `لا توجد عدادات`
  String get noMeters {
    return Intl.message(
      'لا توجد عدادات',
      name: 'noMeters',
      desc: '',
      args: [],
    );
  }

  /// `لم يتم العثور على عدادات تطابق معايير البحث`
  String get noMatchingMeters {
    return Intl.message(
      'لم يتم العثور على عدادات تطابق معايير البحث',
      name: 'noMatchingMeters',
      desc: '',
      args: [],
    );
  }

  /// `عرض جميع العدادات`
  String get showAllMeters {
    return Intl.message(
      'عرض جميع العدادات',
      name: 'showAllMeters',
      desc: '',
      args: [],
    );
  }

  /// `قم بإضافة عداد جديد باستخدام زر الإضافة`
  String get addMeterInstruction {
    return Intl.message(
      'قم بإضافة عداد جديد باستخدام زر الإضافة',
      name: 'addMeterInstruction',
      desc: '',
      args: [],
    );
  }

  /// `ابحث عن عداد...`
  String get searchMetersHint {
    return Intl.message(
      'ابحث عن عداد...',
      name: 'searchMetersHint',
      desc: '',
      args: [],
    );
  }

  /// `تأكيد الحذف`
  String get confirmDelete {
    return Intl.message(
      'تأكيد الحذف',
      name: 'confirmDelete',
      desc: '',
      args: [],
    );
  }

  /// `هل أنت متأكد من حذف العداد`
  String get confirmDeleteMeter {
    return Intl.message(
      'هل أنت متأكد من حذف العداد',
      name: 'confirmDeleteMeter',
      desc: '',
      args: [],
    );
  }

  /// `تم حذف العداد بنجاح`
  String get meterDeletedSuccess {
    return Intl.message(
      'تم حذف العداد بنجاح',
      name: 'meterDeletedSuccess',
      desc: '',
      args: [],
    );
  }

  /// `خطأ في حذف العداد`
  String get deleteError {
    return Intl.message(
      'خطأ في حذف العداد',
      name: 'deleteError',
      desc: '',
      args: [],
    );
  }

  /// `لا يوجد مباني متاحة. الرجاء إضافة مبنى أولاً.`
  String get noBuildingsAvailable {
    return Intl.message(
      'لا يوجد مباني متاحة. الرجاء إضافة مبنى أولاً.',
      name: 'noBuildingsAvailable',
      desc: '',
      args: [],
    );
  }

  /// `اضغط على زر (+) لإضافة غرفة جديدة`
  String get pressAddToCreateRoom {
    return Intl.message(
      'اضغط على زر (+) لإضافة غرفة جديدة',
      name: 'pressAddToCreateRoom',
      desc: '',
      args: [],
    );
  }

  /// `يجب إضافة مبنى أولاً`
  String get addBuildingFirst {
    return Intl.message(
      'يجب إضافة مبنى أولاً',
      name: 'addBuildingFirst',
      desc: '',
      args: [],
    );
  }

  /// `يرجى اختيار مبنى`
  String get pleaseSelectBuilding {
    return Intl.message(
      'يرجى اختيار مبنى',
      name: 'pleaseSelectBuilding',
      desc: '',
      args: [],
    );
  }

  /// `يرجى إدخال رقم صحيح`
  String get invalidNumber {
    return Intl.message(
      'يرجى إدخال رقم صحيح',
      name: 'invalidNumber',
      desc: '',
      args: [],
    );
  }

  /// `إضافة عداد جديد`
  String get addNewMeter {
    return Intl.message(
      'إضافة عداد جديد',
      name: 'addNewMeter',
      desc: '',
      args: [],
    );
  }

  /// `تعديل العداد`
  String get editMeter {
    return Intl.message(
      'تعديل العداد',
      name: 'editMeter',
      desc: '',
      args: [],
    );
  }

  /// `اسم العداد`
  String get meterName {
    return Intl.message(
      'اسم العداد',
      name: 'meterName',
      desc: '',
      args: [],
    );
  }

  /// `أدخل اسم العداد`
  String get enterMeterName {
    return Intl.message(
      'أدخل اسم العداد',
      name: 'enterMeterName',
      desc: '',
      args: [],
    );
  }

  /// `أدخل الرقم التسلسلي`
  String get enterSerialNumber {
    return Intl.message(
      'أدخل الرقم التسلسلي',
      name: 'enterSerialNumber',
      desc: '',
      args: [],
    );
  }

  /// `رقم الوحدة السكنية`
  String get housingId {
    return Intl.message(
      'رقم الوحدة السكنية',
      name: 'housingId',
      desc: '',
      args: [],
    );
  }

  /// `أدخل رقم الوحدة السكنية`
  String get enterHousingId {
    return Intl.message(
      'أدخل رقم الوحدة السكنية',
      name: 'enterHousingId',
      desc: '',
      args: [],
    );
  }

  /// `رقم المبنى`
  String get buildingId {
    return Intl.message(
      'رقم المبنى',
      name: 'buildingId',
      desc: '',
      args: [],
    );
  }

  /// `أدخل رقم المبنى (اختياري)`
  String get enterBuildingIdOptional {
    return Intl.message(
      'أدخل رقم المبنى (اختياري)',
      name: 'enterBuildingIdOptional',
      desc: '',
      args: [],
    );
  }

  /// `رقم الفاتورة`
  String get billNumber {
    return Intl.message(
      'رقم الفاتورة',
      name: 'billNumber',
      desc: '',
      args: [],
    );
  }

  /// `أدخل رقم الفاتورة (اختياري)`
  String get enterBillNumberOptional {
    return Intl.message(
      'أدخل رقم الفاتورة (اختياري)',
      name: 'enterBillNumberOptional',
      desc: '',
      args: [],
    );
  }

  /// `مبلغ الفاتورة`
  String get billAmount {
    return Intl.message(
      'مبلغ الفاتورة',
      name: 'billAmount',
      desc: '',
      args: [],
    );
  }

  /// `أدخل مبلغ الفاتورة (اختياري)`
  String get enterBillAmountOptional {
    return Intl.message(
      'أدخل مبلغ الفاتورة (اختياري)',
      name: 'enterBillAmountOptional',
      desc: '',
      args: [],
    );
  }

  /// `حالة الدفع`
  String get paymentStatus {
    return Intl.message(
      'حالة الدفع',
      name: 'paymentStatus',
      desc: '',
      args: [],
    );
  }

  /// `أدخل ملاحظات (اختياري)`
  String get enterNotesOptional {
    return Intl.message(
      'أدخل ملاحظات (اختياري)',
      name: 'enterNotesOptional',
      desc: '',
      args: [],
    );
  }

  /// `إضافة عداد`
  String get addMeter {
    return Intl.message(
      'إضافة عداد',
      name: 'addMeter',
      desc: '',
      args: [],
    );
  }

  /// `تم إضافة العداد بنجاح`
  String get meterAddedSuccess {
    return Intl.message(
      'تم إضافة العداد بنجاح',
      name: 'meterAddedSuccess',
      desc: '',
      args: [],
    );
  }

  /// `تم تحديث العداد بنجاح`
  String get meterUpdatedSuccess {
    return Intl.message(
      'تم تحديث العداد بنجاح',
      name: 'meterUpdatedSuccess',
      desc: '',
      args: [],
    );
  }

  /// `يرجى اختيار `
  String get pleaseSelect {
    return Intl.message(
      'يرجى اختيار ',
      name: 'pleaseSelect',
      desc: '',
      args: [],
    );
  }

  /// `خطأ`
  String get error {
    return Intl.message(
      'خطأ',
      name: 'error',
      desc: '',
      args: [],
    );
  }

  /// `خطأ في تحميل المولدات`
  String get errorLoadingGenerators {
    return Intl.message(
      'خطأ في تحميل المولدات',
      name: 'errorLoadingGenerators',
      desc: '',
      args: [],
    );
  }

  /// `تأكيد حذف المولد`
  String get confirmDeleteGenerator {
    return Intl.message(
      'تأكيد حذف المولد',
      name: 'confirmDeleteGenerator',
      desc: '',
      args: [],
    );
  }

  /// `هل أنت متأكد من حذف هذا المولد؟`
  String get confirmDeleteGeneratorMessage {
    return Intl.message(
      'هل أنت متأكد من حذف هذا المولد؟',
      name: 'confirmDeleteGeneratorMessage',
      desc: '',
      args: [],
    );
  }

  /// `تم حذف المولد بنجاح`
  String get generatorDeletedSuccess {
    return Intl.message(
      'تم حذف المولد بنجاح',
      name: 'generatorDeletedSuccess',
      desc: '',
      args: [],
    );
  }

  /// `تم وضع المولد للصيانة`
  String get markedForMaintenance {
    return Intl.message(
      'تم وضع المولد للصيانة',
      name: 'markedForMaintenance',
      desc: '',
      args: [],
    );
  }

  /// `تم إكمال الصيانة`
  String get maintenanceCompleted {
    return Intl.message(
      'تم إكمال الصيانة',
      name: 'maintenanceCompleted',
      desc: '',
      args: [],
    );
  }

  /// `لا يمكن فتح الملف`
  String get cannotOpenFile {
    return Intl.message(
      'لا يمكن فتح الملف',
      name: 'cannotOpenFile',
      desc: '',
      args: [],
    );
  }

  /// `خطأ في تحميل الملف`
  String get errorDownloadingFile {
    return Intl.message(
      'خطأ في تحميل الملف',
      name: 'errorDownloadingFile',
      desc: '',
      args: [],
    );
  }

  /// `غير محدد`
  String get notSet {
    return Intl.message(
      'غير محدد',
      name: 'notSet',
      desc: '',
      args: [],
    );
  }

  /// `يعمل`
  String get workingStatus {
    return Intl.message(
      'يعمل',
      name: 'workingStatus',
      desc: '',
      args: [],
    );
  }

  /// `معطل`
  String get brokenStatus {
    return Intl.message(
      'معطل',
      name: 'brokenStatus',
      desc: '',
      args: [],
    );
  }

  /// `متوقف`
  String get stoppedStatus {
    return Intl.message(
      'متوقف',
      name: 'stoppedStatus',
      desc: '',
      args: [],
    );
  }

  /// `يحتاج صيانة`
  String get needsMaintenanceFilter {
    return Intl.message(
      'يحتاج صيانة',
      name: 'needsMaintenanceFilter',
      desc: '',
      args: [],
    );
  }

  /// `نشط`
  String get activeFilter {
    return Intl.message(
      'نشط',
      name: 'activeFilter',
      desc: '',
      args: [],
    );
  }

  /// `مع مبنى`
  String get withBuildingFilter {
    return Intl.message(
      'مع مبنى',
      name: 'withBuildingFilter',
      desc: '',
      args: [],
    );
  }

  /// `مع سكن`
  String get withHousingFilter {
    return Intl.message(
      'مع سكن',
      name: 'withHousingFilter',
      desc: '',
      args: [],
    );
  }

  /// `بدون مبنى/سكن`
  String get noBuildingHousingFilter {
    return Intl.message(
      'بدون مبنى/سكن',
      name: 'noBuildingHousingFilter',
      desc: '',
      args: [],
    );
  }

  /// `يعمل`
  String get working {
    return Intl.message(
      'يعمل',
      name: 'working',
      desc: '',
      args: [],
    );
  }

  /// `يحتاج صيانة`
  String get needsMaintenance {
    return Intl.message(
      'يحتاج صيانة',
      name: 'needsMaintenance',
      desc: '',
      args: [],
    );
  }

  /// `التكلفة الشهرية`
  String get monthlyCost {
    return Intl.message(
      'التكلفة الشهرية',
      name: 'monthlyCost',
      desc: '',
      args: [],
    );
  }

  /// `البحث في المولدات...`
  String get searchGeneratorsHint {
    return Intl.message(
      'البحث في المولدات...',
      name: 'searchGeneratorsHint',
      desc: '',
      args: [],
    );
  }

  /// `جاري تحميل المولدات...`
  String get loadingGenerators {
    return Intl.message(
      'جاري تحميل المولدات...',
      name: 'loadingGenerators',
      desc: '',
      args: [],
    );
  }

  /// `لم يتم العثور على مولدات`
  String get noGeneratorsFound {
    return Intl.message(
      'لم يتم العثور على مولدات',
      name: 'noGeneratorsFound',
      desc: '',
      args: [],
    );
  }

  /// `مولدات مخفية بواسطة الفلاتر`
  String get generatorsHiddenByFilters {
    return Intl.message(
      'مولدات مخفية بواسطة الفلاتر',
      name: 'generatorsHiddenByFilters',
      desc: '',
      args: [],
    );
  }

  /// `عرض الكل`
  String get showAll {
    return Intl.message(
      'عرض الكل',
      name: 'showAll',
      desc: '',
      args: [],
    );
  }

  /// `إضافة مولد`
  String get addGenerator {
    return Intl.message(
      'إضافة مولد',
      name: 'addGenerator',
      desc: '',
      args: [],
    );
  }

  /// `المورد`
  String get supplier {
    return Intl.message(
      'المورد',
      name: 'supplier',
      desc: '',
      args: [],
    );
  }

  /// `الصيانة متأخرة!`
  String get maintenanceOverdue {
    return Intl.message(
      'الصيانة متأخرة!',
      name: 'maintenanceOverdue',
      desc: '',
      args: [],
    );
  }

  /// `وضع للصيانة`
  String get markForMaintenance {
    return Intl.message(
      'وضع للصيانة',
      name: 'markForMaintenance',
      desc: '',
      args: [],
    );
  }

  /// `إكمال الصيانة`
  String get completeMaintenance {
    return Intl.message(
      'إكمال الصيانة',
      name: 'completeMaintenance',
      desc: '',
      args: [],
    );
  }

  /// `المعلومات الأساسية`
  String get basicInformation {
    return Intl.message(
      'المعلومات الأساسية',
      name: 'basicInformation',
      desc: '',
      args: [],
    );
  }

  /// `السعة الكهربائية`
  String get powerCapacity {
    return Intl.message(
      'السعة الكهربائية',
      name: 'powerCapacity',
      desc: '',
      args: [],
    );
  }

  /// `الإيجار الشهري`
  String get monthlyRent {
    return Intl.message(
      'الإيجار الشهري',
      name: 'monthlyRent',
      desc: '',
      args: [],
    );
  }

  /// `الإجمالي السنوي`
  String get yearlyTotal {
    return Intl.message(
      'الإجمالي السنوي',
      name: 'yearlyTotal',
      desc: '',
      args: [],
    );
  }

  /// `استهلاك الديزل`
  String get dieselConsumption {
    return Intl.message(
      'استهلاك الديزل',
      name: 'dieselConsumption',
      desc: '',
      args: [],
    );
  }

  /// `لتر/ساعة`
  String get litersPerHour {
    return Intl.message(
      'لتر/ساعة',
      name: 'litersPerHour',
      desc: '',
      args: [],
    );
  }

  /// `تكلفة الديزل الشهرية`
  String get monthlyDieselCost {
    return Intl.message(
      'تكلفة الديزل الشهرية',
      name: 'monthlyDieselCost',
      desc: '',
      args: [],
    );
  }

  /// `التكلفة الشهرية الإجمالية`
  String get totalMonthlyCost {
    return Intl.message(
      'التكلفة الشهرية الإجمالية',
      name: 'totalMonthlyCost',
      desc: '',
      args: [],
    );
  }

  /// `معلومات الموقع`
  String get locationInformation {
    return Intl.message(
      'معلومات الموقع',
      name: 'locationInformation',
      desc: '',
      args: [],
    );
  }

  /// `معلومات الصيانة`
  String get maintenanceInformation {
    return Intl.message(
      'معلومات الصيانة',
      name: 'maintenanceInformation',
      desc: '',
      args: [],
    );
  }

  /// `تاريخ التثبيت`
  String get installationDate {
    return Intl.message(
      'تاريخ التثبيت',
      name: 'installationDate',
      desc: '',
      args: [],
    );
  }

  /// `الصيانة القادمة`
  String get nextMaintenance {
    return Intl.message(
      'الصيانة القادمة',
      name: 'nextMaintenance',
      desc: '',
      args: [],
    );
  }

  /// `⚠️ الصيانة متأخرة! هذا المولد يحتاج للاهتمام الفوري.`
  String get maintenanceOverdueWarning {
    return Intl.message(
      '⚠️ الصيانة متأخرة! هذا المولد يحتاج للاهتمام الفوري.',
      name: 'maintenanceOverdueWarning',
      desc: '',
      args: [],
    );
  }

  /// `فترة الصيانة`
  String get maintenanceInterval {
    return Intl.message(
      'فترة الصيانة',
      name: 'maintenanceInterval',
      desc: '',
      args: [],
    );
  }

  /// `يوم`
  String get days {
    return Intl.message(
      'يوم',
      name: 'days',
      desc: '',
      args: [],
    );
  }

  /// `ساعات التشغيل`
  String get operatingHours {
    return Intl.message(
      'ساعات التشغيل',
      name: 'operatingHours',
      desc: '',
      args: [],
    );
  }

  /// `ساعة`
  String get hours {
    return Intl.message(
      'ساعة',
      name: 'hours',
      desc: '',
      args: [],
    );
  }

  /// `الملفات المرفقة`
  String get attachedFiles {
    return Intl.message(
      'الملفات المرفقة',
      name: 'attachedFiles',
      desc: '',
      args: [],
    );
  }

  /// `معلومات النظام`
  String get systemInformation {
    return Intl.message(
      'معلومات النظام',
      name: 'systemInformation',
      desc: '',
      args: [],
    );
  }

  /// `تم الإنشاء في`
  String get createdAt {
    return Intl.message(
      'تم الإنشاء في',
      name: 'createdAt',
      desc: '',
      args: [],
    );
  }

  /// `آخر تحديث`
  String get lastUpdated {
    return Intl.message(
      'آخر تحديث',
      name: 'lastUpdated',
      desc: '',
      args: [],
    );
  }

  /// `صيانة`
  String get maintenance {
    return Intl.message(
      'صيانة',
      name: 'maintenance',
      desc: '',
      args: [],
    );
  }

  /// `إكمال`
  String get complete {
    return Intl.message(
      'إكمال',
      name: 'complete',
      desc: '',
      args: [],
    );
  }

  /// `عرض التفاصيل`
  String get viewDetails {
    return Intl.message(
      'عرض التفاصيل',
      name: 'viewDetails',
      desc: '',
      args: [],
    );
  }

  /// `تعديل المولد`
  String get editGenerator {
    return Intl.message(
      'تعديل المولد',
      name: 'editGenerator',
      desc: '',
      args: [],
    );
  }

  /// `إضافة مولد جديد`
  String get addNewGenerator {
    return Intl.message(
      'إضافة مولد جديد',
      name: 'addNewGenerator',
      desc: '',
      args: [],
    );
  }

  /// `جاري تحديث المولد...`
  String get updatingGenerator {
    return Intl.message(
      'جاري تحديث المولد...',
      name: 'updatingGenerator',
      desc: '',
      args: [],
    );
  }

  /// `جاري إنشاء المولد...`
  String get creatingGenerator {
    return Intl.message(
      'جاري إنشاء المولد...',
      name: 'creatingGenerator',
      desc: '',
      args: [],
    );
  }

  /// `اسم المورد`
  String get supplierName {
    return Intl.message(
      'اسم المورد',
      name: 'supplierName',
      desc: '',
      args: [],
    );
  }

  /// `أدخل اسم المورد`
  String get enterSupplierName {
    return Intl.message(
      'أدخل اسم المورد',
      name: 'enterSupplierName',
      desc: '',
      args: [],
    );
  }

  /// `اسم المولد`
  String get generatorName {
    return Intl.message(
      'اسم المولد',
      name: 'generatorName',
      desc: '',
      args: [],
    );
  }

  /// `أدخل اسم المولد`
  String get enterGeneratorName {
    return Intl.message(
      'أدخل اسم المولد',
      name: 'enterGeneratorName',
      desc: '',
      args: [],
    );
  }

  /// `مثال: 100KVA`
  String get enterPowerCapacityExample {
    return Intl.message(
      'مثال: 100KVA',
      name: 'enterPowerCapacityExample',
      desc: '',
      args: [],
    );
  }

  /// `أدخل الإيجار الشهري`
  String get enterMonthlyRent {
    return Intl.message(
      'أدخل الإيجار الشهري',
      name: 'enterMonthlyRent',
      desc: '',
      args: [],
    );
  }

  /// `ريال`
  String get sar {
    return Intl.message(
      'ريال',
      name: 'sar',
      desc: '',
      args: [],
    );
  }

  /// `أدخل مبلغاً صحيحاً`
  String get enterValidAmount {
    return Intl.message(
      'أدخل مبلغاً صحيحاً',
      name: 'enterValidAmount',
      desc: '',
      args: [],
    );
  }

  /// `الحالة`
  String get status {
    return Intl.message(
      'الحالة',
      name: 'status',
      desc: '',
      args: [],
    );
  }

  /// `التواريخ`
  String get dates {
    return Intl.message(
      'التواريخ',
      name: 'dates',
      desc: '',
      args: [],
    );
  }

  /// `اختر تاريخ`
  String get selectDate {
    return Intl.message(
      'اختر تاريخ',
      name: 'selectDate',
      desc: '',
      args: [],
    );
  }

  /// `معلومات الديزل`
  String get dieselInformation {
    return Intl.message(
      'معلومات الديزل',
      name: 'dieselInformation',
      desc: '',
      args: [],
    );
  }

  /// `أدخل استهلاك الديزل`
  String get enterDieselConsumption {
    return Intl.message(
      'أدخل استهلاك الديزل',
      name: 'enterDieselConsumption',
      desc: '',
      args: [],
    );
  }

  /// `أدخل تكلفة الديزل الشهرية`
  String get enterMonthlyDieselCost {
    return Intl.message(
      'أدخل تكلفة الديزل الشهرية',
      name: 'enterMonthlyDieselCost',
      desc: '',
      args: [],
    );
  }

  /// `أدخل رقم السكن (اختياري)`
  String get enterHousingIdOptional {
    return Intl.message(
      'أدخل رقم السكن (اختياري)',
      name: 'enterHousingIdOptional',
      desc: '',
      args: [],
    );
  }

  /// `أدخل فترة الصيانة`
  String get enterMaintenanceInterval {
    return Intl.message(
      'أدخل فترة الصيانة',
      name: 'enterMaintenanceInterval',
      desc: '',
      args: [],
    );
  }

  /// `أدخل ساعات التشغيل`
  String get enterOperatingHours {
    return Intl.message(
      'أدخل ساعات التشغيل',
      name: 'enterOperatingHours',
      desc: '',
      args: [],
    );
  }

  /// `يمكنك رفع صور (JPG, PNG) أو مستندات (PDF, DOC, XLS)`
  String get filesUploadHint {
    return Intl.message(
      'يمكنك رفع صور (JPG, PNG) أو مستندات (PDF, DOC, XLS)',
      name: 'filesUploadHint',
      desc: '',
      args: [],
    );
  }

  /// `الملفات الحالية:`
  String get currentFiles {
    return Intl.message(
      'الملفات الحالية:',
      name: 'currentFiles',
      desc: '',
      args: [],
    );
  }

  /// `ملفات جديدة:`
  String get newFiles {
    return Intl.message(
      'ملفات جديدة:',
      name: 'newFiles',
      desc: '',
      args: [],
    );
  }

  /// `حذف الملف`
  String get deleteFile {
    return Intl.message(
      'حذف الملف',
      name: 'deleteFile',
      desc: '',
      args: [],
    );
  }

  /// `رفع صور`
  String get uploadImages {
    return Intl.message(
      'رفع صور',
      name: 'uploadImages',
      desc: '',
      args: [],
    );
  }

  /// `رفع ملفات`
  String get uploadFiles {
    return Intl.message(
      'رفع ملفات',
      name: 'uploadFiles',
      desc: '',
      args: [],
    );
  }

  /// `عدد الملفات`
  String get numberOfFiles {
    return Intl.message(
      'عدد الملفات',
      name: 'numberOfFiles',
      desc: '',
      args: [],
    );
  }

  /// `ملف`
  String get file {
    return Intl.message(
      'ملف',
      name: 'file',
      desc: '',
      args: [],
    );
  }

  /// `تحديث المولد`
  String get updateGenerator {
    return Intl.message(
      'تحديث المولد',
      name: 'updateGenerator',
      desc: '',
      args: [],
    );
  }

  /// `إنشاء المولد`
  String get createGenerator {
    return Intl.message(
      'إنشاء المولد',
      name: 'createGenerator',
      desc: '',
      args: [],
    );
  }

  /// `الحد الأقصى لحجم الملف: 5 ميجابايت`
  String get maxFileSizeInfoEdit {
    return Intl.message(
      'الحد الأقصى لحجم الملف: 5 ميجابايت',
      name: 'maxFileSizeInfoEdit',
      desc: '',
      args: [],
    );
  }

  /// `الحقول التي تحمل علامة (*) إلزامية - الحد الأقصى لحجم الملف: 5 ميجابايت`
  String get maxFileSizeInfoCreate {
    return Intl.message(
      'الحقول التي تحمل علامة (*) إلزامية - الحد الأقصى لحجم الملف: 5 ميجابايت',
      name: 'maxFileSizeInfoCreate',
      desc: '',
      args: [],
    );
  }

  /// `خطأ في اختيار الملفات`
  String get errorSelectingFiles {
    return Intl.message(
      'خطأ في اختيار الملفات',
      name: 'errorSelectingFiles',
      desc: '',
      args: [],
    );
  }

  /// `الإيجار الشهري غير صحيح`
  String get invalidMonthlyRent {
    return Intl.message(
      'الإيجار الشهري غير صحيح',
      name: 'invalidMonthlyRent',
      desc: '',
      args: [],
    );
  }

  /// `تم إنشاء المولد بنجاح`
  String get generatorCreatedSuccess {
    return Intl.message(
      'تم إنشاء المولد بنجاح',
      name: 'generatorCreatedSuccess',
      desc: '',
      args: [],
    );
  }

  /// `تم تحديث المولد بنجاح`
  String get generatorUpdatedSuccess {
    return Intl.message(
      'تم تحديث المولد بنجاح',
      name: 'generatorUpdatedSuccess',
      desc: '',
      args: [],
    );
  }

  /// `تذكرات الدفع`
  String get paymentReminders {
    return Intl.message(
      'تذكرات الدفع',
      name: 'paymentReminders',
      desc: '',
      args: [],
    );
  }

  /// `تأكيد حذف التذكير`
  String get confirmDeleteReminder {
    return Intl.message(
      'تأكيد حذف التذكير',
      name: 'confirmDeleteReminder',
      desc: '',
      args: [],
    );
  }

  /// `هل أنت متأكد من حذف هذا التذكير؟`
  String get confirmDeleteReminderContent {
    return Intl.message(
      'هل أنت متأكد من حذف هذا التذكير؟',
      name: 'confirmDeleteReminderContent',
      desc: '',
      args: [],
    );
  }

  /// `تم حذف التذكير بنجاح`
  String get reminderDeletedSuccess {
    return Intl.message(
      'تم حذف التذكير بنجاح',
      name: 'reminderDeletedSuccess',
      desc: '',
      args: [],
    );
  }

  /// `خطأ في الحذف`
  String get errorDeleting {
    return Intl.message(
      'خطأ في الحذف',
      name: 'errorDeleting',
      desc: '',
      args: [],
    );
  }

  /// `تم تحديده كمُدفوع`
  String get markedAsPaid {
    return Intl.message(
      'تم تحديده كمُدفوع',
      name: 'markedAsPaid',
      desc: '',
      args: [],
    );
  }

  /// `تم تحديده كغير مدفوع`
  String get markedAsUnpaid {
    return Intl.message(
      'تم تحديده كغير مدفوع',
      name: 'markedAsUnpaid',
      desc: '',
      args: [],
    );
  }

  /// `تاريخ الاستحقاق`
  String get dueDate {
    return Intl.message(
      'تاريخ الاستحقاق',
      name: 'dueDate',
      desc: '',
      args: [],
    );
  }

  /// `المبلغ`
  String get amount {
    return Intl.message(
      'المبلغ',
      name: 'amount',
      desc: '',
      args: [],
    );
  }

  /// `تاريخ الإنشاء`
  String get createdDate {
    return Intl.message(
      'تاريخ الإنشاء',
      name: 'createdDate',
      desc: '',
      args: [],
    );
  }

  /// `قيد الانتظار`
  String get pending {
    return Intl.message(
      'قيد الانتظار',
      name: 'pending',
      desc: '',
      args: [],
    );
  }

  /// `إجمالي المبلغ`
  String get totalAmount {
    return Intl.message(
      'إجمالي المبلغ',
      name: 'totalAmount',
      desc: '',
      args: [],
    );
  }

  /// `بحث في التذكيرات...`
  String get searchReminders {
    return Intl.message(
      'بحث في التذكيرات...',
      name: 'searchReminders',
      desc: '',
      args: [],
    );
  }

  /// `كهرباء`
  String get electricity {
    return Intl.message(
      'كهرباء',
      name: 'electricity',
      desc: '',
      args: [],
    );
  }

  /// `ماء`
  String get water {
    return Intl.message(
      'ماء',
      name: 'water',
      desc: '',
      args: [],
    );
  }

  /// `أخرى`
  String get other {
    return Intl.message(
      'أخرى',
      name: 'other',
      desc: '',
      args: [],
    );
  }

  /// `تصفية حسب التاريخ`
  String get filterByDate {
    return Intl.message(
      'تصفية حسب التاريخ',
      name: 'filterByDate',
      desc: '',
      args: [],
    );
  }

  /// `مسح فلتر التاريخ`
  String get clearDateFilter {
    return Intl.message(
      'مسح فلتر التاريخ',
      name: 'clearDateFilter',
      desc: '',
      args: [],
    );
  }

  /// `لم يتم العثور على تذكيرات`
  String get noRemindersFound {
    return Intl.message(
      'لم يتم العثور على تذكيرات',
      name: 'noRemindersFound',
      desc: '',
      args: [],
    );
  }

  /// `يوجد`
  String get thereAre {
    return Intl.message(
      'يوجد',
      name: 'thereAre',
      desc: '',
      args: [],
    );
  }

  /// `تذكير إجمالاً`
  String get remindersInTotal {
    return Intl.message(
      'تذكير إجمالاً',
      name: 'remindersInTotal',
      desc: '',
      args: [],
    );
  }

  /// `أضف تذكيرك الأول باستخدام الزر أدناه`
  String get addYourFirstReminder {
    return Intl.message(
      'أضف تذكيرك الأول باستخدام الزر أدناه',
      name: 'addYourFirstReminder',
      desc: '',
      args: [],
    );
  }

  /// `إضافة تذكير`
  String get addReminder {
    return Intl.message(
      'إضافة تذكير',
      name: 'addReminder',
      desc: '',
      args: [],
    );
  }

  /// `ملف(ملفات)`
  String get files {
    return Intl.message(
      'ملف(ملفات)',
      name: 'files',
      desc: '',
      args: [],
    );
  }

  /// `متأخر`
  String get overdue {
    return Intl.message(
      'متأخر',
      name: 'overdue',
      desc: '',
      args: [],
    );
  }

  /// `رقم السكن`
  String get housingID {
    return Intl.message(
      'رقم السكن',
      name: 'housingID',
      desc: '',
      args: [],
    );
  }

  /// `رقم المبنى`
  String get buildingID {
    return Intl.message(
      'رقم المبنى',
      name: 'buildingID',
      desc: '',
      args: [],
    );
  }

  /// `نوع الدفع`
  String get paymentType {
    return Intl.message(
      'نوع الدفع',
      name: 'paymentType',
      desc: '',
      args: [],
    );
  }

  /// `هذا التذكير متأخر`
  String get reminderOverdue {
    return Intl.message(
      'هذا التذكير متأخر',
      name: 'reminderOverdue',
      desc: '',
      args: [],
    );
  }

  /// `تاريخ الدفع`
  String get paymentDate {
    return Intl.message(
      'تاريخ الدفع',
      name: 'paymentDate',
      desc: '',
      args: [],
    );
  }

  /// `دفع`
  String get pay {
    return Intl.message(
      'دفع',
      name: 'pay',
      desc: '',
      args: [],
    );
  }

  /// `إلغاء الدفع`
  String get unpay {
    return Intl.message(
      'إلغاء الدفع',
      name: 'unpay',
      desc: '',
      args: [],
    );
  }

  /// `تحديد كمُسدد`
  String get markAsPaid {
    return Intl.message(
      'تحديد كمُسدد',
      name: 'markAsPaid',
      desc: '',
      args: [],
    );
  }

  /// `تحديد كغير مُسدد`
  String get markAsUnpaid {
    return Intl.message(
      'تحديد كغير مُسدد',
      name: 'markAsUnpaid',
      desc: '',
      args: [],
    );
  }

  /// `اضافة اول مولد`
  String get addYourFirstGenerator {
    return Intl.message(
      'اضافة اول مولد',
      name: 'addYourFirstGenerator',
      desc: '',
      args: [],
    );
  }

  /// `هذا الحقل مطلوب`
  String get fieldRequired {
    return Intl.message(
      'هذا الحقل مطلوب',
      name: 'fieldRequired',
      desc: '',
      args: [],
    );
  }

  /// `ذكر`
  String get male {
    return Intl.message(
      'ذكر',
      name: 'male',
      desc: '',
      args: [],
    );
  }

  /// `أنثى`
  String get female {
    return Intl.message(
      'أنثى',
      name: 'female',
      desc: '',
      args: [],
    );
  }

  /// `البريد الإلكتروني`
  String get email {
    return Intl.message(
      'البريد الإلكتروني',
      name: 'email',
      desc: '',
      args: [],
    );
  }

  /// `المعلومات الشخصية`
  String get personalInfo {
    return Intl.message(
      'المعلومات الشخصية',
      name: 'personalInfo',
      desc: '',
      args: [],
    );
  }

  /// `تفاصيل الوظيفة والعقد`
  String get jobDetails {
    return Intl.message(
      'تفاصيل الوظيفة والعقد',
      name: 'jobDetails',
      desc: '',
      args: [],
    );
  }

  /// `تاريخ المغادرة`
  String get leftDate {
    return Intl.message(
      'تاريخ المغادرة',
      name: 'leftDate',
      desc: '',
      args: [],
    );
  }

  /// `موقع السكن`
  String get housingLocation {
    return Intl.message(
      'موقع السكن',
      name: 'housingLocation',
      desc: '',
      args: [],
    );
  }

  /// `رقم الطابق`
  String get floorId {
    return Intl.message(
      'رقم الطابق',
      name: 'floorId',
      desc: '',
      args: [],
    );
  }

  /// `رقم الغرفة`
  String get roomId {
    return Intl.message(
      'رقم الغرفة',
      name: 'roomId',
      desc: '',
      args: [],
    );
  }

  /// `معلومات إضافية`
  String get additionalInfo {
    return Intl.message(
      'معلومات إضافية',
      name: 'additionalInfo',
      desc: '',
      args: [],
    );
  }

  /// `تم الحفظ بنجاح`
  String get savedSuccessfully {
    return Intl.message(
      'تم الحفظ بنجاح',
      name: 'savedSuccessfully',
      desc: '',
      args: [],
    );
  }

  /// `فشل الحفظ`
  String get failedToSave {
    return Intl.message(
      'فشل الحفظ',
      name: 'failedToSave',
      desc: '',
      args: [],
    );
  }

  /// `رقم العقد`
  String get contractId {
    return Intl.message(
      'رقم العقد',
      name: 'contractId',
      desc: '',
      args: [],
    );
  }
}

class AppLocalizationDelegate extends LocalizationsDelegate<S> {
  const AppLocalizationDelegate();

  List<Locale> get supportedLocales {
    return const <Locale>[
      Locale.fromSubtags(languageCode: 'ar'),
      Locale.fromSubtags(languageCode: 'en'),
    ];
  }

  @override
  bool isSupported(Locale locale) => _isSupported(locale);
  @override
  Future<S> load(Locale locale) => S.load(locale);
  @override
  bool shouldReload(AppLocalizationDelegate old) => false;

  bool _isSupported(Locale locale) {
    for (var supportedLocale in supportedLocales) {
      if (supportedLocale.languageCode == locale.languageCode) {
        return true;
      }
    }
    return false;
  }
}
