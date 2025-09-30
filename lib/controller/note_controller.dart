
import 'package:get/get_rx/src/rx_types/rx_types.dart';
import 'package:get/get_state_manager/src/simple/get_controllers.dart';

import 'package:get/get.dart';

class NoteController extends GetxController {
  RxInt note = 10.obs; // La note commence à 10.

  void incrementNote() {
    if (note.value < 10) {
      note++;
    }
  }

  void decrementNote() {
    if (note.value > 1) {
      note--;
    }
  }
}
