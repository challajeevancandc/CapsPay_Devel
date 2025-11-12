package com.capspay.dao.gtn;

import java.util.List;

import com.capspay.dto.eor.PaySheetDto;
import com.capspay.dto.gtn.BankCheckNumberDto;
import com.capspay.dto.gtn.GtnCheckPrintingDto;
import com.capspay.dto.projects.ReportGroupAutomationDetailDto;
import com.capspay.model.gtn.BankCheckNumberAudit;
import com.capspay.model.gtn.PrinterAudit;

public interface CheckPrintDao {
	
	int lockCheckNumberForBank(BankCheckNumberDto bankCheckNumberDto);

	BankCheckNumberDto getNextBankCheckNumber(BankCheckNumberDto checkNumberDto);

	int unLockBankCheckNumber(BankCheckNumberDto checkNumberDto) throws Exception;

	BankCheckNumberDto countChecks(BankCheckNumberDto checkNumberDto);

	int updateBankNextCheckNumber(BankCheckNumberDto checkNumberDto);

	int testCheckNumbersAssigned(BankCheckNumberDto checkNumberDto);

	int applyCheckNumbersToPaySheet(BankCheckNumberDto checkNumberDto);

	String checkMissingPaySheetCheckNumbers(BankCheckNumberDto checkNumberDto) throws Exception;

	String checkMissingPayments(BankCheckNumberDto checkNumberDto) throws Exception;

	int applyCheckNumbersToPayments(BankCheckNumberDto checkNumberDto);

	void applyMemoLinesToChecks(BankCheckNumberDto checkNumberDto) throws Exception;

	int updateInvoiceGroupBank(BankCheckNumberDto checkNumberDto);

	void createCheckNumberAudit(BankCheckNumberAudit checkNumberAudit) throws Exception;

	void insertPrinterAudit(PrinterAudit printerAudit);

	GtnCheckPrintingDto getInvoiceGroupDetailsById(Long invoiceGroupId);

	void updateInvoiceGroupsForCheck(List<GtnCheckPrintingDto> checkPrintingDtos) throws Exception;
	
	void updateChecksPrintedDate(List<Long> invoiceGroupIds);
	
	PaySheetDto getDuplicateCheckNumbersData(Long invoiceGroupId);
	
	void revertCheckNumbersAssignment(Long invoiceGroupId, int userId);
	
	void updatePayDateInPaySheet(List<GtnCheckPrintingDto> checkPrintingDtos) throws Exception;

	/*void updateInvoiceGroupsForCheckAndPayDateInPaysheet(List<GtnCheckPrintingDto> checkPrintingDtos)throws Exception;*/

	void updateInvoiceGroupForCheckPrint(GtnCheckPrintingDto dto) throws Exception;
	void updatePaySheetForCheckPrint(GtnCheckPrintingDto dto) throws Exception;

	List<ReportGroupAutomationDetailDto> getReportGroupDetailsByInvGrp(long invoiceGroupId)throws Exception;
	
	void updateFlagForAutoChecksPrint(Long invoiceGroupId, Integer status);
	
	String getLockNotificationEmail(int bankId);
	
	Integer isBankMappingValid(Long invoiceGroupId);
	
	void updatingReportIdAndReportGroupId(Long invoiceGroupId, Long reportId, Long reportGroupId);

	void vacationAccrualCalculation(Long invoiceGroupId, Integer updateBy);


	List<String> gtnCheckNetCalcError(Long invoiceGroupId, Long eorId);


}
