package com.capspay.dao.eor;

import java.util.List;

import com.capspay.dto.combo.BankAccountComboDto;
import com.capspay.dto.eor.BankAccountDto;

public interface BankAccountDao {
	
	List<BankAccountDto> getBankAccountList(Long eorId);
	
	List<BankAccountComboDto> getBankAccountComboListAP(Long eorId, String bankNumber);
}
