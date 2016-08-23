package com.capspay.dao.gtn;

import com.capspay.dto.gtn.BankCheckNumberDto;
import com.capspay.model.gtn.BankCheckNumber;
import com.capspay.model.gtn.PrinterAudit;

public interface CheckPrintDao {
	public int lockCheckNumberForBank(BankCheckNumberDto bankCheckNumberDto);

	public BankCheckNumberDto getNextBankCheckNumber(BankCheckNumberDto checkNumberDto);

	public int unLockBankCheckNumber(BankCheckNumberDto checkNumberDto) throws Exception;

	public BankCheckNumberDto countChecks(BankCheckNumberDto checkNumberDto);

	public int updateBankNextCheckNumber(BankCheckNumberDto checkNumberDto);

	public int testCheckNumbersAssigned(BankCheckNumberDto checkNumberDto);

	public int applyCheckNumbersToPaySheet(BankCheckNumberDto checkNumberDto);

	public String checkMissingPaySheetCheckNumbers(BankCheckNumberDto checkNumberDto) throws Exception;

	public String checkMissingPayments(BankCheckNumberDto checkNumberDto) throws Exception;

	public int applyCheckNumbersToPayments(BankCheckNumberDto checkNumberDto);

	public void applyMemoLinesToChecks(BankCheckNumberDto checkNumberDto) throws Exception;

	public int updateInvoiceGroupBank(BankCheckNumberDto checkNumberDto);

	public void createCheckNumberAudit(BankCheckNumber checkNumber) throws Exception;

	public void insertPrinterAudit(PrinterAudit printerAudit);

}
