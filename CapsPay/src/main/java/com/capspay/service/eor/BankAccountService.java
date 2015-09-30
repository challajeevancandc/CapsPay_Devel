package com.capspay.service.eor;

import java.util.List;
import com.capspay.dto.eor.BankAccountDto;

public interface BankAccountService {

	List<BankAccountDto> getBankAccountList(Long eorId);

}
