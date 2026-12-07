abstract class FatherState {}

class InitState extends FatherState {}

class CreateTablesInDataBaseState extends FatherState {}

class InsertTransactionInDataBaseState extends FatherState {}
class InsertExpenseCategoryInDataBaseState extends FatherState {}
class InsertIncomeCategoryInDataBaseState extends FatherState {}
class InsertPlanInDataBase extends FatherState {}

class DeleteTransactionFromDataBaseState extends FatherState {}
class DeletePlanFromDataBaseState extends FatherState {}

class GetAllTransactionsFromDataBaseState extends FatherState {}
class GetAllExpenseCategoryFromDataBaseState extends FatherState {}
class GetAllIncomeCategoryFromDataBaseState extends FatherState {}

class SavingTransactionState extends FatherState {}

class AddPlan extends FatherState {}
class DeletePlan extends FatherState {}