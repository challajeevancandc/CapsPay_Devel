package com.capspay.dao.eor;

import java.util.List;

import com.capspay.dto.combo.BankAccountComboDto;
import com.capspay.dto.eor.BankAccountDto;

public interface BankAccountDao {
	
	List<BankAccountDto> getBankAccountList(Integer eorId);
	
	List<BankAccountComboDto> getBankAccountComboListAP(Integer eorId, String bankNumber);
	
	List<BankAccountComboDto> getBankAccountComboList(Integer eorId, String bankNumber);
}
