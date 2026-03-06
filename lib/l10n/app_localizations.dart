import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @nextgenSchool.
  ///
  /// In en, this message translates to:
  /// **'NextGen School'**
  String get nextgenSchool;

  /// No description provided for @loadingNextgenSchool.
  ///
  /// In en, this message translates to:
  /// **'Loading NextGen School'**
  String get loadingNextgenSchool;

  /// No description provided for @academicStats.
  ///
  /// In en, this message translates to:
  /// **'Academic Stats'**
  String get academicStats;

  /// No description provided for @subjectDetails.
  ///
  /// In en, this message translates to:
  /// **'Subject Details'**
  String get subjectDetails;

  /// No description provided for @attendanceSummary.
  ///
  /// In en, this message translates to:
  /// **'Attendance Summary'**
  String get attendanceSummary;

  /// No description provided for @timetable.
  ///
  /// In en, this message translates to:
  /// **'Timetable'**
  String get timetable;

  /// No description provided for @childReports.
  ///
  /// In en, this message translates to:
  /// **'Child Reports'**
  String get childReports;

  /// No description provided for @report.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get report;

  /// No description provided for @attendanceRequests.
  ///
  /// In en, this message translates to:
  /// **'Attendance Requests'**
  String get attendanceRequests;

  /// No description provided for @updates.
  ///
  /// In en, this message translates to:
  /// **'Updates'**
  String get updates;

  /// No description provided for @update.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get update;

  /// No description provided for @schoolCalendar.
  ///
  /// In en, this message translates to:
  /// **'School Calendar'**
  String get schoolCalendar;

  /// No description provided for @messages.
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get messages;

  /// No description provided for @conversation.
  ///
  /// In en, this message translates to:
  /// **'Conversation'**
  String get conversation;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @parentDashboard.
  ///
  /// In en, this message translates to:
  /// **'Parent Dashboard'**
  String get parentDashboard;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logout;

  /// No description provided for @newRequest.
  ///
  /// In en, this message translates to:
  /// **'New Request'**
  String get newRequest;

  /// No description provided for @dashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get dashboard;

  /// No description provided for @requests.
  ///
  /// In en, this message translates to:
  /// **'Requests'**
  String get requests;

  /// No description provided for @settingsSaved.
  ///
  /// In en, this message translates to:
  /// **'Settings saved'**
  String get settingsSaved;

  /// No description provided for @loadingSettings.
  ///
  /// In en, this message translates to:
  /// **'Loading settings...'**
  String get loadingSettings;

  /// No description provided for @couldNotLoadSettings.
  ///
  /// In en, this message translates to:
  /// **'Could not load settings'**
  String get couldNotLoadSettings;

  /// No description provided for @preferences.
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get preferences;

  /// No description provided for @controlNotificationsAndLanguageSettings.
  ///
  /// In en, this message translates to:
  /// **'Control notifications and language settings'**
  String get controlNotificationsAndLanguageSettings;

  /// No description provided for @saving.
  ///
  /// In en, this message translates to:
  /// **'Saving...'**
  String get saving;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @chooseYourPreferredAppLanguage.
  ///
  /// In en, this message translates to:
  /// **'Choose your preferred app language'**
  String get chooseYourPreferredAppLanguage;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @arabic.
  ///
  /// In en, this message translates to:
  /// **'Arabic'**
  String get arabic;

  /// No description provided for @pushNotifications.
  ///
  /// In en, this message translates to:
  /// **'Push notifications'**
  String get pushNotifications;

  /// No description provided for @emailNotifications.
  ///
  /// In en, this message translates to:
  /// **'Email notifications'**
  String get emailNotifications;

  /// No description provided for @attendanceAlerts.
  ///
  /// In en, this message translates to:
  /// **'Attendance alerts'**
  String get attendanceAlerts;

  /// No description provided for @gradesAlerts.
  ///
  /// In en, this message translates to:
  /// **'Grades alerts'**
  String get gradesAlerts;

  /// No description provided for @homeworkAlerts.
  ///
  /// In en, this message translates to:
  /// **'Homework alerts'**
  String get homeworkAlerts;

  /// No description provided for @reportsAlerts.
  ///
  /// In en, this message translates to:
  /// **'Reports alerts'**
  String get reportsAlerts;

  /// No description provided for @saveSettings.
  ///
  /// In en, this message translates to:
  /// **'Save Settings'**
  String get saveSettings;

  /// No description provided for @couldNotLoadChildren.
  ///
  /// In en, this message translates to:
  /// **'Could not load children'**
  String get couldNotLoadChildren;

  /// No description provided for @noChildSelected.
  ///
  /// In en, this message translates to:
  /// **'No child selected'**
  String get noChildSelected;

  /// No description provided for @chooseALinkedChildFromTheDashboardFirst.
  ///
  /// In en, this message translates to:
  /// **'Choose a linked child from the dashboard first.'**
  String get chooseALinkedChildFromTheDashboardFirst;

  /// No description provided for @monthlyInsightsForName.
  ///
  /// In en, this message translates to:
  /// **'Monthly insights for {name}'**
  String monthlyInsightsForName(Object name);

  /// No description provided for @couldNotLoadAttendance.
  ///
  /// In en, this message translates to:
  /// **'Could not load attendance'**
  String get couldNotLoadAttendance;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @noAttendanceData.
  ///
  /// In en, this message translates to:
  /// **'No attendance data'**
  String get noAttendanceData;

  /// No description provided for @noRecordsAvailableForThisMonth.
  ///
  /// In en, this message translates to:
  /// **'No records available for this month.'**
  String get noRecordsAvailableForThisMonth;

  /// No description provided for @attendanceOverview.
  ///
  /// In en, this message translates to:
  /// **'Attendance Overview'**
  String get attendanceOverview;

  /// No description provided for @monthlySummaryForName.
  ///
  /// In en, this message translates to:
  /// **'Monthly summary for {name}'**
  String monthlySummaryForName(Object name);

  /// No description provided for @breakdown.
  ///
  /// In en, this message translates to:
  /// **'Breakdown'**
  String get breakdown;

  /// No description provided for @presentAbsentAndLateTotals.
  ///
  /// In en, this message translates to:
  /// **'Present, absent and late totals'**
  String get presentAbsentAndLateTotals;

  /// No description provided for @quickAccess.
  ///
  /// In en, this message translates to:
  /// **'Quick Access'**
  String get quickAccess;

  /// No description provided for @openRelatedPagesForThisChild.
  ///
  /// In en, this message translates to:
  /// **'Open related pages for this child'**
  String get openRelatedPagesForThisChild;

  /// No description provided for @previous.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get previous;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @previousMonth.
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get previousMonth;

  /// No description provided for @nextMonth.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get nextMonth;

  /// No description provided for @currentMonth.
  ///
  /// In en, this message translates to:
  /// **'Current month'**
  String get currentMonth;

  /// No description provided for @attendancePerformance.
  ///
  /// In en, this message translates to:
  /// **'Attendance performance'**
  String get attendancePerformance;

  /// No description provided for @present.
  ///
  /// In en, this message translates to:
  /// **'Present'**
  String get present;

  /// No description provided for @absent.
  ///
  /// In en, this message translates to:
  /// **'Absent'**
  String get absent;

  /// No description provided for @kLate.
  ///
  /// In en, this message translates to:
  /// **'Late'**
  String get kLate;

  /// No description provided for @academics.
  ///
  /// In en, this message translates to:
  /// **'Academics'**
  String get academics;

  /// No description provided for @reports.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get reports;

  /// No description provided for @excellent.
  ///
  /// In en, this message translates to:
  /// **'Excellent'**
  String get excellent;

  /// No description provided for @onTrack.
  ///
  /// In en, this message translates to:
  /// **'On Track'**
  String get onTrack;

  /// No description provided for @needsFocus.
  ///
  /// In en, this message translates to:
  /// **'Needs Focus'**
  String get needsFocus;

  /// No description provided for @chooseALinkedChildFromDashboardFirst.
  ///
  /// In en, this message translates to:
  /// **'Choose a linked child from dashboard first.'**
  String get chooseALinkedChildFromDashboardFirst;

  /// No description provided for @viewDailyMonthlyAndAiSummariesForName.
  ///
  /// In en, this message translates to:
  /// **'View daily, monthly and AI summaries for {name}.'**
  String viewDailyMonthlyAndAiSummariesForName(Object name);

  /// No description provided for @couldNotLoadReports.
  ///
  /// In en, this message translates to:
  /// **'Could not load reports'**
  String get couldNotLoadReports;

  /// No description provided for @noReportsFound.
  ///
  /// In en, this message translates to:
  /// **'No reports found'**
  String get noReportsFound;

  /// No description provided for @noReportsAvailableForThisFilter.
  ///
  /// In en, this message translates to:
  /// **'No reports available for this filter.'**
  String get noReportsAvailableForThisFilter;

  /// No description provided for @availableReports.
  ///
  /// In en, this message translates to:
  /// **'Available Reports'**
  String get availableReports;

  /// No description provided for @countReportFound.
  ///
  /// In en, this message translates to:
  /// **'{count} report found'**
  String countReportFound(Object count);

  /// No description provided for @countReportsFound.
  ///
  /// In en, this message translates to:
  /// **'{count} reports found'**
  String countReportsFound(Object count);

  /// No description provided for @reportType.
  ///
  /// In en, this message translates to:
  /// **'Report Type'**
  String get reportType;

  /// No description provided for @filterByReportCategory.
  ///
  /// In en, this message translates to:
  /// **'Filter by report category'**
  String get filterByReportCategory;

  /// No description provided for @openToViewThisTypeReport.
  ///
  /// In en, this message translates to:
  /// **'Open to view this {type} report.'**
  String openToViewThisTypeReport(Object type);

  /// No description provided for @kNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get kNew;

  /// No description provided for @html.
  ///
  /// In en, this message translates to:
  /// **'HTML'**
  String get html;

  /// No description provided for @daily.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get daily;

  /// No description provided for @monthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get monthly;

  /// No description provided for @ai.
  ///
  /// In en, this message translates to:
  /// **'AI'**
  String get ai;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @yesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get yesterday;

  /// No description provided for @weeklyTimetable.
  ///
  /// In en, this message translates to:
  /// **'Weekly Timetable'**
  String get weeklyTimetable;

  /// No description provided for @classScheduleForName.
  ///
  /// In en, this message translates to:
  /// **'Class schedule for {name}'**
  String classScheduleForName(Object name);

  /// No description provided for @weekOfDate.
  ///
  /// In en, this message translates to:
  /// **'Week of {date}'**
  String weekOfDate(Object date);

  /// No description provided for @couldNotLoadTimetable.
  ///
  /// In en, this message translates to:
  /// **'Could not load timetable'**
  String get couldNotLoadTimetable;

  /// No description provided for @noTimetableEntries.
  ///
  /// In en, this message translates to:
  /// **'No timetable entries'**
  String get noTimetableEntries;

  /// No description provided for @noClassPeriodsFoundForThisWeek.
  ///
  /// In en, this message translates to:
  /// **'No class periods found for this week.'**
  String get noClassPeriodsFoundForThisWeek;

  /// No description provided for @classDetailsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Class details unavailable'**
  String get classDetailsUnavailable;

  /// No description provided for @weekOverview.
  ///
  /// In en, this message translates to:
  /// **'Week Overview'**
  String get weekOverview;

  /// No description provided for @countPeriods.
  ///
  /// In en, this message translates to:
  /// **'{count} periods'**
  String countPeriods(Object count);

  /// No description provided for @dailySchedule.
  ///
  /// In en, this message translates to:
  /// **'Daily Schedule'**
  String get dailySchedule;

  /// No description provided for @classPeriodsGroupedByDay.
  ///
  /// In en, this message translates to:
  /// **'Class periods grouped by day'**
  String get classPeriodsGroupedByDay;

  /// No description provided for @previousWeek.
  ///
  /// In en, this message translates to:
  /// **'Previous week'**
  String get previousWeek;

  /// No description provided for @nextWeek.
  ///
  /// In en, this message translates to:
  /// **'Next week'**
  String get nextWeek;

  /// No description provided for @teachingDays.
  ///
  /// In en, this message translates to:
  /// **'Teaching Days'**
  String get teachingDays;

  /// No description provided for @totalPeriods.
  ///
  /// In en, this message translates to:
  /// **'Total Periods'**
  String get totalPeriods;

  /// No description provided for @subject.
  ///
  /// In en, this message translates to:
  /// **'Subject'**
  String get subject;

  /// No description provided for @teacher.
  ///
  /// In en, this message translates to:
  /// **'Teacher'**
  String get teacher;

  /// No description provided for @period.
  ///
  /// In en, this message translates to:
  /// **'Period'**
  String get period;

  /// No description provided for @dayDay.
  ///
  /// In en, this message translates to:
  /// **'Day {day}'**
  String dayDay(Object day);

  /// No description provided for @loadingAttendanceRequests.
  ///
  /// In en, this message translates to:
  /// **'Loading attendance requests...'**
  String get loadingAttendanceRequests;

  /// No description provided for @couldNotLoadRequests.
  ///
  /// In en, this message translates to:
  /// **'Could not load requests'**
  String get couldNotLoadRequests;

  /// No description provided for @countPendingRequests.
  ///
  /// In en, this message translates to:
  /// **'{count} pending requests'**
  String countPendingRequests(Object count);

  /// No description provided for @attendanceRequests2.
  ///
  /// In en, this message translates to:
  /// **'Attendance requests'**
  String get attendanceRequests2;

  /// No description provided for @trackRequestDecisionsAndKeepRecordsUpdated.
  ///
  /// In en, this message translates to:
  /// **'Track request decisions and keep records updated'**
  String get trackRequestDecisionsAndKeepRecordsUpdated;

  /// No description provided for @submitAbsenceLeaveAndTimeAdjustmentRequests.
  ///
  /// In en, this message translates to:
  /// **'Submit absence, leave, and time adjustment requests'**
  String get submitAbsenceLeaveAndTimeAdjustmentRequests;

  /// No description provided for @noAttendanceRequestsYet.
  ///
  /// In en, this message translates to:
  /// **'No attendance requests yet'**
  String get noAttendanceRequestsYet;

  /// No description provided for @createARequestToReportAbsenceLeaveOrATimeAdjustment.
  ///
  /// In en, this message translates to:
  /// **'Create a request to report absence, leave, or a time adjustment.'**
  String get createARequestToReportAbsenceLeaveOrATimeAdjustment;

  /// No description provided for @createRequest.
  ///
  /// In en, this message translates to:
  /// **'Create Request'**
  String get createRequest;

  /// No description provided for @cancelRequest.
  ///
  /// In en, this message translates to:
  /// **'Cancel request?'**
  String get cancelRequest;

  /// No description provided for @thisWillCancelYourPendingAttendanceRequestThisCannotBeUndone.
  ///
  /// In en, this message translates to:
  /// **'This will cancel your pending attendance request. This cannot be undone.'**
  String get thisWillCancelYourPendingAttendanceRequestThisCannotBeUndone;

  /// No description provided for @keep.
  ///
  /// In en, this message translates to:
  /// **'Keep'**
  String get keep;

  /// No description provided for @cancelRequest2.
  ///
  /// In en, this message translates to:
  /// **'Cancel Request'**
  String get cancelRequest2;

  /// No description provided for @requestCancelled.
  ///
  /// In en, this message translates to:
  /// **'Request cancelled'**
  String get requestCancelled;

  /// No description provided for @pending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get pending;

  /// No description provided for @approved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get approved;

  /// No description provided for @rejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get rejected;

  /// No description provided for @cancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get cancelled;

  /// No description provided for @total.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get total;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @loadingRequestDetails.
  ///
  /// In en, this message translates to:
  /// **'Loading request details...'**
  String get loadingRequestDetails;

  /// No description provided for @couldNotLoadRequest.
  ///
  /// In en, this message translates to:
  /// **'Could not load request'**
  String get couldNotLoadRequest;

  /// No description provided for @requestNotFound.
  ///
  /// In en, this message translates to:
  /// **'Request not found'**
  String get requestNotFound;

  /// No description provided for @thisRequestMayHaveBeenRemoved.
  ///
  /// In en, this message translates to:
  /// **'This request may have been removed.'**
  String get thisRequestMayHaveBeenRemoved;

  /// No description provided for @attendanceRequestDetails.
  ///
  /// In en, this message translates to:
  /// **'Attendance Request Details'**
  String get attendanceRequestDetails;

  /// No description provided for @timeline.
  ///
  /// In en, this message translates to:
  /// **'Timeline'**
  String get timeline;

  /// No description provided for @submissionAndReviewHistory.
  ///
  /// In en, this message translates to:
  /// **'Submission and review history'**
  String get submissionAndReviewHistory;

  /// No description provided for @submitted.
  ///
  /// In en, this message translates to:
  /// **'Submitted'**
  String get submitted;

  /// No description provided for @pendingReview.
  ///
  /// In en, this message translates to:
  /// **'Pending review'**
  String get pendingReview;

  /// No description provided for @reviewed.
  ///
  /// In en, this message translates to:
  /// **'Reviewed'**
  String get reviewed;

  /// No description provided for @awaitingReview.
  ///
  /// In en, this message translates to:
  /// **'Awaiting review'**
  String get awaitingReview;

  /// No description provided for @requestInformation.
  ///
  /// In en, this message translates to:
  /// **'Request Information'**
  String get requestInformation;

  /// No description provided for @typeDateAndNotes.
  ///
  /// In en, this message translates to:
  /// **'Type, date and notes'**
  String get typeDateAndNotes;

  /// No description provided for @requestDate.
  ///
  /// In en, this message translates to:
  /// **'Request date'**
  String get requestDate;

  /// No description provided for @startDate.
  ///
  /// In en, this message translates to:
  /// **'Start date'**
  String get startDate;

  /// No description provided for @endDate.
  ///
  /// In en, this message translates to:
  /// **'End date'**
  String get endDate;

  /// No description provided for @time.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get time;

  /// No description provided for @notes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notes;

  /// No description provided for @reviewNote.
  ///
  /// In en, this message translates to:
  /// **'Review note'**
  String get reviewNote;

  /// No description provided for @requester.
  ///
  /// In en, this message translates to:
  /// **'Requester'**
  String get requester;

  /// No description provided for @reviewedBy.
  ///
  /// In en, this message translates to:
  /// **'Reviewed by'**
  String get reviewedBy;

  /// No description provided for @pleaseSelectAStartAndEndDate.
  ///
  /// In en, this message translates to:
  /// **'Please select a start and end date'**
  String get pleaseSelectAStartAndEndDate;

  /// No description provided for @endDateMustBeAfterStartDate.
  ///
  /// In en, this message translates to:
  /// **'End date must be after start date'**
  String get endDateMustBeAfterStartDate;

  /// No description provided for @pleaseSelectADate.
  ///
  /// In en, this message translates to:
  /// **'Please select a date'**
  String get pleaseSelectADate;

  /// No description provided for @pleaseSelectFromAndToTime.
  ///
  /// In en, this message translates to:
  /// **'Please select from and to time'**
  String get pleaseSelectFromAndToTime;

  /// No description provided for @toTimeMustBeLaterThanFromTime.
  ///
  /// In en, this message translates to:
  /// **'To time must be later than from time'**
  String get toTimeMustBeLaterThanFromTime;

  /// No description provided for @requestSubmittedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Request submitted successfully'**
  String get requestSubmittedSuccessfully;

  /// No description provided for @newAttendanceRequest.
  ///
  /// In en, this message translates to:
  /// **'New Attendance Request'**
  String get newAttendanceRequest;

  /// No description provided for @requestsAreReviewedByYourSchoolAdministratorYouCanCancelAPendingRequestBeforeItIsProcessed.
  ///
  /// In en, this message translates to:
  /// **'Requests are reviewed by your school administrator. You can cancel a pending request before it is processed.'**
  String
  get requestsAreReviewedByYourSchoolAdministratorYouCanCancelAPendingRequestBeforeItIsProcessed;

  /// No description provided for @k1RequestType.
  ///
  /// In en, this message translates to:
  /// **'1. Request Type'**
  String get k1RequestType;

  /// No description provided for @chooseARequestType.
  ///
  /// In en, this message translates to:
  /// **'Choose a request type'**
  String get chooseARequestType;

  /// No description provided for @requestType.
  ///
  /// In en, this message translates to:
  /// **'Request Type'**
  String get requestType;

  /// No description provided for @pleaseSelectARequestType.
  ///
  /// In en, this message translates to:
  /// **'Please select a request type'**
  String get pleaseSelectARequestType;

  /// No description provided for @k2Student.
  ///
  /// In en, this message translates to:
  /// **'2. Student'**
  String get k2Student;

  /// No description provided for @selectStudent.
  ///
  /// In en, this message translates to:
  /// **'Select student'**
  String get selectStudent;

  /// No description provided for @student.
  ///
  /// In en, this message translates to:
  /// **'Student'**
  String get student;

  /// No description provided for @pleaseSelectAStudent.
  ///
  /// In en, this message translates to:
  /// **'Please select a student'**
  String get pleaseSelectAStudent;

  /// No description provided for @k3DateRange.
  ///
  /// In en, this message translates to:
  /// **'3. Date Range'**
  String get k3DateRange;

  /// No description provided for @k3Date.
  ///
  /// In en, this message translates to:
  /// **'3. Date'**
  String get k3Date;

  /// No description provided for @fromTime.
  ///
  /// In en, this message translates to:
  /// **'From time'**
  String get fromTime;

  /// No description provided for @toTime.
  ///
  /// In en, this message translates to:
  /// **'To time'**
  String get toTime;

  /// No description provided for @k4NotesOptional.
  ///
  /// In en, this message translates to:
  /// **'4. Notes (optional)'**
  String get k4NotesOptional;

  /// No description provided for @describeTheReasonForThisRequestOptional.
  ///
  /// In en, this message translates to:
  /// **'Describe the reason for this request (optional)…'**
  String get describeTheReasonForThisRequestOptional;

  /// No description provided for @submitting.
  ///
  /// In en, this message translates to:
  /// **'Submitting…'**
  String get submitting;

  /// No description provided for @submitRequest.
  ///
  /// In en, this message translates to:
  /// **'Submit Request'**
  String get submitRequest;

  /// No description provided for @typeAndStudent.
  ///
  /// In en, this message translates to:
  /// **'Type & Student'**
  String get typeAndStudent;

  /// No description provided for @dateAndNotes.
  ///
  /// In en, this message translates to:
  /// **'Date & Notes'**
  String get dateAndNotes;

  /// No description provided for @review.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get review;

  /// No description provided for @tapToSelectADate.
  ///
  /// In en, this message translates to:
  /// **'Tap to select a date'**
  String get tapToSelectADate;

  /// No description provided for @selectedDate.
  ///
  /// In en, this message translates to:
  /// **'Selected Date'**
  String get selectedDate;

  /// No description provided for @requestDate2.
  ///
  /// In en, this message translates to:
  /// **'Request Date'**
  String get requestDate2;

  /// No description provided for @selectTime.
  ///
  /// In en, this message translates to:
  /// **'Select time'**
  String get selectTime;

  /// No description provided for @loadingChildren.
  ///
  /// In en, this message translates to:
  /// **'Loading children...'**
  String get loadingChildren;

  /// No description provided for @couldNotLoadAcademics.
  ///
  /// In en, this message translates to:
  /// **'Could not load academics'**
  String get couldNotLoadAcademics;

  /// No description provided for @noAcademicScoresYet.
  ///
  /// In en, this message translates to:
  /// **'No academic scores yet'**
  String get noAcademicScoresYet;

  /// No description provided for @assessmentsWillAppearHereOnceTeachersPublishGrades.
  ///
  /// In en, this message translates to:
  /// **'Assessments will appear here once teachers publish grades.'**
  String get assessmentsWillAppearHereOnceTeachersPublishGrades;

  /// No description provided for @jumpToAttendanceTimetableAndReports.
  ///
  /// In en, this message translates to:
  /// **'Jump to attendance, timetable and reports'**
  String get jumpToAttendanceTimetableAndReports;

  /// No description provided for @attendance.
  ///
  /// In en, this message translates to:
  /// **'Attendance'**
  String get attendance;

  /// No description provided for @dateRange.
  ///
  /// In en, this message translates to:
  /// **'Date Range'**
  String get dateRange;

  /// No description provided for @monthlyAveragePercentageWindow.
  ///
  /// In en, this message translates to:
  /// **'Monthly average percentage window'**
  String get monthlyAveragePercentageWindow;

  /// No description provided for @lastMonthsM.
  ///
  /// In en, this message translates to:
  /// **'Last {months}M'**
  String lastMonthsM(Object months);

  /// No description provided for @subjects.
  ///
  /// In en, this message translates to:
  /// **'Subjects'**
  String get subjects;

  /// No description provided for @tapASubjectToOpenCategoryBreakdowns.
  ///
  /// In en, this message translates to:
  /// **'Tap a subject to open category breakdowns'**
  String get tapASubjectToOpenCategoryBreakdowns;

  /// No description provided for @overallAcademicAverage.
  ///
  /// In en, this message translates to:
  /// **'Overall Academic Average'**
  String get overallAcademicAverage;

  /// No description provided for @countSubjects.
  ///
  /// In en, this message translates to:
  /// **'{count} subjects'**
  String countSubjects(Object count);

  /// No description provided for @methodAveragePercentagePeriodMonth.
  ///
  /// In en, this message translates to:
  /// **'Method: Average percentage • Period: Month'**
  String get methodAveragePercentagePeriodMonth;

  /// No description provided for @countAssessments.
  ///
  /// In en, this message translates to:
  /// **'{count} assessments'**
  String countAssessments(Object count);

  /// No description provided for @good.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get good;

  /// No description provided for @loadingSubjectDetails.
  ///
  /// In en, this message translates to:
  /// **'Loading subject details...'**
  String get loadingSubjectDetails;

  /// No description provided for @couldNotLoadSubjectDetails.
  ///
  /// In en, this message translates to:
  /// **'Could not load subject details'**
  String get couldNotLoadSubjectDetails;

  /// No description provided for @noSubjectData.
  ///
  /// In en, this message translates to:
  /// **'No subject data'**
  String get noSubjectData;

  /// No description provided for @noAssessmentsWereFoundForThisSubject.
  ///
  /// In en, this message translates to:
  /// **'No assessments were found for this subject.'**
  String get noAssessmentsWereFoundForThisSubject;

  /// No description provided for @overallScoreCountAssessments.
  ///
  /// In en, this message translates to:
  /// **'Overall score • {count} assessments'**
  String overallScoreCountAssessments(Object count);

  /// No description provided for @methodAveragePercentageBreakdownMonthLastMonthsMonths.
  ///
  /// In en, this message translates to:
  /// **'Method: Average percentage • Breakdown: Month • Last {months} months'**
  String methodAveragePercentageBreakdownMonthLastMonthsMonths(Object months);

  /// No description provided for @average.
  ///
  /// In en, this message translates to:
  /// **'Average'**
  String get average;

  /// No description provided for @assessments.
  ///
  /// In en, this message translates to:
  /// **'Assessments'**
  String get assessments;

  /// No description provided for @window.
  ///
  /// In en, this message translates to:
  /// **'Window'**
  String get window;

  /// No description provided for @assessmentCategories.
  ///
  /// In en, this message translates to:
  /// **'Assessment Categories'**
  String get assessmentCategories;

  /// No description provided for @categoryWisePerformance.
  ///
  /// In en, this message translates to:
  /// **'Category-wise performance'**
  String get categoryWisePerformance;

  /// No description provided for @noCategoryScoresAvailable.
  ///
  /// In en, this message translates to:
  /// **'No category scores available.'**
  String get noCategoryScoresAvailable;

  /// No description provided for @monthlyBreakdown.
  ///
  /// In en, this message translates to:
  /// **'Monthly Breakdown'**
  String get monthlyBreakdown;

  /// No description provided for @progressByMonth.
  ///
  /// In en, this message translates to:
  /// **'Progress by month'**
  String get progressByMonth;

  /// No description provided for @noMonthlyDataAvailable.
  ///
  /// In en, this message translates to:
  /// **'No monthly data available.'**
  String get noMonthlyDataAvailable;

  /// No description provided for @couldNotLoadUpdate.
  ///
  /// In en, this message translates to:
  /// **'Could not load update'**
  String get couldNotLoadUpdate;

  /// No description provided for @noUpdateFound.
  ///
  /// In en, this message translates to:
  /// **'No update found'**
  String get noUpdateFound;

  /// No description provided for @thisUpdateIsUnavailableRightNow.
  ///
  /// In en, this message translates to:
  /// **'This update is unavailable right now.'**
  String get thisUpdateIsUnavailableRightNow;

  /// No description provided for @couldNotLoadUpdates.
  ///
  /// In en, this message translates to:
  /// **'Could not load updates'**
  String get couldNotLoadUpdates;

  /// No description provided for @unreadOnly.
  ///
  /// In en, this message translates to:
  /// **'Unread only'**
  String get unreadOnly;

  /// No description provided for @allTypes.
  ///
  /// In en, this message translates to:
  /// **'All types'**
  String get allTypes;

  /// No description provided for @couldNotLoadMessages.
  ///
  /// In en, this message translates to:
  /// **'Could not load messages'**
  String get couldNotLoadMessages;

  /// No description provided for @noConversationsYet.
  ///
  /// In en, this message translates to:
  /// **'No conversations yet'**
  String get noConversationsYet;

  /// No description provided for @messagesFromTeachersAndSchoolStaffWillAppearHere.
  ///
  /// In en, this message translates to:
  /// **'Messages from teachers and school staff will appear here.'**
  String get messagesFromTeachersAndSchoolStaffWillAppearHere;

  /// No description provided for @newMessage.
  ///
  /// In en, this message translates to:
  /// **'New message'**
  String get newMessage;

  /// No description provided for @couldNotLoadConversation.
  ///
  /// In en, this message translates to:
  /// **'Could not load conversation'**
  String get couldNotLoadConversation;

  /// No description provided for @typeYourReply.
  ///
  /// In en, this message translates to:
  /// **'Type your reply...'**
  String get typeYourReply;

  /// No description provided for @couldNotOpenConversationError.
  ///
  /// In en, this message translates to:
  /// **'Could not open conversation: {error}'**
  String couldNotOpenConversationError(Object error);

  /// No description provided for @messagesFromTeachersAndSchoolStaff.
  ///
  /// In en, this message translates to:
  /// **'Messages from teachers and school staff'**
  String get messagesFromTeachersAndSchoolStaff;

  /// No description provided for @couldNotLoadCalendar.
  ///
  /// In en, this message translates to:
  /// **'Could not load calendar'**
  String get couldNotLoadCalendar;

  /// No description provided for @trackMonthlyActivitiesAndUpcomingEvents.
  ///
  /// In en, this message translates to:
  /// **'Track monthly activities and upcoming events'**
  String get trackMonthlyActivitiesAndUpcomingEvents;

  /// No description provided for @refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @enableOrMuteCalendarAlerts.
  ///
  /// In en, this message translates to:
  /// **'Enable or mute calendar alerts'**
  String get enableOrMuteCalendarAlerts;

  /// No description provided for @upcomingEvents.
  ///
  /// In en, this message translates to:
  /// **'Upcoming Events'**
  String get upcomingEvents;

  /// No description provided for @nextCountScheduledItems.
  ///
  /// In en, this message translates to:
  /// **'Next {count} scheduled items'**
  String nextCountScheduledItems(Object count);

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @profileUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Profile unavailable'**
  String get profileUnavailable;

  /// No description provided for @signInAgainToViewYourProfileInformation.
  ///
  /// In en, this message translates to:
  /// **'Sign in again to view your profile information.'**
  String get signInAgainToViewYourProfileInformation;

  /// No description provided for @parentInformation.
  ///
  /// In en, this message translates to:
  /// **'Parent Information'**
  String get parentInformation;

  /// No description provided for @yourAccountDetails.
  ///
  /// In en, this message translates to:
  /// **'Your account details'**
  String get yourAccountDetails;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get fullName;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @school.
  ///
  /// In en, this message translates to:
  /// **'School'**
  String get school;

  /// No description provided for @role.
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get role;

  /// No description provided for @children.
  ///
  /// In en, this message translates to:
  /// **'Children'**
  String get children;

  /// No description provided for @basicStudentInformation.
  ///
  /// In en, this message translates to:
  /// **'Basic student information'**
  String get basicStudentInformation;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @studentId.
  ///
  /// In en, this message translates to:
  /// **'Student ID'**
  String get studentId;

  /// No description provided for @grade.
  ///
  /// In en, this message translates to:
  /// **'Grade'**
  String get grade;

  /// No description provided for @section.
  ///
  /// In en, this message translates to:
  /// **'Section'**
  String get section;

  /// No description provided for @kClass.
  ///
  /// In en, this message translates to:
  /// **'Class'**
  String get kClass;

  /// No description provided for @pendingRequests.
  ///
  /// In en, this message translates to:
  /// **'Pending Requests'**
  String get pendingRequests;

  /// No description provided for @recentUpdates.
  ///
  /// In en, this message translates to:
  /// **'Recent Updates'**
  String get recentUpdates;

  /// No description provided for @couldNotLoadDashboard.
  ///
  /// In en, this message translates to:
  /// **'Could not load dashboard'**
  String get couldNotLoadDashboard;

  /// No description provided for @noLinkedChildren.
  ///
  /// In en, this message translates to:
  /// **'No linked children'**
  String get noLinkedChildren;

  /// No description provided for @calendar.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get calendar;

  /// No description provided for @overallPerformance.
  ///
  /// In en, this message translates to:
  /// **'Overall performance'**
  String get overallPerformance;

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get seeAll;

  /// No description provided for @unread.
  ///
  /// In en, this message translates to:
  /// **'Unread'**
  String get unread;

  /// No description provided for @reviewPendingRequests.
  ///
  /// In en, this message translates to:
  /// **'Review pending requests'**
  String get reviewPendingRequests;

  /// No description provided for @studentIndex.
  ///
  /// In en, this message translates to:
  /// **'Student {index}'**
  String studentIndex(Object index);

  /// No description provided for @studentIdId.
  ///
  /// In en, this message translates to:
  /// **'Student ID: {id}'**
  String studentIdId(Object id);

  /// No description provided for @noPendingRequests.
  ///
  /// In en, this message translates to:
  /// **'No pending requests'**
  String get noPendingRequests;

  /// No description provided for @countMAgo.
  ///
  /// In en, this message translates to:
  /// **'{count}m ago'**
  String countMAgo(Object count);

  /// No description provided for @countHAgo.
  ///
  /// In en, this message translates to:
  /// **'{count}h ago'**
  String countHAgo(Object count);

  /// No description provided for @countDAgo.
  ///
  /// In en, this message translates to:
  /// **'{count}d ago'**
  String countDAgo(Object count);

  /// No description provided for @now.
  ///
  /// In en, this message translates to:
  /// **'now'**
  String get now;

  /// No description provided for @goodGreetName.
  ///
  /// In en, this message translates to:
  /// **'Good {greet}, {name}'**
  String goodGreetName(Object greet, Object name);

  /// No description provided for @morning.
  ///
  /// In en, this message translates to:
  /// **'Morning'**
  String get morning;

  /// No description provided for @afternoon.
  ///
  /// In en, this message translates to:
  /// **'Afternoon'**
  String get afternoon;

  /// No description provided for @evening.
  ///
  /// In en, this message translates to:
  /// **'Evening'**
  String get evening;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @poweredByAppname.
  ///
  /// In en, this message translates to:
  /// **'Powered by {appName}'**
  String poweredByAppname(Object appName);

  /// No description provided for @parent.
  ///
  /// In en, this message translates to:
  /// **'Parent'**
  String get parent;

  /// No description provided for @askSchoolAdminToVerifyYourParentEmailInStudentRecords.
  ///
  /// In en, this message translates to:
  /// **'Ask school admin to verify your parent email in student records.'**
  String get askSchoolAdminToVerifyYourParentEmailInStudentRecords;

  /// No description provided for @viewingChild.
  ///
  /// In en, this message translates to:
  /// **'Viewing child'**
  String get viewingChild;

  /// No description provided for @noRecentUpdatesForThisChild.
  ///
  /// In en, this message translates to:
  /// **'No recent updates for this child.'**
  String get noRecentUpdatesForThisChild;

  /// No description provided for @noUpdatesYet.
  ///
  /// In en, this message translates to:
  /// **'No updates yet'**
  String get noUpdatesYet;

  /// No description provided for @updatesFromTeachersWillAppearHere.
  ///
  /// In en, this message translates to:
  /// **'Updates from teachers will appear here'**
  String get updatesFromTeachersWillAppearHere;

  /// No description provided for @couldNotLoadThisUpdate.
  ///
  /// In en, this message translates to:
  /// **'Could not load this update.'**
  String get couldNotLoadThisUpdate;

  /// No description provided for @loadingUpdate.
  ///
  /// In en, this message translates to:
  /// **'Loading update...'**
  String get loadingUpdate;

  /// No description provided for @noContentAvailableForThisUpdate.
  ///
  /// In en, this message translates to:
  /// **'No content available for this update.'**
  String get noContentAvailableForThisUpdate;

  /// No description provided for @couldNotRenderHtmlContent.
  ///
  /// In en, this message translates to:
  /// **'Could not render HTML content.'**
  String get couldNotRenderHtmlContent;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get loading;

  /// No description provided for @parentProfile.
  ///
  /// In en, this message translates to:
  /// **'Parent profile'**
  String get parentProfile;

  /// No description provided for @notAvailable.
  ///
  /// In en, this message translates to:
  /// **'Not available'**
  String get notAvailable;

  /// No description provided for @couldNotLoadChildInformation.
  ///
  /// In en, this message translates to:
  /// **'Could not load child information.'**
  String get couldNotLoadChildInformation;

  /// No description provided for @noLinkedChildrenFoundForThisAccount.
  ///
  /// In en, this message translates to:
  /// **'No linked children found for this account.'**
  String get noLinkedChildrenFoundForThisAccount;

  /// No description provided for @loadingMessages.
  ///
  /// In en, this message translates to:
  /// **'Loading messages...'**
  String get loadingMessages;

  /// No description provided for @countUnreadMessages.
  ///
  /// In en, this message translates to:
  /// **'{count} unread messages'**
  String countUnreadMessages(Object count);

  /// No description provided for @allCaughtUp.
  ///
  /// In en, this message translates to:
  /// **'All caught up'**
  String get allCaughtUp;

  /// No description provided for @loadingConversation.
  ///
  /// In en, this message translates to:
  /// **'Loading conversation...'**
  String get loadingConversation;

  /// No description provided for @noMessagesYet.
  ///
  /// In en, this message translates to:
  /// **'No messages yet'**
  String get noMessagesYet;

  /// No description provided for @newConversation.
  ///
  /// In en, this message translates to:
  /// **'New Conversation'**
  String get newConversation;

  /// No description provided for @noTeachersAvailableToMessageRightNow.
  ///
  /// In en, this message translates to:
  /// **'No teachers available to message right now.'**
  String get noTeachersAvailableToMessageRightNow;

  /// No description provided for @labelValue.
  ///
  /// In en, this message translates to:
  /// **'{label}: {value}'**
  String labelValue(Object label, Object value);

  /// No description provided for @noNewUpdatesForThisChildRightNow.
  ///
  /// In en, this message translates to:
  /// **'No new updates for this child right now.'**
  String get noNewUpdatesForThisChildRightNow;

  /// No description provided for @justNow.
  ///
  /// In en, this message translates to:
  /// **'Just now'**
  String get justNow;

  /// No description provided for @attendanceValue.
  ///
  /// In en, this message translates to:
  /// **'Attendance {value}%'**
  String attendanceValue(Object value);

  /// No description provided for @sectionSection.
  ///
  /// In en, this message translates to:
  /// **'Section {section}'**
  String sectionSection(Object section);

  /// No description provided for @classInformationUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Class information unavailable'**
  String get classInformationUnavailable;

  /// No description provided for @loadingCalendar.
  ///
  /// In en, this message translates to:
  /// **'Loading calendar...'**
  String get loadingCalendar;

  /// No description provided for @countEventsOnDate.
  ///
  /// In en, this message translates to:
  /// **'{count} events on {date}'**
  String countEventsOnDate(Object count, Object date);

  /// No description provided for @noEventsOnThisDate.
  ///
  /// In en, this message translates to:
  /// **'No events on this date.'**
  String get noEventsOnThisDate;

  /// No description provided for @noUpcomingEventsRightNow.
  ///
  /// In en, this message translates to:
  /// **'No upcoming events right now.'**
  String get noUpcomingEventsRightNow;

  /// No description provided for @loadMore.
  ///
  /// In en, this message translates to:
  /// **'Load more'**
  String get loadMore;

  /// No description provided for @holiday.
  ///
  /// In en, this message translates to:
  /// **'Holiday'**
  String get holiday;

  /// No description provided for @meeting.
  ///
  /// In en, this message translates to:
  /// **'Meeting'**
  String get meeting;

  /// No description provided for @exam.
  ///
  /// In en, this message translates to:
  /// **'Exam'**
  String get exam;

  /// No description provided for @event.
  ///
  /// In en, this message translates to:
  /// **'Event'**
  String get event;

  /// No description provided for @stayConnectedToYourChildsSchoolJourney.
  ///
  /// In en, this message translates to:
  /// **'Stay connected to your child\'s school journey'**
  String get stayConnectedToYourChildsSchoolJourney;

  /// No description provided for @parentSignIn.
  ///
  /// In en, this message translates to:
  /// **'Parent Sign In'**
  String get parentSignIn;

  /// No description provided for @accessYourChildsAttendanceUpdatesAndRequests.
  ///
  /// In en, this message translates to:
  /// **'Access your child\'s attendance, updates, and requests.'**
  String get accessYourChildsAttendanceUpdatesAndRequests;

  /// No description provided for @emailAddress.
  ///
  /// In en, this message translates to:
  /// **'Email address'**
  String get emailAddress;

  /// No description provided for @emailIsRequired.
  ///
  /// In en, this message translates to:
  /// **'Email is required'**
  String get emailIsRequired;

  /// No description provided for @enterAValidEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email'**
  String get enterAValidEmail;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @showPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

  /// No description provided for @passwordIsRequired.
  ///
  /// In en, this message translates to:
  /// **'Password is required'**
  String get passwordIsRequired;

  /// No description provided for @signingIn.
  ///
  /// In en, this message translates to:
  /// **'Signing in...'**
  String get signingIn;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get signIn;

  /// No description provided for @needHelpContactYourSchoolAdminForAccountSupport.
  ///
  /// In en, this message translates to:
  /// **'Need help? Contact your school admin for account support.'**
  String get needHelpContactYourSchoolAdminForAccountSupport;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
