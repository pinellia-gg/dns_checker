class SnackBarMessage {
  SnackBarMsgLevel msgLevel = SnackBarMsgLevel.TIP;
  String content = "";

  SnackBarMessage(this.content, {SnackBarMsgLevel level = SnackBarMsgLevel.TIP}) {
    msgLevel = level;
  }
}

enum SnackBarMsgLevel { TIP, WARNING, ERROR, SUCCESS }
