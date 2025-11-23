import 'package:dartz/dartz.dart';
import 'package:health_fit_tracker/src/core/error/failures.dart';
import 'package:health_fit_tracker/src/features/fit/domain/repositories/fit_repository.dart';

class GetHeartRateData {
  final FitRepository repository;

  GetHeartRateData(this.repository);

  Future<Either<Failure, int?>> call() async {
    try {
      final heartRate = await repository.getHeartRate();
      return Right(heartRate);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
