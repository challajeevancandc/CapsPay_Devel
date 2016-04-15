package com.capspay.dao.gtn;

import com.capspay.dto.gtn.BankCheckNumberDto;

public interface CheckPrintDao {
	public int lockCheckNumberForBank(BankCheckNumberDto bankCheckNumber);

	public BankCheckNumberDto getNextBankCheckNumber(BankCheckNumberDto checkNumber);

	public int unLockBankCheckNumber(BankCheckNumberDto checkNumber);

	public BankCheckNumberDto countChecks(BankCheckNumberDto checkNumber);

	public int updateBankNextCheckNumber(BankCheckNumberDto checkNumber);
}
