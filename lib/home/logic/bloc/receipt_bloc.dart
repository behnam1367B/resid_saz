import 'dart:typed_data';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:resid_saz/constants/model/receipt.dart';
import 'package:resid_saz/constants/utils/receipt_generator.dart';

part 'receipt_event.dart';
part 'receipt_state.dart';

class ReceiptBloc extends Bloc<ReceiptEvent, ReceiptState> {
  ReceiptBloc() : super(ReceiptInitial()) {
    on<MakeReceiptEvent>((event, emit) async {
      try {
        final image = await ReceiptGenerator.generate(event.receipt);
        emit(ReceiptSuccess(image));
      } catch (error, stackTrace) {
        addError(error, stackTrace);
        emit(ReceiptError());
      }
    });
  }
}
