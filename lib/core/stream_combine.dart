import 'dart:async';

/// 把多个 Drift watch 流合成最新快照。
Stream<R> combineLatest2<A, B, R>(
  Stream<A> a,
  Stream<B> b,
  R Function(A a, B b) combine,
) {
  return combineLatest3<A, B, bool, R>(a, b, Stream.value(true), (av, bv, _) => combine(av, bv));
}

Stream<R> combineLatest3<A, B, C, R>(
  Stream<A> a,
  Stream<B> b,
  Stream<C> c,
  R Function(A a, B b, C c) combine,
) {
  return combineLatest4<A, B, C, bool, R>(
    a,
    b,
    c,
    Stream.value(true),
    (av, bv, cv, _) => combine(av, bv, cv),
  );
}

Stream<R> combineLatest4<A, B, C, D, R>(
  Stream<A> a,
  Stream<B> b,
  Stream<C> c,
  Stream<D> d,
  R Function(A a, B b, C c, D d) combine,
) {
  late final StreamController<R> controller;
  A? latestA;
  B? latestB;
  C? latestC;
  D? latestD;
  var hasA = false;
  var hasB = false;
  var hasC = false;
  var hasD = false;
  var started = false;
  StreamSubscription<A>? subA;
  StreamSubscription<B>? subB;
  StreamSubscription<C>? subC;
  StreamSubscription<D>? subD;

  void emit() {
    if (!hasA || !hasB || !hasC || !hasD) return;
    controller.add(combine(latestA as A, latestB as B, latestC as C, latestD as D));
  }

  Future<void> cancelAll() async {
    await subA?.cancel();
    await subB?.cancel();
    await subC?.cancel();
    await subD?.cancel();
  }

  controller = StreamController<R>(
    onListen: () {
      if (started) return;
      started = true;
      subA = a.listen(
        (value) {
          latestA = value;
          hasA = true;
          emit();
        },
        onError: controller.addError,
      );
      subB = b.listen(
        (value) {
          latestB = value;
          hasB = true;
          emit();
        },
        onError: controller.addError,
      );
      subC = c.listen(
        (value) {
          latestC = value;
          hasC = true;
          emit();
        },
        onError: controller.addError,
      );
      subD = d.listen(
        (value) {
          latestD = value;
          hasD = true;
          emit();
        },
        onError: controller.addError,
      );
    },
    onCancel: cancelAll,
  );
  return controller.stream;
}
