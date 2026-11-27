import 'package:flutter_test/flutter_test.dart';

import 'package:lw12_bloc/bloc/cart_bloc.dart';
import 'package:lw12_bloc/bloc/cart_event.dart';
import 'package:lw12_bloc/cubit/auth_cubit.dart';
import 'package:lw12_bloc/cubit/auth_state.dart';
import 'package:lw12_bloc/models/product.dart';

void main() {
  const book = Product(id: '1', name: 'Book', price: 100);
  const mouse = Product(id: '2', name: 'Mouse', price: 50);

  group('CartBloc', () {
    test('add, remove and clear products', () async {
      final bloc = CartBloc();

      bloc.add(const AddProductEvent(book));
      bloc.add(const AddProductEvent(mouse));
      await Future.delayed(Duration.zero);

      expect(bloc.state.count, 2);
      expect(bloc.state.totalPrice, 150);

      bloc.add(const RemoveProductEvent('1'));
      await Future.delayed(Duration.zero);

      expect(bloc.state.count, 1);
      expect(bloc.state.totalPrice, 50);

      bloc.add(const ClearCartEvent());
      await Future.delayed(Duration.zero);

      expect(bloc.state.items, isEmpty);

      await bloc.close();
    });
  });

  group('AuthCubit', () {
    test('correct login gives AuthSuccess', () async {
      final cubit = AuthCubit();

      await cubit.login('student@narxoz.kz', '123456');

      expect(cubit.state, isA<AuthSuccess>());

      await cubit.close();
    });

    test('wrong password gives AuthError', () async {
      final cubit = AuthCubit();

      await cubit.login('student@narxoz.kz', 'wrong');

      expect(cubit.state, const AuthError('Wrong email or password'));

      await cubit.close();
    });
  });
}
