import 'dart:async';

/// Emits the latest values of three streams once each has emitted.
Stream<(A, B, C)> combineLatest3<A, B, C>(
  Stream<A> first,
  Stream<B> second,
  Stream<C> third,
) {
  late final StreamController<(A, B, C)> controller;
  final subscriptions = <StreamSubscription<Object?>>[];
  A? a;
  B? b;
  C? c;
  var hasA = false;
  var hasB = false;
  var hasC = false;

  void emit() {
    if (hasA && hasB && hasC) {
      controller.add((a as A, b as B, c as C));
    }
  }

  controller = StreamController<(A, B, C)>(
    onListen: () {
      subscriptions
        ..add(
          first.listen((value) {
            a = value;
            hasA = true;
            emit();
          }, onError: controller.addError),
        )
        ..add(
          second.listen((value) {
            b = value;
            hasB = true;
            emit();
          }, onError: controller.addError),
        )
        ..add(
          third.listen((value) {
            c = value;
            hasC = true;
            emit();
          }, onError: controller.addError),
        );
    },
    onCancel: () async {
      for (final subscription in subscriptions) {
        await subscription.cancel();
      }
      await controller.close();
    },
  );
  return controller.stream;
}

/// Emits the latest values of two streams once each has emitted.
Stream<(A, B)> combineLatest2<A, B>(Stream<A> first, Stream<B> second) =>
    combineLatest3<A, B, Null>(
      first,
      second,
      Stream<Null>.value(null),
    ).map((values) => (values.$1, values.$2));
