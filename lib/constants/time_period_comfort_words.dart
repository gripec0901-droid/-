import 'dart:math';

enum TimePeriod {
  morning, // 6-12点
  noon,    // 12-18点
  evening, // 18-24点
  night,   // 0-6点
}

final Map<TimePeriod, String> periodName = {
  TimePeriod.morning: "早上",
  TimePeriod.noon: "中午",
  TimePeriod.evening: "晚上",
  TimePeriod.night: "深夜",
};

TimePeriod getCurrentPeriod() {
  final hour = DateTime.now().hour;
  if (hour >= 6 && hour < 12) return TimePeriod.morning;
  if (hour >= 12 && hour < 18) return TimePeriod.noon;
  if (hour >= 18 && hour < 24) return TimePeriod.evening;
  return TimePeriod.night;
}

final Map<String, Map<TimePeriod, List<String>>> moodComfortWords = {
  '超开心': {
    TimePeriod.morning: [
      "早安✨！一早就能拥有超开心的心情，今天肯定超顺利～",
    ],
    TimePeriod.noon: [
      "午安😋！中午还能这么开心，胃口都会变好哦～",
    ],
    TimePeriod.evening: [
      "晚上好🌙！一天结束还能这么开心，太幸福啦～",
    ],
    TimePeriod.night: [
      "深夜啦🌌！还能这么开心，连星星都为你亮啦～",
    ],
  },
  '超棒': {
    TimePeriod.morning: [
      "早安💪！一早就能这么棒，今天肯定超厉害～",
    ],
    TimePeriod.noon: [
      "午安💪！中午还能这么棒，下午更有动力～",
    ],
    TimePeriod.evening: [
      "晚上好💪！一天结束还能这么棒，为你骄傲～",
    ],
    TimePeriod.night: [
      "深夜啦💪！还能这么棒，连月亮都为你骄傲～",
    ],
  },
  '超满足': {
    TimePeriod.morning: [
      "早安✨！一早就能超满足，今天肯定顺顺利利～",
    ],
    TimePeriod.noon: [
      "午安😋！中午就能超满足，胃口肯定特别好～",
    ],
    TimePeriod.evening: [
      "晚上好🌙！一天结束还能超满足，太幸福啦～",
    ],
    TimePeriod.night: [
      "深夜啦🌌！还能超满足，连星星都为你亮啦～",
    ],
  },
  '还不错': {
    TimePeriod.morning: [
      "早安～！一早还不错，今天也会好好的～",
    ],
    TimePeriod.noon: [
      "午安～！中午还不错，下午继续加油～",
    ],
    TimePeriod.evening: [
      "晚上好～！一天结束还不错，为你骄傲～",
    ],
    TimePeriod.night: [
      "深夜啦～！还不错，连月亮都为你加油～",
    ],
  },
  '平静': {
    TimePeriod.morning: [
      "早安～平静的早晨，带来平静的一天～",
    ],
    TimePeriod.noon: [
      "午安～平静的中午，好好享受这份宁静～",
    ],
    TimePeriod.evening: [
      "晚上好～平静的夜晚，好好放松一下～",
    ],
    TimePeriod.night: [
      "深夜啦～平静的深夜，连星星都为你安静～",
    ],
  },
  '平淡': {
    TimePeriod.morning: [
      "早安～平淡的早晨也很好，平淡才是真～",
    ],
    TimePeriod.noon: [
      "午安～平淡的中午也很好，好好吃饭～",
    ],
    TimePeriod.evening: [
      "晚上好～平淡的夜晚也很好，好好放松～",
    ],
    TimePeriod.night: [
      "深夜啦～平淡的深夜也很好，连星星都为你安静～",
    ],
  },
  '没什么感觉': {
    TimePeriod.morning: [
      "早安～没什么感觉也没关系，今天慢慢来～",
    ],
    TimePeriod.noon: [
      "午安～没什么感觉也没关系，先好好吃饭～",
    ],
    TimePeriod.evening: [
      "晚上好～没什么感觉也没关系，好好放松～",
    ],
    TimePeriod.night: [
      "深夜啦～没什么感觉也没关系，连星星都陪着你～",
    ],
  },
  '有点emo': {
    TimePeriod.morning: [
      "早安😘～一早有点emo没关系，我陪着你～",
    ],
    TimePeriod.noon: [
      "午安😘～中午有点emo没关系，先好好吃饭～",
    ],
    TimePeriod.evening: [
      "晚上好😘～晚上有点emo没关系，我陪着你～",
    ],
    TimePeriod.night: [
      "深夜啦😘～深夜有点emo没关系，我陪着你～",
    ],
  },
  '不太舒服': {
    TimePeriod.morning: [
      "早安😘～一早不太舒服吗？好好照顾自己～",
    ],
    TimePeriod.noon: [
      "午安😘～中午不太舒服吗？先好好吃饭～",
    ],
    TimePeriod.evening: [
      "晚上好😘～晚上不太舒服吗？我陪着你～",
    ],
    TimePeriod.night: [
      "深夜啦😘～深夜不太舒服吗？我陪着你～",
    ],
  },
  '略烦躁': {
    TimePeriod.morning: [
      "早安😘～一早略烦躁没关系，我陪着你～",
    ],
    TimePeriod.noon: [
      "午安😘～中午略烦躁没关系，先好好吃饭～",
    ],
    TimePeriod.evening: [
      "晚上好😘～晚上略烦躁没关系，我陪着你～",
    ],
    TimePeriod.night: [
      "深夜啦😘～深夜略烦躁没关系，我陪着你～",
    ],
  },
  '有点累': {
    TimePeriod.morning: [
      "早安😘～一早有点累吗？好好歇一会儿～",
    ],
    TimePeriod.noon: [
      "午安😘～中午有点累吗？先好好吃饭～",
    ],
    TimePeriod.evening: [
      "晚上好😘～晚上有点累吗？我陪着你～",
    ],
    TimePeriod.night: [
      "深夜啦😘～深夜有点累吗？我陪着你～",
    ],
  },
  '小失落': {
    TimePeriod.morning: [
      "早安😘～一早有点小失落没关系，我陪着你～",
    ],
    TimePeriod.noon: [
      "午安😘～中午有点小失落没关系，先好好吃饭～",
    ],
    TimePeriod.evening: [
      "晚上好😘～晚上有点小失落没关系，我陪着你～",
    ],
    TimePeriod.night: [
      "深夜啦😘～深夜有点小失落没关系，我陪着你～",
    ],
  },
  '难过': {
    TimePeriod.morning: [
      "早安😘～一早有点难过没关系，我陪着你～",
    ],
    TimePeriod.noon: [
      "午安😘～中午有点难过没关系，先好好吃饭～",
    ],
    TimePeriod.evening: [
      "晚上好😘～晚上有点难过没关系，我陪着你～",
    ],
    TimePeriod.night: [
      "深夜啦😘～深夜有点难过没关系，我陪着你～",
    ],
  },
  '委屈': {
    TimePeriod.morning: [
      "早安😘～一早有点委屈吗？抱抱你～",
    ],
    TimePeriod.noon: [
      "午安😘～中午有点委屈吗？先好好吃饭～",
    ],
    TimePeriod.evening: [
      "晚上好😘～晚上有点委屈吗？我陪着你～",
    ],
    TimePeriod.night: [
      "深夜啦😘～深夜有点委屈吗？我陪着你～",
    ],
  },
  '焦虑': {
    TimePeriod.morning: [
      "早安😘～一早有点焦虑吗？慢慢来～",
    ],
    TimePeriod.noon: [
      "午安😘～中午有点焦虑吗？先好好吃饭～",
    ],
    TimePeriod.evening: [
      "晚上好😘～晚上有点焦虑吗？我陪着你～",
    ],
    TimePeriod.night: [
      "深夜啦😘～深夜有点焦虑吗？我陪着你～",
    ],
  },
};

String getRandomComfortWord(String moodTag, TimePeriod period) {
  final defaultWords = [
    "${periodName[period]}好～我会一直陪着你，不管你是什么心情❤️",
  ];

  final periodWords = moodComfortWords[moodTag]?[period];
  if (periodWords != null && periodWords.isNotEmpty) {
    return periodWords[Random().nextInt(periodWords.length)];
  }

  return defaultWords[Random().nextInt(defaultWords.length)];
}
