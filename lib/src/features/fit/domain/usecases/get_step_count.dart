import 'package:dartz/dartz.dart';
import 'package:health_fit_tracker/src/core/error/failures.dart';
import 'package:health_fit_tracker/src/features/fit/domain/repositories/fit_repository.dart';

class GetStepCount {
  final FitRepository repository;

  GetStepCount(this.repository);

  Future<Either<Failure, int>> call() async {
    try {
      final steps = await repository.getStepCount();
      return Right(steps);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
