import 'package:equatable/equatable.dart';

/// Shared state shape for screens that load a value and run actions on it.
///
/// - [error]: loading failed and there is nothing to show.
/// - [notice]: one-shot message after an action (shown as a snackbar);
///   [noticeId] increments so the same text twice still fires.
class DataState<T> extends Equatable {
  final bool loading;
  final T? data;
  final String? error;
  final String? notice;
  final int noticeId;

  const DataState({
    this.loading = false,
    this.data,
    this.error,
    this.notice,
    this.noticeId = 0,
  });

  DataState<T> toLoading() =>
      DataState(loading: true, data: data, noticeId: noticeId);

  DataState<T> toData(T value) => DataState(data: value, noticeId: noticeId);

  DataState<T> toError(String message) =>
      DataState(data: data, error: message, noticeId: noticeId);

  DataState<T> withNotice(String message) => DataState(
        loading: loading,
        data: data,
        error: error,
        notice: message,
        noticeId: noticeId + 1,
      );

  @override
  List<Object?> get props => [loading, data, error, notice, noticeId];
}
