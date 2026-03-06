import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../l10n/app_localizations.dart';

class ParentLocaleController extends ChangeNotifier {
  Locale? _locale;

  Locale? get locale => _locale;

  void setLocaleCode(String languageCode) {
    final normalized = languageCode.trim().toLowerCase();
    if (normalized != 'en' && normalized != 'ar') return;
    final next = Locale(normalized);
    if (_locale == next) return;
    _locale = next;
    notifyListeners();
  }

  void clearLocaleOverride() {
    if (_locale == null) return;
    _locale = null;
    notifyListeners();
  }
}

extension ParentLocalizationX on BuildContext {
  AppLocalizations get l10n {
    final localizations = AppLocalizations.of(this);
    if (localizations != null) return localizations;

    final locale =
        Localizations.maybeLocaleOf(this) ??
        WidgetsBinding.instance.platformDispatcher.locale;
    final fallbackLocale = locale.languageCode.toLowerCase() == 'ar'
        ? const Locale('ar')
        : const Locale('en');
    return lookupAppLocalizations(fallbackLocale);
  }

  String tr(
    String key, {
    Map<String, String> args = const <String, String>{},
  }) {
    switch (key) {
      case 'NextGen School':
        return l10n.nextgenSchool;
      case 'Loading NextGen School':
        return l10n.loadingNextgenSchool;
      case 'Academic Stats':
        return l10n.academicStats;
      case 'Subject Details':
        return l10n.subjectDetails;
      case 'Attendance Summary':
        return l10n.attendanceSummary;
      case 'Timetable':
        return l10n.timetable;
      case 'Child Reports':
        return l10n.childReports;
      case 'Report':
        return l10n.report;
      case 'Attendance Requests':
        return l10n.attendanceRequests;
      case 'Updates':
        return l10n.updates;
      case 'Update':
        return l10n.update;
      case 'School Calendar':
        return l10n.schoolCalendar;
      case 'Messages':
        return l10n.messages;
      case 'Conversation':
        return l10n.conversation;
      case 'Profile':
        return l10n.profile;
      case 'Parent Dashboard':
        return l10n.parentDashboard;
      case 'Logout':
        return l10n.logout;
      case 'New Request':
        return l10n.newRequest;
      case 'Dashboard':
        return l10n.dashboard;
      case 'Requests':
        return l10n.requests;
      case 'Settings saved':
        return l10n.settingsSaved;
      case 'Loading settings...':
        return l10n.loadingSettings;
      case 'Could not load settings':
        return l10n.couldNotLoadSettings;
      case 'Preferences':
        return l10n.preferences;
      case 'Control notifications and language settings':
        return l10n.controlNotificationsAndLanguageSettings;
      case 'Saving...':
        return l10n.saving;
      case 'Save':
        return l10n.save;
      case 'Language':
        return l10n.language;
      case 'Choose your preferred app language':
        return l10n.chooseYourPreferredAppLanguage;
      case 'English':
        return l10n.english;
      case 'Arabic':
        return l10n.arabic;
      case 'Push notifications':
        return l10n.pushNotifications;
      case 'Email notifications':
        return l10n.emailNotifications;
      case 'Attendance alerts':
        return l10n.attendanceAlerts;
      case 'Grades alerts':
        return l10n.gradesAlerts;
      case 'Homework alerts':
        return l10n.homeworkAlerts;
      case 'Reports alerts':
        return l10n.reportsAlerts;
      case 'Save Settings':
        return l10n.saveSettings;
      case 'Could not load children':
        return l10n.couldNotLoadChildren;
      case 'No child selected':
        return l10n.noChildSelected;
      case 'Choose a linked child from the dashboard first.':
        return l10n.chooseALinkedChildFromTheDashboardFirst;
      case 'Monthly insights for {name}':
        return l10n.monthlyInsightsForName(args['name'] ?? '');
      case 'Could not load attendance':
        return l10n.couldNotLoadAttendance;
      case 'Retry':
        return l10n.retry;
      case 'No attendance data':
        return l10n.noAttendanceData;
      case 'No records available for this month.':
        return l10n.noRecordsAvailableForThisMonth;
      case 'Attendance Overview':
        return l10n.attendanceOverview;
      case 'Monthly summary for {name}':
        return l10n.monthlySummaryForName(args['name'] ?? '');
      case 'Breakdown':
        return l10n.breakdown;
      case 'Present, absent and late totals':
        return l10n.presentAbsentAndLateTotals;
      case 'Quick Access':
        return l10n.quickAccess;
      case 'Open related pages for this child':
        return l10n.openRelatedPagesForThisChild;
      case 'Previous':
        return l10n.previous;
      case 'Next':
        return l10n.next;
      case 'Previous month':
        return l10n.previousMonth;
      case 'Next month':
        return l10n.nextMonth;
      case 'Current month':
        return l10n.currentMonth;
      case 'Attendance performance':
        return l10n.attendancePerformance;
      case 'Present':
        return l10n.present;
      case 'Absent':
        return l10n.absent;
      case 'Late':
        return l10n.kLate;
      case 'Academics':
        return l10n.academics;
      case 'Reports':
        return l10n.reports;
      case 'Excellent':
        return l10n.excellent;
      case 'On Track':
        return l10n.onTrack;
      case 'Needs Focus':
        return l10n.needsFocus;
      case 'Choose a linked child from dashboard first.':
        return l10n.chooseALinkedChildFromDashboardFirst;
      case 'View daily, monthly and AI summaries for {name}.':
        return l10n.viewDailyMonthlyAndAiSummariesForName(args['name'] ?? '');
      case 'Could not load reports':
        return l10n.couldNotLoadReports;
      case 'No reports found':
        return l10n.noReportsFound;
      case 'No reports available for this filter.':
        return l10n.noReportsAvailableForThisFilter;
      case 'Available Reports':
        return l10n.availableReports;
      case '{count} report found':
        return l10n.countReportFound(args['count'] ?? '');
      case '{count} reports found':
        return l10n.countReportsFound(args['count'] ?? '');
      case 'Report Type':
        return l10n.reportType;
      case 'Filter by report category':
        return l10n.filterByReportCategory;
      case 'Open to view this {type} report.':
        return l10n.openToViewThisTypeReport(args['type'] ?? '');
      case 'New':
        return l10n.kNew;
      case 'HTML':
        return l10n.html;
      case 'Daily':
        return l10n.daily;
      case 'Monthly':
        return l10n.monthly;
      case 'AI':
        return l10n.ai;
      case 'Today':
        return l10n.today;
      case 'Yesterday':
        return l10n.yesterday;
      case 'Weekly Timetable':
        return l10n.weeklyTimetable;
      case 'Class schedule for {name}':
        return l10n.classScheduleForName(args['name'] ?? '');
      case 'Week of {date}':
        return l10n.weekOfDate(args['date'] ?? '');
      case 'Could not load timetable':
        return l10n.couldNotLoadTimetable;
      case 'No timetable entries':
        return l10n.noTimetableEntries;
      case 'No class periods found for this week.':
        return l10n.noClassPeriodsFoundForThisWeek;
      case 'Class details unavailable':
        return l10n.classDetailsUnavailable;
      case 'Week Overview':
        return l10n.weekOverview;
      case '{count} periods':
        return l10n.countPeriods(args['count'] ?? '');
      case 'Daily Schedule':
        return l10n.dailySchedule;
      case 'Class periods grouped by day':
        return l10n.classPeriodsGroupedByDay;
      case 'Previous week':
        return l10n.previousWeek;
      case 'Next week':
        return l10n.nextWeek;
      case 'Teaching Days':
        return l10n.teachingDays;
      case 'Total Periods':
        return l10n.totalPeriods;
      case 'Subject':
        return l10n.subject;
      case 'Teacher':
        return l10n.teacher;
      case 'Period':
        return l10n.period;
      case 'Day {day}':
        return l10n.dayDay(args['day'] ?? '');
      case 'Loading attendance requests...':
        return l10n.loadingAttendanceRequests;
      case 'Could not load requests':
        return l10n.couldNotLoadRequests;
      case '{count} pending requests':
        return l10n.countPendingRequests(args['count'] ?? '');
      case 'Attendance requests':
        return l10n.attendanceRequests2;
      case 'Track request decisions and keep records updated':
        return l10n.trackRequestDecisionsAndKeepRecordsUpdated;
      case 'Submit absence, leave, and time adjustment requests':
        return l10n.submitAbsenceLeaveAndTimeAdjustmentRequests;
      case 'No attendance requests yet':
        return l10n.noAttendanceRequestsYet;
      case 'Create a request to report absence, leave, or a time adjustment.':
        return l10n.createARequestToReportAbsenceLeaveOrATimeAdjustment;
      case 'Create Request':
        return l10n.createRequest;
      case 'Cancel request?':
        return l10n.cancelRequest;
      case 'This will cancel your pending attendance request. This cannot be undone.':
        return l10n.thisWillCancelYourPendingAttendanceRequestThisCannotBeUndone;
      case 'Keep':
        return l10n.keep;
      case 'Cancel Request':
        return l10n.cancelRequest2;
      case 'Request cancelled':
        return l10n.requestCancelled;
      case 'Pending':
        return l10n.pending;
      case 'Approved':
        return l10n.approved;
      case 'Rejected':
        return l10n.rejected;
      case 'Cancelled':
        return l10n.cancelled;
      case 'Total':
        return l10n.total;
      case 'Cancel':
        return l10n.cancel;
      case 'Loading request details...':
        return l10n.loadingRequestDetails;
      case 'Could not load request':
        return l10n.couldNotLoadRequest;
      case 'Request not found':
        return l10n.requestNotFound;
      case 'This request may have been removed.':
        return l10n.thisRequestMayHaveBeenRemoved;
      case 'Attendance Request Details':
        return l10n.attendanceRequestDetails;
      case 'Timeline':
        return l10n.timeline;
      case 'Submission and review history':
        return l10n.submissionAndReviewHistory;
      case 'Submitted':
        return l10n.submitted;
      case 'Pending review':
        return l10n.pendingReview;
      case 'Reviewed':
        return l10n.reviewed;
      case 'Awaiting review':
        return l10n.awaitingReview;
      case 'Request Information':
        return l10n.requestInformation;
      case 'Type, date and notes':
        return l10n.typeDateAndNotes;
      case 'Request date':
        return l10n.requestDate;
      case 'Start date':
        return l10n.startDate;
      case 'End date':
        return l10n.endDate;
      case 'Time':
        return l10n.time;
      case 'Notes':
        return l10n.notes;
      case 'Review note':
        return l10n.reviewNote;
      case 'Requester':
        return l10n.requester;
      case 'Reviewed by':
        return l10n.reviewedBy;
      case 'Please select a start and end date':
        return l10n.pleaseSelectAStartAndEndDate;
      case 'End date must be after start date':
        return l10n.endDateMustBeAfterStartDate;
      case 'Please select a date':
        return l10n.pleaseSelectADate;
      case 'Please select from and to time':
        return l10n.pleaseSelectFromAndToTime;
      case 'To time must be later than from time':
        return l10n.toTimeMustBeLaterThanFromTime;
      case 'Request submitted successfully':
        return l10n.requestSubmittedSuccessfully;
      case 'New Attendance Request':
        return l10n.newAttendanceRequest;
      case 'Requests are reviewed by your school administrator. You can cancel a pending request before it is processed.':
        return l10n.requestsAreReviewedByYourSchoolAdministratorYouCanCancelAPendingRequestBeforeItIsProcessed;
      case '1. Request Type':
        return l10n.k1RequestType;
      case 'Choose a request type':
        return l10n.chooseARequestType;
      case 'Request Type':
        return l10n.requestType;
      case 'Please select a request type':
        return l10n.pleaseSelectARequestType;
      case '2. Student':
        return l10n.k2Student;
      case 'Select student':
        return l10n.selectStudent;
      case 'Student':
        return l10n.student;
      case 'Please select a student':
        return l10n.pleaseSelectAStudent;
      case '3. Date Range':
        return l10n.k3DateRange;
      case '3. Date':
        return l10n.k3Date;
      case 'From time':
        return l10n.fromTime;
      case 'To time':
        return l10n.toTime;
      case '4. Notes (optional)':
        return l10n.k4NotesOptional;
      case 'Describe the reason for this request (optional)…':
        return l10n.describeTheReasonForThisRequestOptional;
      case 'Submitting…':
        return l10n.submitting;
      case 'Submit Request':
        return l10n.submitRequest;
      case 'Type & Student':
        return l10n.typeAndStudent;
      case 'Date & Notes':
        return l10n.dateAndNotes;
      case 'Review':
        return l10n.review;
      case 'Tap to select a date':
        return l10n.tapToSelectADate;
      case 'Selected Date':
        return l10n.selectedDate;
      case 'Request Date':
        return l10n.requestDate2;
      case 'Select time':
        return l10n.selectTime;
      case 'Loading children...':
        return l10n.loadingChildren;
      case 'Could not load academics':
        return l10n.couldNotLoadAcademics;
      case 'No academic scores yet':
        return l10n.noAcademicScoresYet;
      case 'Assessments will appear here once teachers publish grades.':
        return l10n.assessmentsWillAppearHereOnceTeachersPublishGrades;
      case 'Jump to attendance, timetable and reports':
        return l10n.jumpToAttendanceTimetableAndReports;
      case 'Attendance':
        return l10n.attendance;
      case 'Date Range':
        return l10n.dateRange;
      case 'Monthly average percentage window':
        return l10n.monthlyAveragePercentageWindow;
      case 'Last {months}M':
        return l10n.lastMonthsM(args['months'] ?? '');
      case 'Subjects':
        return l10n.subjects;
      case 'Tap a subject to open category breakdowns':
        return l10n.tapASubjectToOpenCategoryBreakdowns;
      case 'Overall Academic Average':
        return l10n.overallAcademicAverage;
      case '{count} subjects':
        return l10n.countSubjects(args['count'] ?? '');
      case 'Method: Average percentage • Period: Month':
        return l10n.methodAveragePercentagePeriodMonth;
      case '{count} assessments':
        return l10n.countAssessments(args['count'] ?? '');
      case 'Good':
        return l10n.good;
      case 'Loading subject details...':
        return l10n.loadingSubjectDetails;
      case 'Could not load subject details':
        return l10n.couldNotLoadSubjectDetails;
      case 'No subject data':
        return l10n.noSubjectData;
      case 'No assessments were found for this subject.':
        return l10n.noAssessmentsWereFoundForThisSubject;
      case 'Overall score • {count} assessments':
        return l10n.overallScoreCountAssessments(args['count'] ?? '');
      case 'Method: Average percentage • Breakdown: Month • Last {months} months':
        return l10n.methodAveragePercentageBreakdownMonthLastMonthsMonths(args['months'] ?? '');
      case 'Average':
        return l10n.average;
      case 'Assessments':
        return l10n.assessments;
      case 'Window':
        return l10n.window;
      case 'Assessment Categories':
        return l10n.assessmentCategories;
      case 'Category-wise performance':
        return l10n.categoryWisePerformance;
      case 'No category scores available.':
        return l10n.noCategoryScoresAvailable;
      case 'Monthly Breakdown':
        return l10n.monthlyBreakdown;
      case 'Progress by month':
        return l10n.progressByMonth;
      case 'No monthly data available.':
        return l10n.noMonthlyDataAvailable;
      case 'Could not load update':
        return l10n.couldNotLoadUpdate;
      case 'No update found':
        return l10n.noUpdateFound;
      case 'This update is unavailable right now.':
        return l10n.thisUpdateIsUnavailableRightNow;
      case 'Could not load updates':
        return l10n.couldNotLoadUpdates;
      case 'Unread only':
        return l10n.unreadOnly;
      case 'All types':
        return l10n.allTypes;
      case 'Could not load messages':
        return l10n.couldNotLoadMessages;
      case 'No conversations yet':
        return l10n.noConversationsYet;
      case 'Messages from teachers and school staff will appear here.':
        return l10n.messagesFromTeachersAndSchoolStaffWillAppearHere;
      case 'New message':
        return l10n.newMessage;
      case 'Could not load conversation':
        return l10n.couldNotLoadConversation;
      case 'Type your reply...':
        return l10n.typeYourReply;
      case 'Could not open conversation: {error}':
        return l10n.couldNotOpenConversationError(args['error'] ?? '');
      case 'Messages from teachers and school staff':
        return l10n.messagesFromTeachersAndSchoolStaff;
      case 'Could not load calendar':
        return l10n.couldNotLoadCalendar;
      case 'Track monthly activities and upcoming events':
        return l10n.trackMonthlyActivitiesAndUpcomingEvents;
      case 'Refresh':
        return l10n.refresh;
      case 'Notifications':
        return l10n.notifications;
      case 'Enable or mute calendar alerts':
        return l10n.enableOrMuteCalendarAlerts;
      case 'Upcoming Events':
        return l10n.upcomingEvents;
      case 'Next {count} scheduled items':
        return l10n.nextCountScheduledItems(args['count'] ?? '');
      case 'Try again':
        return l10n.tryAgain;
      case 'Profile unavailable':
        return l10n.profileUnavailable;
      case 'Sign in again to view your profile information.':
        return l10n.signInAgainToViewYourProfileInformation;
      case 'Parent Information':
        return l10n.parentInformation;
      case 'Your account details':
        return l10n.yourAccountDetails;
      case 'Full Name':
        return l10n.fullName;
      case 'Email':
        return l10n.email;
      case 'School':
        return l10n.school;
      case 'Role':
        return l10n.role;
      case 'Children':
        return l10n.children;
      case 'Basic student information':
        return l10n.basicStudentInformation;
      case 'Name':
        return l10n.name;
      case 'Student ID':
        return l10n.studentId;
      case 'Grade':
        return l10n.grade;
      case 'Section':
        return l10n.section;
      case 'Class':
        return l10n.kClass;
      case 'Pending Requests':
        return l10n.pendingRequests;
      case 'Recent Updates':
        return l10n.recentUpdates;
      case 'Could not load dashboard':
        return l10n.couldNotLoadDashboard;
      case 'No linked children':
        return l10n.noLinkedChildren;
      case 'Calendar':
        return l10n.calendar;
      case 'Overall performance':
        return l10n.overallPerformance;
      case 'See all':
        return l10n.seeAll;
      case 'Unread':
        return l10n.unread;
      case 'Review pending requests':
        return l10n.reviewPendingRequests;
      case 'Student {index}':
        return l10n.studentIndex(args['index'] ?? '');
      case 'Student ID: {id}':
        return l10n.studentIdId(args['id'] ?? '');
      case 'No pending requests':
        return l10n.noPendingRequests;
      case '{count}m ago':
        return l10n.countMAgo(args['count'] ?? '');
      case '{count}h ago':
        return l10n.countHAgo(args['count'] ?? '');
      case '{count}d ago':
        return l10n.countDAgo(args['count'] ?? '');
      case 'now':
        return l10n.now;
      case 'Good {greet}, {name}':
        return l10n.goodGreetName(args['greet'] ?? '', args['name'] ?? '');
      case 'Morning':
        return l10n.morning;
      case 'Afternoon':
        return l10n.afternoon;
      case 'Evening':
        return l10n.evening;
      case 'All':
        return l10n.all;
      case 'Powered by {appName}':
        return l10n.poweredByAppname(args['appName'] ?? '');
      case 'Parent':
        return l10n.parent;
      case 'Ask school admin to verify your parent email in student records.':
        return l10n.askSchoolAdminToVerifyYourParentEmailInStudentRecords;
      case 'Viewing child':
        return l10n.viewingChild;
      case 'No recent updates for this child.':
        return l10n.noRecentUpdatesForThisChild;
      case 'No updates yet':
        return l10n.noUpdatesYet;
      case 'Updates from teachers will appear here':
        return l10n.updatesFromTeachersWillAppearHere;
      case 'Could not load this update.':
        return l10n.couldNotLoadThisUpdate;
      case 'Loading update...':
        return l10n.loadingUpdate;
      case 'No content available for this update.':
        return l10n.noContentAvailableForThisUpdate;
      case 'Could not render HTML content.':
        return l10n.couldNotRenderHtmlContent;
      case 'Loading...':
        return l10n.loading;
      case 'Parent profile':
        return l10n.parentProfile;
      case 'Not available':
        return l10n.notAvailable;
      case 'Could not load child information.':
        return l10n.couldNotLoadChildInformation;
      case 'No linked children found for this account.':
        return l10n.noLinkedChildrenFoundForThisAccount;
      case 'Loading messages...':
        return l10n.loadingMessages;
      case '{count} unread messages':
        return l10n.countUnreadMessages(args['count'] ?? '');
      case 'All caught up':
        return l10n.allCaughtUp;
      case 'Loading conversation...':
        return l10n.loadingConversation;
      case 'No messages yet':
        return l10n.noMessagesYet;
      case 'New Conversation':
        return l10n.newConversation;
      case 'No teachers available to message right now.':
        return l10n.noTeachersAvailableToMessageRightNow;
      case '{label}: {value}':
        return l10n.labelValue(args['label'] ?? '', args['value'] ?? '');
      case 'No new updates for this child right now.':
        return l10n.noNewUpdatesForThisChildRightNow;
      case 'Just now':
        return l10n.justNow;
      case 'Attendance {value}%':
        return l10n.attendanceValue(args['value'] ?? '');
      case 'Section {section}':
        return l10n.sectionSection(args['section'] ?? '');
      case 'Class information unavailable':
        return l10n.classInformationUnavailable;
      case 'Loading calendar...':
        return l10n.loadingCalendar;
      case '{count} events on {date}':
        return l10n.countEventsOnDate(args['count'] ?? '', args['date'] ?? '');
      case 'No events on this date.':
        return l10n.noEventsOnThisDate;
      case 'No upcoming events right now.':
        return l10n.noUpcomingEventsRightNow;
      case 'Load more':
        return l10n.loadMore;
      case 'Holiday':
        return l10n.holiday;
      case 'Meeting':
        return l10n.meeting;
      case 'Exam':
        return l10n.exam;
      case 'Event':
        return l10n.event;
      default:
        return key;
    }
  }

  String formatYyyyMmDd(DateTime date) {
    return DateFormat('yyyy-MM-dd', _intlLocale(this)).format(date);
  }

  String formatMonthYear(DateTime date) {
    return DateFormat.yMMMM(_intlLocale(this)).format(date);
  }

  String formatMonthDay(DateTime date) {
    return DateFormat.MMMd(_intlLocale(this)).format(date);
  }

  String formatLongDate(DateTime date) {
    return DateFormat.yMMMMEEEEd(_intlLocale(this)).format(date);
  }

  String formatWeekday(int weekday) {
    final anchor = DateTime.utc(2024, 1, 1);
    return DateFormat.EEEE(_intlLocale(this)).format(
      anchor.add(Duration(days: weekday - 1)),
    );
  }
}

String _intlLocale(BuildContext context) {
  final locale = Localizations.localeOf(context);
  final country = locale.countryCode;
  if (country == null || country.isEmpty) {
    return locale.languageCode;
  }
  return '${locale.languageCode}_$country';
}
