abstract class ProfileState {}

class ProfileInitialState extends ProfileState {}

class ProfileLoadedState extends ProfileState {}

class ProfileSavingState extends ProfileState {}

class ProfileSuccessState extends ProfileState {
  final String message;
  ProfileSuccessState(this.message);
}

class ProfileErrorState extends ProfileState {
  final String message;
  ProfileErrorState(this.message);
}

class ProfileUnauthorizedState extends ProfileState {}
