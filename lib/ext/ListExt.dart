extension IterableExt<T> on Iterable<T> {
  void forIndex(void Function(int index, T item) action) {
    int index = 0;
    for (T item in this) {
      action(index++, item);
    }
  }
}
