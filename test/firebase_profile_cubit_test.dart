import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:movie_app/core/constants/assets_manager.dart';
import 'package:movie_app/cubits/profile_cubit.dart';
import 'package:movie_app/firebase/firebase_auth_service.dart';
import 'package:movie_app/firebase/firebase_user_service.dart';
import 'package:movie_app/models/movie_model.dart';
import 'package:movie_app/models/profile_data.dart';

class _MockFirebaseAuthService extends Mock implements FirebaseAuthService {}

class _MockFirebaseUserService extends Mock implements FirebaseUserService {}

class _MockUserCredential extends Mock implements UserCredential {}

class _MockUser extends Mock implements User {}

void main() {
  late _MockFirebaseAuthService authService;
  late _MockFirebaseUserService userService;
  late _MockUserCredential credential;
  late _MockUser user;

  const sampleMovie = MovieModel(
    id: 42,
    title: 'Inception',
    year: 2010,
    rating: 8.8,
    genres: ['Sci-Fi', 'Action'],
  );

  setUpAll(() {
    registerFallbackValue(ProfileData.initial);
    registerFallbackValue(const <MovieModel>[]);
  });

  setUp(() {
    authService = _MockFirebaseAuthService();
    userService = _MockFirebaseUserService();
    credential = _MockUserCredential();
    user = _MockUser();

    when(() => authService.currentUser).thenReturn(null);
    when(() => credential.user).thenReturn(user);
    when(() => user.uid).thenReturn('uid-123');
    when(() => user.email).thenReturn('user@example.com');
    when(() => user.displayName).thenReturn('Test User');
    when(() => user.phoneNumber).thenReturn('');
    when(() => user.photoURL).thenReturn(null);
    when(() => user.updateDisplayName(any())).thenAnswer((_) async {});
    when(() => user.updatePhotoURL(any())).thenAnswer((_) async {});
  });

  group('ProfileCubit Firebase integration', () {
    test('starts with empty Watch List and empty History', () async {
      final cubit = ProfileCubit(
        authService: authService,
        userService: userService,
      );

      expect(cubit.state.wishListMovies, isEmpty);
      expect(cubit.state.historyMovies, isEmpty);
      expect(cubit.state.isAuthenticated, isFalse);

      await cubit.close();
    });

    test('registerWithEmail registers user and saves profile to Firestore',
        () async {
      when(
        () => authService.registerWithEmail(
          name: 'Test User',
          email: 'user@example.com',
          password: 'StrongPassword1!',
        ),
      ).thenAnswer((_) async => credential);

      when(
        () => userService.saveUserProfile(
          uid: 'uid-123',
          profile: any(named: 'profile'),
        ),
      ).thenAnswer((_) async {});

      final cubit = ProfileCubit(
        authService: authService,
        userService: userService,
      );

      final ok = await cubit.registerWithEmail(
        name: 'Test User',
        email: 'user@example.com',
        password: 'StrongPassword1!',
        phone: '01012345678',
        avatarPath: AssetsManager.avatar2,
      );

      expect(ok, isTrue);
      expect(cubit.state.isAuthenticated, isTrue);
      expect(cubit.state.uid, 'uid-123');
      expect(cubit.state.profile.name, 'Test User');
      expect(cubit.state.profile.wishList, isEmpty);
      expect(cubit.state.profile.history, isEmpty);

      verify(
        () => userService.saveUserProfile(
          uid: 'uid-123',
          profile: any(named: 'profile'),
        ),
      ).called(1);

      await cubit.close();
    });

    test('loginWithEmail loads profile, Watch List, and History from Firestore',
        () async {
      final storedProfile = ProfileData(
        name: 'Saved User',
        email: 'user@example.com',
        phone: '01099999999',
        avatarPath: AssetsManager.avatar4,
        wishList: const [sampleMovie],
        history: const [sampleMovie],
      );

      when(
        () => authService.signInWithEmail(
          email: 'user@example.com',
          password: 'StrongPassword1!',
        ),
      ).thenAnswer((_) async => credential);
      when(
        () => userService.getUserProfile('uid-123'),
      ).thenAnswer((_) async => storedProfile);

      final cubit = ProfileCubit(
        authService: authService,
        userService: userService,
      );

      final ok = await cubit.loginWithEmail(
        email: 'user@example.com',
        password: 'StrongPassword1!',
      );

      expect(ok, isTrue);
      expect(cubit.state.isAuthenticated, isTrue);
      expect(cubit.state.profile.name, 'Saved User');
      expect(cubit.state.wishListMovies, [sampleMovie]);
      expect(cubit.state.historyMovies, [sampleMovie]);

      await cubit.close();
    });

    test('toggleWishList and addToHistory sync changes to Firestore', () async {
      when(
        () => authService.signInWithEmail(
          email: 'user@example.com',
          password: 'StrongPassword1!',
        ),
      ).thenAnswer((_) async => credential);
      when(() => userService.getUserProfile('uid-123')).thenAnswer(
        (_) async => ProfileData(
          name: 'Test User',
          email: 'user@example.com',
          avatarPath: AssetsManager.avatar1,
        ),
      );
      when(
        () => userService.updateWishList(
          uid: 'uid-123',
          wishList: any(named: 'wishList'),
        ),
      ).thenAnswer((_) async {});
      when(
        () => userService.updateHistory(
          uid: 'uid-123',
          history: any(named: 'history'),
        ),
      ).thenAnswer((_) async {});

      final cubit = ProfileCubit(
        authService: authService,
        userService: userService,
      );

      await cubit.loginWithEmail(
        email: 'user@example.com',
        password: 'StrongPassword1!',
      );

      final added = cubit.toggleWishList(sampleMovie);
      expect(added, isTrue);
      expect(cubit.state.wishListMovies, [sampleMovie]);

      cubit.addToHistory(sampleMovie);
      expect(cubit.state.historyMovies, [sampleMovie]);

      final removed = cubit.toggleWishList(sampleMovie);
      expect(removed, isFalse);
      expect(cubit.state.wishListMovies, isEmpty);

      verify(
        () => userService.updateWishList(
          uid: 'uid-123',
          wishList: any(named: 'wishList'),
        ),
      ).called(2);
      verify(
        () => userService.updateHistory(
          uid: 'uid-123',
          history: [sampleMovie],
        ),
      ).called(1);

      await cubit.close();
    });

    test('exitProfile signs out of Firebase and clears session state', () async {
      when(() => authService.signOut()).thenAnswer((_) async {});

      final cubit = ProfileCubit(
        authService: authService,
        userService: userService,
      );
      cubit.addToHistory(sampleMovie);
      expect(cubit.state.historyMovies, [sampleMovie]);

      await cubit.exitProfile();

      verify(() => authService.signOut()).called(1);
      expect(cubit.state.isAuthenticated, isFalse);
      expect(cubit.state.historyMovies, isEmpty);
      expect(cubit.state.wishListMovies, isEmpty);

      await cubit.close();
    });

    test('loginWithGoogle signs in and restores user profile', () async {
      when(() => authService.signInWithGoogle())
          .thenAnswer((_) async => credential);
      when(() => userService.getUserProfile('uid-123'))
          .thenAnswer((_) async => null);
      when(
        () => userService.saveUserProfile(
          uid: 'uid-123',
          profile: any(named: 'profile'),
        ),
      ).thenAnswer((_) async {});

      final cubit = ProfileCubit(
        authService: authService,
        userService: userService,
      );

      final ok = await cubit.loginWithGoogle();

      expect(ok, isTrue);
      expect(cubit.state.isAuthenticated, isTrue);
      expect(cubit.state.uid, 'uid-123');
      expect(cubit.state.profile.name, 'Test User');

      await cubit.close();
    });

    test('updateProfile updates state, Auth displayName/photoURL, and Firestore',
        () async {
      when(() => authService.currentUser).thenReturn(user);
      when(() => userService.getUserProfile('uid-123'))
          .thenAnswer((_) async => null);
      when(
        () => userService.saveUserProfile(
          uid: 'uid-123',
          profile: any(named: 'profile'),
        ),
      ).thenAnswer((_) async {});
      when(
        () => userService.updateProfileFields(
          uid: 'uid-123',
          name: 'Updated Name',
          phone: '01011223344',
          avatarPath: AssetsManager.avatar5,
        ),
      ).thenAnswer((_) async {});

      final cubit = ProfileCubit(
        authService: authService,
        userService: userService,
      );

      final updated = await cubit.updateProfile(
        name: 'Updated Name',
        phone: '01011223344',
        avatarPath: AssetsManager.avatar5,
      );

      expect(updated, isTrue);
      expect(cubit.state.profile.name, 'Updated Name');
      expect(cubit.state.profile.phone, '01011223344');
      expect(cubit.state.profile.avatarPath, AssetsManager.avatar5);
      verify(() => user.updateDisplayName('Updated Name')).called(1);
      verify(() => user.updatePhotoURL(AssetsManager.avatar5)).called(1);
      verify(
        () => userService.updateProfileFields(
          uid: 'uid-123',
          name: 'Updated Name',
          phone: '01011223344',
          avatarPath: AssetsManager.avatar5,
        ),
      ).called(1);

      await cubit.close();
    });
  });
}
