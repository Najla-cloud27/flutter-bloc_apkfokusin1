import 'package:equatable/equatable.dart';
import 'package:fokusin_app1/models/tugas_model.dart';

sealed class TugasState extends Equatable {
  @override
  List<Object?> get props => [];
}

final class TugasInitial extends TugasState {
  @override
  List<Object?> get props => [];
}

final class TugasLoading extends TugasState {
  @override
  List<Object?> get props => [];
}

final class TugasLoaded extends TugasState {
  final List<TugasModel> list;
  TugasLoaded(this.list);

  @override
  List<Object?> get props => [list];
}

final class TugasError extends TugasState {
  final String error;
  TugasError(this.error);

  @override
  List<Object?> get props => [error];
}
