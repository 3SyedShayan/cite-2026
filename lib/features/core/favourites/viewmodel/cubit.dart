import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:detox/configs/configs.dart';
import 'package:detox/core/lifecycle/sign_out_cleanup_registry.dart';
import 'package:detox/core/services/analytics_service.dart';
import 'package:detox/features/core/favourites/models/favourite_place.dart';
import 'package:detox/features/core/favourites/repositories/favourites_repo.dart';
import 'package:detox/features/core/places/models/study_place.dart';
import 'package:detox/services/logging/app_log.dart';

part 'state.dart';

class FavouritesCubit extends Cubit<FavouritesState> {
  static FavouritesCubit c(BuildContext context, [bool listen = false]) =>
      BlocProvider.of<FavouritesCubit>(context, listen: listen);

  final FavouritesRepo _repo;
  final AnalyticsService _analytics;

  StreamSubscription<List<FavouritePlace>>? _sub;
  String? _uid;

  FavouritesCubit({
    FavouritesRepo? repo,
    AnalyticsService? analytics,
    SignOutCleanupRegistry? cleanupRegistry,
  }) : _repo = repo ?? FavouritesRepo.ins,
       _analytics = analytics ?? AnalyticsService.ins,
       super(FavouritesState.def()) {
    (cleanupRegistry ?? SignOutCleanupRegistry.ins).register(_clearOnSignOut);
  }

  Future<void> _clearOnSignOut() async {
    await _sub?.cancel();
    _sub = null;
    _uid = null;
    if (!isClosed) {
      emit(FavouritesState.def());
    }
  }

  Future<void> startObserving(String uid) async {
    if (_uid == uid && _sub != null) return;
    _uid = uid;
    await _sub?.cancel();
    if (isClosed) return;

    emit(state.copyWith(fetch: state.fetch.toLoading()));

    _sub = _repo.observeFavourites(uid).listen(
      (items) {
        if (isClosed) return;
        emit(
          state.copyWith(
            items: items,
            fetch: state.fetch.toSuccess(data: items),
          ),
        );
      },
      onError: (Object e, StackTrace s) {
        'Error observing favourites: $e\n$s'.appLog(
          tag: 'FAVOURITES',
          level: AppLogLevel.error,
        );
        if (!isClosed) {
          final fault = e is Fault ? e : Fault.fromObjectAndStackTrace(e, s);
          emit(state.copyWith(fetch: state.fetch.toFailed(fault: fault)));
        }
      },
    );
  }

  Future<void> retry() async {
    final uid = _uid;
    if (uid == null || uid.isEmpty) return;
    final prevSub = _sub;
    _sub = null;
    unawaited(prevSub?.cancel());
    await startObserving(uid);
  }

  Future<bool> toggleFavourite(StudyPlace place) async {
    final uid = _uid;
    if (uid == null || uid.isEmpty) {
      emit(
        state.copyWith(
          toggle: state.toggle.toFailed(
            fault: UnknownFault(
              'Please sign in to save favourite study places.',
              StackTrace.current,
            ),
          ),
        ),
      );
      return false;
    }

    final previous = state.items;
    final wasSaved = state.isFavourite(place.id);
    final updated = wasSaved
        ? previous.where((e) => e.placeId != place.id).toList()
        : [FavouritePlace.fromStudyPlace(place), ...previous];

    emit(
      state.copyWith(
        items: updated,
        toggle: state.toggle.toLoading(),
      ),
    );

    try {
      if (wasSaved) {
        await _repo.removeFavourite(uid, place.id);
      } else {
        await _repo.saveFavourite(uid, updated.first);
      }
      if (!isClosed) {
        emit(state.copyWith(toggle: state.toggle.toSuccess()));
      }
      unawaited(
        _analytics.logEvent('place_favourite_toggled', {
          'place_id': place.id,
          'saved': wasSaved ? 0 : 1,
        }),
      );
      return !wasSaved;
    } on Fault catch (f) {
      if (!isClosed) {
        emit(
          state.copyWith(
            items: previous,
            toggle: state.toggle.toFailed(fault: f),
          ),
        );
      }
      return wasSaved;
    } catch (e, s) {
      if (!isClosed) {
        emit(
          state.copyWith(
            items: previous,
            toggle: state.toggle.toFailed(
              fault: Fault.fromObjectAndStackTrace(e, s),
            ),
          ),
        );
      }
      return wasSaved;
    }
  }

  Future<void> removeFavourite(String placeId) async {
    final uid = _uid;
    if (uid == null || uid.isEmpty) return;

    final previous = state.items;
    final updated = previous.where((e) => e.placeId != placeId).toList();
    emit(state.copyWith(items: updated, toggle: state.toggle.toLoading()));

    try {
      await _repo.removeFavourite(uid, placeId);
      if (!isClosed) {
        emit(state.copyWith(toggle: state.toggle.toSuccess()));
      }
    } on Fault catch (f) {
      if (!isClosed) {
        emit(
          state.copyWith(
            items: previous,
            toggle: state.toggle.toFailed(fault: f),
          ),
        );
      }
    } catch (e, s) {
      if (!isClosed) {
        emit(
          state.copyWith(
            items: previous,
            toggle: state.toggle.toFailed(
              fault: Fault.fromObjectAndStackTrace(e, s),
            ),
          ),
        );
      }
    }
  }

  @override
  Future<void> close() {
    unawaited(_sub?.cancel());
    return super.close();
  }
}
