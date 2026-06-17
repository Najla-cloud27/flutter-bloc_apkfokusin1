import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fokusin_app1/blocs/progres/progres_event.dart';
import 'package:fokusin_app1/blocs/progres/progres_state.dart';
import 'package:fokusin_app1/data/repositories/progres_repository.dart';

class ProgresBloc extends Bloc<ProgresEvent, ProgresState> {
  final ProgresRepository _repository;

  ProgresBloc(this._repository) : super(ProgresInitial()) {
    on<LoadProgres>(_onLoad);
  }

  Future<void> _onLoad(LoadProgres event, Emitter<ProgresState> emit) async {
    emit(ProgresLoading());
    try {
      // Ambil progres berdasarkan tanggal (client-side calculation)
      final list = await _repository.getByDate();
      emit(ProgresLoaded(list));
    } catch (e) {
      try {
        final list = await _repository.getAll();
        emit(ProgresLoaded(list));
      } catch (e2) {
        emit(ProgresError(e2.toString()));
      }
    }
  }
}
