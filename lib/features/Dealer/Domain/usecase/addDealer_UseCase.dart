// ignore_for_file: camel_case_types, file_names

import 'package:pediaPOS/features/Dealer/Domain/repos/addDealerRepo.dart';

class addDealerUseCase {
  final addDealerRepository repository;

  addDealerUseCase(this.repository);

   execute(String username, String phone, String userAddress,
      String userTaxNumber, String userCommercial,context) {
    return repository.addCustomer(
        username: username,
        userphone: phone,
        useraddress: userAddress,
        userTaxNumber: userTaxNumber,
        userCommercial: userCommercial,
        context: context);
  }
}
