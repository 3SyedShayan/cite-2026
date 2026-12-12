part of '../configs.dart';

class BlocState<T> extends Equatable with BlocActionMixin {
  @override
  final BlocAction action;
  final dynamic meta;
  final T? data;
  final Fault? fault;

  BlocState({
    this.action = BlocAction.def,
    this.data,
    this.meta,
    this.fault, //
  });

  BlocState<T> copyWith({
    BlocAction? action,
    T? data,
    dynamic meta,
    Fault? fault,
    bool clearFault = false,
  }) {
    return BlocState<T>(
      action: action ?? this.action,
      data: data ?? this.data,
      meta: meta ?? this.meta,
      fault: clearFault ? null : (fault ?? this.fault),
    );
  }

  BlocState<T> merge(BlocState<T> model) {
    return BlocState<T>(
      action: model.action,
      meta: model.meta ?? meta,
      data: model.data ?? data,
      fault: model.fault ?? fault,
    );
  }

  T get getData => data!;

  bool get hasError => fault != null;
  String get errorMessage =>
      hasError ? fault!.message : 'Failed to get error message!';

  BlocState<T> toDefault() => copyWith(
    action: BlocAction.def,
    clearFault: true,
  );

  BlocState<T> toInit({dynamic meta}) => copyWith(
    action: BlocAction.init,
    meta: meta,
    clearFault: true,
  );
  BlocState<T> toPreparing({dynamic meta}) => copyWith(
    action: BlocAction.preparing,
    meta: meta,
    clearFault: true,
  );

  BlocState<T> toLoading({dynamic meta}) => copyWith(
    action: BlocAction.loading,
    meta: meta,
    clearFault: true,
  );
  BlocState<T> toSuccess({
    T? data,
    dynamic meta,
  }) => copyWith(
    action: BlocAction.success,
    data: data,
    meta: meta,
    clearFault: true,
  );
  BlocState<T> toFailed({
    Fault? fault,
    dynamic meta,
  }) {
    final effectiveFault = fault ?? this.fault;
    if (effectiveFault != null) {
      '${effectiveFault.runtimeType}: ${effectiveFault.message}\n${effectiveFault.stackTrace}'
          .appLog(
            level: AppLogLevel.error,
            tag: 'BLOC_FAILED',
          );
      unawaited(
        EnhancedCrashlytics.ins.recordNonFatalEvent(
          effectiveFault,
          effectiveFault.stackTrace,
          reason: effectiveFault.message,
          includeNavigation: true,
        ),
      );
    }
    return copyWith(
      meta: meta,
      action: BlocAction.failed,
      fault: effectiveFault,
    );
  }
  BlocState<T> toCancelled() => copyWith(
    action: BlocAction.cancelled,
    clearFault: true,
  );

  @override
  List<Object?> get props => [action, data, meta, fault];

  @override
  String toString() =>
      'BlocState(action: $action, data: ${data?.toString() ?? data}, meta: $meta, fault: $fault)';
}
