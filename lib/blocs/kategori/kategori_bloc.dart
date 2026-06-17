import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fokusin_app1/blocs/kategori/kategori_event.dart';
import 'package:fokusin_app1/blocs/kategori/kategori_state.dart';
import 'package:fokusin_app1/data/repositories/kategori_repository.dart';
import 'package:fokusin_app1/models/kategori_model.dart';

class KategoriBloc extends Bloc<KategoriEvent, KategoriState> {
  final KategoriRepository _repository;

  KategoriBloc(this._repository) : super(KategoriInitial()) {
    on<LoadKategori>(_onLoad);
    on<CreateKategori>(_onCreate);
    on<UpdateKategori>(_onUpdate);
    on<DeleteKategori>(_onDelete);
  }

  Future<void> _onLoad(LoadKategori event, Emitter<KategoriState> emit) async {
    emit(KategoriLoading());
    try {
      final list = await _repository.getAll();
      emit(KategoriLoaded(list));
    } catch (e) {
      emit(KategoriError(e.toString()));
    }
  }

  Future<void> _onCreate(
      CreateKategori event, Emitter<KategoriState> emit) async {
    try {
      await _repository.create(event.kategori);
      add(LoadKategori());
    } catch (e) {
      emit(KategoriError(e.toString()));
    }
  }

  Future<void> _onUpdate(
      UpdateKategori event, Emitter<KategoriState> emit) async {
    try {
      await _repository.update(event.id, event.kategori);
      add(LoadKategori());
    } catch (e) {
      emit(KategoriError(e.toString()));
    }
  }

  Future<void> _onDelete(
      DeleteKategori event, Emitter<KategoriState> emit) async {
    try {
      await _repository.delete(event.id);
      add(LoadKategori());
    } catch (e) {
      emit(KategoriError(e.toString()));
    }
  }
}
