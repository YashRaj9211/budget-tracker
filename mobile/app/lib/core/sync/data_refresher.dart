/// Something that reloads part of the cache from the server.
abstract interface class DataRefresher {
  Future<void> refreshFromServer();
}
