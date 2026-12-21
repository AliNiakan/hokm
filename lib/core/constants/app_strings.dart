/// تمامی متون فارسی رابط کاربری بازی حکم
abstract final class AppStrings {
  // نام و شعار بازی
  static const String appTitle = 'حکم';
  static const String appSubtitle = 'بازی اصیل ایرانی';
  static const String appTagline = 'آفلاین • هوشمند • طراحی ایرانی';

  // منوی اصلی
  static const String startGame = 'شروع بازی';
  static const String continueGame = 'ادامه بازی';
  static const String newGame = 'بازی جدید';
  static const String settings = 'تنظیمات';
  static const String tutorial = 'آموزش بازی';
  static const String statistics = 'آمار و سوابق';
  static const String about = 'درباره بازی';

  // سطوح دشواری
  static const String selectDifficulty = 'انتخاب سطح هوش مصنوعی';
  static const String easy = 'آسان';
  static const String normal = 'معمولی';
  static const String hard = 'سخت';
  static const String easyDesc = 'مناسب برای تازه‌کاران و یادگیری قوانین بازی';
  static const String normalDesc = 'هوش مصنوعی متعادل با حافظه و همکاری پایه با یار';
  static const String hardDesc = 'شمارش کامل برگ‌ها، تحلیل دست و استراتژی پیشرفته';

  // اصطلاحات بازی
  static const String hokm = 'حکم';
  static const String hand = 'دست';
  static const String suit = 'خال';
  static const String spades = 'پیک';
  static const String hearts = 'دل';
  static const String diamonds = 'خشت';
  static const String clubs = 'گشنیز';
  static const String hakem = 'حاکم';
  static const String partner = 'یار';
  static const String opponent = 'حریف';
  static const String score = 'امتیاز';
  static const String tricks = 'دورها';
  static const String round = 'دست';
  static const String matchScore = 'امتیاز کل';
  static const String yourTeam = 'تیم شما';
  static const String enemyTeam = 'تیم حریف';
  static const String cardsLeft = 'برگ';

  // بازیکنان
  static const String playerYou = 'شما';
  static const String playerPartner = 'سهراب (یار)';
  static const String playerRight = 'تهمینه';
  static const String playerLeft = 'فریدون';

  // پیام‌های وضعیت بازی
  static const String choosingHakem = 'در حال تعیین حاکم...';
  static const String dealingCards = 'در حال پخش برگ‌ها...';
  static const String selectTrumpPrompt = 'حاکم هستید؛ خال حکم را انتخاب کنید';
  static const String waitingForTrump = 'در انتظار انتخاب خال حکم...';
  static const String yourTurn = 'نوبت شماست';
  static const String playACard = 'یک برگ را انتخاب کنید';
  static const String hintLabel = 'پیشنهاد';
  static const String mustFollowSuit = 'باید خال زمین را بازی کنید';
  static const String notYourTurn = 'هنوز نوبت شما نشده است';
  static const String tapAgainOrPlay = 'برای بازی دوباره ضربه بزنید';
  static const String kotBonus = 'کت! (۲ امتیاز)';
  static const String hakemKotBonus = 'حاکم کت! (۳ امتیاز)';

  // نتایج دست و بازی
  static const String roundFinished = 'پایان دست';
  static const String matchFinished = 'پایان بازی';
  static const String yourTeamWonRound = 'تیم شما این دست را برد!';
  static const String enemyTeamWonRound = 'تیم حریف این دست را برد';
  static const String yourTeamWonMatch = 'تبریک! شما برنده بازی شدید';
  static const String enemyTeamWonMatch = 'تیم حریف برنده این بازی شد';
  static const String nextRound = 'دست بعدی';
  static const String playAgain = 'بازی مجدد';
  static const String backToMenu = 'بازگشت به منو';
  static const String resume = 'ادامه';
  static const String pause = 'توقف';
  static const String restartGame = 'شروع دوباره';
  static const String exitToMenu = 'خروج به منوی اصلی';

  // تنظیمات
  static const String soundEffects = 'افکت‌های صوتی';
  static const String music = 'موسیقی پس‌زمینه';
  static const String animationSpeed = 'سرعت انیمیشن';
  static const String speedSlow = 'آرام';
  static const String speedNormal = 'معمولی';
  static const String speedFast = 'تند';
  static const String reduceAnimations = 'کاهش انیمیشن‌ها';
  static const String cardStyle = 'ظاهر برگ‌ها';
  static const String styleTurquoise = 'فیروزه‌ای کلاسیک';
  static const String styleBurgundy = 'زرشکی شاهانه';
  static const String styleGold = 'طلایی سنتی';
  static const String language = 'زبان بازی';
  static const String persianLang = 'فارسی (پیش‌فرض)';
  static const String resetStats = 'پاک کردن آمار';
  static const String confirm = 'تایید';
  static const String cancel = 'انصراف';
  static const String close = 'بستن';
  static const String understood = 'متوجه شدم';

  // آمار
  static const String gamesPlayed = 'بازی‌های انجام‌شده';
  static const String gamesWon = 'بردها';
  static const String gamesLost = 'باخت‌ها';
  static const String winRate = 'نرخ برد';
  static const String roundsWon = 'دست‌های برده';
  static const String kotsScored = 'تعداد کت';
  static const String noHistory = 'هنوز هیچ بازی‌ای ثبت نشده است.';
  static const String matchHistory = 'تاریخچه بازی‌ها';
  static const String win = 'برد';
  static const String loss = 'باخت';

  // درباره بازی
  static const String aboutDescription =
      'بازی حکم اصیل ایرانی با طراحی مدرن و الهام‌گرفته از هنر و معماری سنتی ایران.\n\n'
      'این بازی کاملاً آفلاین است و هیچ نیازی به اینترنت یا سرور خارجی ندارد. '
      'هوش مصنوعی در سه سطح بدون تقلب و تنها با تحلیل اطلاعات قانونی بازی تصمیم‌گیری می‌کند.\n\n'
      'نسخه ۱٫۰٫۰';
}
