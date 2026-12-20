import 'planner.dart';

/// key: (Arabic, English, icon). Keys match the server seed.
const defaultCategories = <String, (String, String, String)>{
  'dhikr': ('ذكر الله', 'Remembrance', 'tasbih'),
  'istighfar': ('الاستغفار', 'Seeking forgiveness', 'repeat'),
  'salawat': ('الصلاة على النبي', 'Blessings on the Prophet', 'star'),
  'quran': ('القرآن الكريم', 'Quran', 'quran'),
  'dua': ('الدعاء', 'Supplication', 'moon'),
  'prayer': ('الصلاة', 'Prayer', 'mosque'),
  'daily_adhkar': ('الأذكار اليومية', 'Daily adhkar', 'sunrise'),
  'general': ('تذكيرات عامة', 'General', 'bell'),
};

/// Used from the first launch until the first successful synchronisation.
const defaultReminders = [
  ReminderMessage(id: 'b1', category: 'dhikr', titleAr: 'سكينة | ذكر الله', bodyAr: 'سبحان الله وبحمده، سبحان الله العظيم.', titleEn: 'Sakeenah | Remembrance', bodyEn: 'Glory and praise be to Allah; glory be to Allah, the Most Great.', sortOrder: 1),
  ReminderMessage(id: 'b2', category: 'salawat', titleAr: 'سكينة | الصلاة على النبي', bodyAr: 'صلِّ على النبي ﷺ.', titleEn: 'Sakeenah | Salawat', bodyEn: 'Send blessings upon the Prophet ﷺ.', sortOrder: 2),
  ReminderMessage(id: 'b3', category: 'quran', titleAr: 'سكينة | القرآن الكريم', bodyAr: 'لا تنسَ قراءة وردك اليومي من القرآن.', titleEn: 'Sakeenah | Quran', bodyEn: 'Remember your daily portion of the Quran.', sortOrder: 3),
  ReminderMessage(id: 'b4', category: 'istighfar', titleAr: 'سكينة | الاستغفار', bodyAr: 'أستغفر الله العظيم وأتوب إليه.', titleEn: 'Sakeenah | Istighfar', bodyEn: 'I seek forgiveness from Allah the Almighty and repent to Him.', sortOrder: 4),
  ReminderMessage(id: 'b5', category: 'dhikr', titleAr: 'سكينة | ذكر الله', bodyAr: 'لا إله إلا الله وحده لا شريك له، له الملك وله الحمد، وهو على كل شيء قدير.', titleEn: 'Sakeenah | Remembrance', bodyEn: 'There is no god but Allah alone, without partner. His is the dominion and the praise, and He has power over all things.', sortOrder: 5),
  ReminderMessage(id: 'b6', category: 'dhikr', titleAr: 'سكينة | ذكر الله', bodyAr: 'لا حول ولا قوة إلا بالله.', titleEn: 'Sakeenah | Remembrance', bodyEn: 'There is no might nor power except with Allah.', sortOrder: 6),
  ReminderMessage(id: 'b7', category: 'prayer', titleAr: 'سكينة | قيام الليل', bodyAr: 'اجعل لك نصيباً من قيام الليل.', titleEn: 'Sakeenah | Night prayer', bodyEn: 'Keep a share of the night for prayer.', sortOrder: 7),
  ReminderMessage(id: 'b8', category: 'dua', titleAr: 'سكينة | الدعاء', bodyAr: 'خصّص لحظة الآن للدعاء لنفسك ولوالديك وللمسلمين.', titleEn: 'Sakeenah | Supplication', bodyEn: 'Take a moment to pray for yourself, your parents and all Muslims.', sortOrder: 8),
];

const defaultRule = ReminderRule();
