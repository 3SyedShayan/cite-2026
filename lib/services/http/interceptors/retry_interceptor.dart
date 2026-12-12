part of '../api.dart';

const int _maxRetries = 3;
const int _baseDelayMs = 1000;

/// Creates an HTTP client wrapped with exponential backoff retry handling.
http.Client _createRetryClient(http.Client inner) {
  return RetryClient(
    inner,
    retries: _maxRetries,
    when: (response) =>
        response.statusCode >= 500 && response.statusCode < 600,
    whenError: (error, _) =>
        error is SocketException ||
        error is TimeoutException ||
        error is http.ClientException,
    delay: (retryCount) => Duration(
      milliseconds: _baseDelayMs * (1 << retryCount),
    ),
    onRetry: (req, resp, retryCount) {
      'Retry attempt ${retryCount + 1}/$_maxRetries for ${req.url}'.appLog(
        tag: 'RETRY_CLIENT',
      );
    },
  );
}
