package com.capspay.service.eor;

import java.util.List;

import com.capspay.dto.combo.BankAccountComboDto;
import com.capspay.dto.eor.BankAccountDto;

public interface BankAccountService {

	List<BankAccountDto> getBankAccountList(Integer eorId) throws Exception;

	List<BankAccountComboDto> getBankAccountComboListAP(Integer eorId, String bankNumber) throws Exception;
	
	List<BankAccountComboDto> getBankAccountComboList(Integer eorId, String bankNumber) throws Exception;
}
