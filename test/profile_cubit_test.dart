import 'package:flutter_test/flutter_test.dart';
import 'package:movie_app/Profile/cubit/profile_cubit.dart';
import 'package:movie_app/Profile/profile_data.dart';

void main() {
  group('ProfileCubit', () {
    test('createAccount updates name, email, phone, avatar and resets lists', () {
      final cubit = ProfileCubit();

      cubit.createAccount(
        name: '  Mohamed Ali  ',
        email: 'mohamed@example.com',
        phone: '01012345678',
        avatarPath: ProfileData.availableAvatars[2],
      );

      expect(cubit.state.isAuthenticated, isTrue);
      expect(cubit.state.profile.name, 'Mohamed Ali');
      expect(cubit.state.profile.email, 'mohamed@example.com');
      expect(cubit.state.profile.phone, '01012345678');
      expect(cubit.state.profile.avatarPath, ProfileData.availableAvatars[2]);
      expect(cubit.state.profile.wishListCount, 0);
      expect(cubit.state.profile.historyCount, 0);

      cubit.close();
    });

    test('updateProfile updates name, phone, and avatar', () {
      final cubit = ProfileCubit();

      cubit.updateProfile(
        name: 'Sara Ahmed',
        phone: '01111111111',
        avatarPath: ProfileData.availableAvatars[0],
      );

      expect(cubit.state.profile.name, 'Sara Ahmed');
      expect(cubit.state.profile.phone, '01111111111');
      expect(cubit.state.profile.avatarPath, ProfileData.availableAvatars[0]);

      cubit.close();
    });

    test('wishList and history actions update counts and items', () {
      final cubit = ProfileCubit();
      const movie1 = ProfileMovie(
        id: 'm1',
        title: 'Inception',
        posterPath: 'assets/images/Empty.png',
        rating: 8.8,
      );
      const movie2 = ProfileMovie(
        id: 'm2',
        title: 'Interstellar',
        posterPath: 'assets/images/Empty.png',
        rating: 8.7,
      );

      cubit.toggleWishList(movie1);
      cubit.addToWishList(movie2);
      expect(cubit.state.profile.wishListCount, 2);

      cubit.toggleWishList(movie1);
      expect(cubit.state.profile.wishListCount, 1);
      expect(cubit.state.profile.wishList.first.id, 'm2');

      cubit.addToHistory(movie1);
      cubit.addToHistory(movie2);
      expect(cubit.state.profile.historyCount, 2);

      cubit.removeFromHistory('m1');
      expect(cubit.state.profile.historyCount, 1);

      cubit.exitProfile();
      expect(cubit.state.isAuthenticated, isFalse);
      expect(cubit.state.profile.name, ProfileData.initial.name);
      expect(cubit.state.profile.wishListCount, 0);
      expect(cubit.state.profile.historyCount, 0);

      cubit.close();
    });
  });
}
