import 'dart:async';
import 'package:bloc/bloc.dart';

class TimerSessionState {
  final int? taskId;
  final String? taskName;
  final String? categoryName;
  final bool isRunning;
  final bool isLocked;
  final bool isPausedByCall;
  final int durationSeconds;
  final int remainingSeconds;

  const TimerSessionState({
    this.taskId,
    this.taskName,
    this.categoryName,
    this.isRunning = false,
    this.isLocked = false,
    this.isPausedByCall = false,
    this.durationSeconds = 0,
    this.remainingSeconds = 0,
  });

  TimerSessionState copyWith({
    int? taskId,
    String? taskName,
    String? categoryName,
    bool? isRunning,
    bool? isLocked,
    bool? isPausedByCall,
    int? durationSeconds,
    int? remainingSeconds,
  }) {
    return TimerSessionState(
      taskId: taskId ?? this.taskId,
      taskName: taskName ?? this.taskName,
      categoryName: categoryName ?? this.categoryName,
      isRunning: isRunning ?? this.isRunning,
      isLocked: isLocked ?? this.isLocked,
      isPausedByCall: isPausedByCall ?? this.isPausedByCall,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      remainingSeconds: remainingSeconds ?? this.remainingSeconds,
    );
  }
}

class TimerSessionCubit extends Cubit<TimerSessionState> {
  Timer? _tickTimer;

  TimerSessionCubit() : super(const TimerSessionState());

  void setTask(int taskId, String taskName, String categoryName, {int durationSeconds = 0}) {
    _tickTimer?.cancel();
    emit(state.copyWith(
      taskId: taskId,
      taskName: taskName,
      categoryName: categoryName,
      durationSeconds: durationSeconds,
      remainingSeconds: durationSeconds,
      isRunning: true,
      isLocked: true,
      isPausedByCall: false,
    ));
    _startTick();
  }

  void _startTick() {
    _tickTimer?.cancel();
    _tickTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (state.remainingSeconds > 0) {
        emit(state.copyWith(remainingSeconds: state.remainingSeconds - 1));
      } else {
        _tickTimer?.cancel();
        emit(state.copyWith(
          isRunning: false,
          isLocked: false,
          remainingSeconds: 0,
        ));
      }
    });
  }

  void togglePause() {
    if (state.isRunning) {
      _tickTimer?.cancel();
      emit(state.copyWith(
        isRunning: false,
        isLocked: false,
        isPausedByCall: false,
      ));
    } else if (state.remainingSeconds > 0) {
      emit(state.copyWith(
        isRunning: true,
        isLocked: true,
        isPausedByCall: false,
      ));
      _startTick();
    }
  }

  void pauseByCall() {
    _tickTimer?.cancel();
    emit(state.copyWith(
      isRunning: false,
      isLocked: false,
      isPausedByCall: true,
    ));
  }

  void lockReleased() {
    emit(state.copyWith(isLocked: false));
  }

  void clearTask() {
    _tickTimer?.cancel();
    emit(const TimerSessionState());
  }

  @override
  Future<void> close() {
    _tickTimer?.cancel();
    return super.close();
  }
}
