import 'package:go_router/go_router.dart';

import 'package:todo_app/features/todos/presentation/home_screen.dart';
import 'package:todo_app/features/todos/presentation/details_screen.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const HomeScreen(),
    ),
    GoRoute(
      path: '/details/:id',
      builder: (context, state) {
        final id = state.pathParameters['id']!;
        return DetailsScreen(todoId: id);
      },
    ),
  ],
);