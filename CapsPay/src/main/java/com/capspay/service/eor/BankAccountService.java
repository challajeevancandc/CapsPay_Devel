package com.capspay.service.eor;

import java.util.List;

import com.capspay.dto.combo.BankAccountComboDto;
import com.capspay.dto.eor.BankAccountDto;

public interface BankAccountService {

	List<BankAccountDto> getBankAccountList(Long eorId) throws Exception;

	List<BankAccountComboDto> getBankAccountComboListAP(Long eorId, String bankNumber) throws Exception;
}
