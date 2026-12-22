/// The 18+ gate (§17.1 step 1). Age is counted on the calendar date in India (IST, UTC+05:30, §37),
/// whatever time zone the phone is set to.
abstract final class AgeGate {
  static const minimumAge = 18;

  /// 13 to 17 can join with a parent or guardian's approval (plan v2 Phase 7); under 13 waits.
  static const minimumMinorAge = 13;
  static const istOffset = Duration(hours: 5, minutes: 30);

  /// Shown exactly (also the server's `UNDER_18` message).
  static const under18Message =
      'HeyMey is for 18+. See you on your 18th birthday.';

  /// Under 13: the waitlist only (the server's `UNDER_13` message).
  static const under13Message =
      'HeyMey needs you to be 13 or older. Join the waitlist and we will tell you when we have something for you.';

  /// Today's calendar date in IST.
  static DateTime istToday(DateTime now) {
    final ist = now.toUtc().add(istOffset);
    return DateTime(ist.year, ist.month, ist.day);
  }

  /// Whole years between [dateOfBirth] and [today] (both calendar dates).
  static int ageOn(DateTime dateOfBirth, DateTime today) {
    var age = today.year - dateOfBirth.year;
    final beforeBirthday =
        today.month < dateOfBirth.month ||
        (today.month == dateOfBirth.month && today.day < dateOfBirth.day);
    if (beforeBirthday) age--;
    return age;
  }

  static bool isAdult(DateTime dateOfBirth, DateTime now) =>
      ageOn(dateOfBirth, istToday(now)) >= minimumAge;

  /// 13 to 17: needs a guardian's approval.
  static bool isMinor(DateTime dateOfBirth, DateTime now) {
    final age = ageOn(dateOfBirth, istToday(now));
    return age >= minimumMinorAge && age < minimumAge;
  }

  /// True when day/month/year form a real calendar date.
  static bool isRealDate(int year, int month, int day) {
    final d = DateTime(year, month, day);
    return d.year == year && d.month == month && d.day == day;
  }
}
