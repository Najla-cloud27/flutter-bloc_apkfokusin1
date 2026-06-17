import 'package:equatable/equatable.dart';
import 'package:fokusin_app1/models/tugas_model.dart';

sealed class TugasEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

final class LoadTugas extends TugasEvent {
  @override
  List<Object?> get props => [];
}

final class CreateTugas extends TugasEvent {
  final TugasModel tugas;
  CreateTugas(this.tugas);

  @override
  List<Object?> get props => [tugas];
}

final class ToggleTugasSelesai extends TugasEvent {
  final int id;
  ToggleTugasSelesai(this.id);

  @override
  List<Object?> get props => [id];
}

final class DeleteTugas extends TugasEvent {
  final int id;
  DeleteTugas(this.id);

  @override
  List<Object?> get props => [id];
}
