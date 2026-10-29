import 'package:bloc/bloc.dart';

class LinkedInDraftCubit extends Cubit<String> {
  LinkedInDraftCubit() : super('');

  void createDraft({required String event, required String tone}) {
    final opener = switch (tone) {
      'Confident' => 'Proud to share a milestone from my journey:',
      'Grateful' => 'I am grateful for the opportunity to take part in',
      _ => 'A great learning experience at',
    };
    emit('$opener $event.\n\nI learned from talented peers, challenged myself to think differently, and came away with ideas I am excited to put into practice.\n\nThank you to everyone who made this experience possible. Looking forward to what comes next!\n\n#CampusPulse #StudentLife #LearningByDoing');
  }
}
