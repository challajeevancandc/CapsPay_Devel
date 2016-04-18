package com.capspay.dao.gtn;

import com.capspay.dto.gtn.BankCheckNumberDto;

public interface CheckPrintDao {
	public int lockCheckNumberForBank(BankCheckNumberDto bankCheckNumber);

	public BankCheckNumberDto getNextBankCheckNumber(BankCheckNumberDto checkNumber);

	public int unLockBankCheckNumber(BankCheckNumberDto checkNumber);

	public BankCheckNumberDto countChecks(BankCheckNumberDto checkNumber);

	public int updateBankNextCheckNumber(BankCheckNumberDto checkNumber);

	public int testCheckNumbersAssigned(BankCheckNumberDto checkNumber);

	public int applyCheckNumbersToPaySheet(BankCheckNumberDto checkNumber);

	public String checkMissingPaySheetCheckNumbers(BankCheckNumberDto checkNumber);

	public String checkMissingPayments(BankCheckNumberDto checkNumber);

	public int applyCheckNumbersToPayments(BankCheckNumberDto checkNumber);

	public void applyMemoLinesToChecks(BankCheckNumberDto checkNumber);

	public int updateInvoiceGroupBank(BankCheckNumberDto checkNumber);

	public void createCheckNumberAudit(BankCheckNumberDto checkNumber);

}
