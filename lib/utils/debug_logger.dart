class DebugLogger {
  static void log(String title, dynamic data) {
    print("\n========== $title ==========");
    if (data is Map) {
      data.forEach((k, v) => print("$k => $v"));
    } else {
      print(data);
    }
    print("================================\n");
  }
}