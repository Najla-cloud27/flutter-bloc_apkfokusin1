import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fokusin_app1/blocs/tugas/tugas_event.dart';
import 'package:fokusin_app1/blocs/tugas/tugas_state.dart';
import 'package:fokusin_app1/data/repositories/tugas_repository.dart';
import 'package:fokusin_app1/models/tugas_model.dart';

class TugasBloc extends Bloc<TugasEvent, TugasState> {
  final TugasRepository _repository;

  TugasBloc(this._repository) : super(TugasInitial()) {
    on<LoadTugas>(_onLoad);
    on<CreateTugas>(_onCreate);
    on<ToggleTugasSelesai>(_onToggleSelesai);
    on<DeleteTugas>(_onDelete);
  }

  Future<void> _onLoad(LoadTugas event, Emitter<TugasState> emit) async {
    emit(TugasLoading());
    try {
      final list = await _repository.getAll();
      emit(TugasLoaded(list));
    } catch (e) {
      emit(TugasError(e.toString()));
    }
  }

  Future<void> _onCreate(CreateTugas event, Emitter<TugasState> emit) async {
    try {
      await _repository.create(event.tugas);
      add(LoadTugas());
    } catch (e) {
      emit(TugasError(e.toString()));
    }
  }

  Future<void> _onToggleSelesai(
      ToggleTugasSelesai event, Emitter<TugasState> emit) async {
    try {
      await _repository.toggleSelesai(event.id);
      add(LoadTugas());
    } catch (e) {
      emit(TugasError(e.toString()));
    }
  }

  Future<void> _onDelete(DeleteTugas event, Emitter<TugasState> emit) async {
    try {
      await _repository.delete(event.id);
      add(LoadTugas());
    } catch (e) {
      emit(TugasError(e.toString()));
    }
  }
}
