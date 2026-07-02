import 'package:dartz/dartz.dart';
import 'package:geo_sync_todo/core/errors/failures.dart';

abstract class UseCase<T, Params> {
  Future<Either<Failure, T>> call(Params params);
}

class NoParams {}
