package com.capspay.dao.gtn.impl;

import java.text.ParseException;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Date;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import com.capspay.model.batch.PaySheet;
import com.capspay.model.gtn.Payment;
import com.capspay.utils.CommonUtil;
import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.common.CommonDao;
import com.capspay.dao.timecard.HourTimecardDao;
import com.capspay.dao.gtn.CheckPrintDao;
import com.capspay.dto.eor.PaySheetDto;
import com.capspay.dto.gtn.BankCheckNumberDto;
import com.capspay.dto.gtn.GtnCheckPrintingDto;
import com.capspay.dto.projects.ReportGroupAutomationDetailDto;
import com.capspay.model.gtn.BankCheckNumberAudit;
import com.capspay.model.gtn.InvoiceGroup;
import com.capspay.model.gtn.PrinterAudit;
import com.capspay.utils.DateUtil;

@Repository
public class CheckPrintDaoImpl implements CheckPrintDao {

	private static final Logger logger = LoggerFactory.getLogger(CheckPrintDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;

	@Autowired
	private SqlSessionTemplate sessionTemplate;
	
	@Autowired
	CommonDao commonDao;

	@Autowired
	HourTimecardDao hourTimecardDao;

	@Override
	public int lockCheckNumberForBank(BankCheckNumberDto bankCheckNumberDto) {
		logger.info("CheckPrintDaoImpl -> lockCheckNumberForBank");
		return sessionTemplate.update("checkPrintSqlMap.lockCheckNumberForBank", bankCheckNumberDto);
	}

	@Override
	public BankCheckNumberDto getNextBankCheckNumber(BankCheckNumberDto checkNumberDto) {
		logger.info("CheckPrintDaoImpl -> getNextBankCheckNumber");
		return sessionTemplate.selectOne("checkPrintSqlMap.getNextBankCheckNumber", checkNumberDto);
	}

	@Override
	public int unLockBankCheckNumber(BankCheckNumberDto checkNumberDto) throws Exception {
		logger.info("CheckPrintDaoImpl -> unLockBankCheckNumber");
		return sessionTemplate.update("checkPrintSqlMap.unLockBankCheckNumber", checkNumberDto);
	}

	@Override
	public BankCheckNumberDto countChecks(BankCheckNumberDto checkNumberDto) {
		logger.info("CheckPrintDaoImpl -> countChecks");
		return sessionTemplate.selectOne("checkPrintSqlMap.countChecks", checkNumberDto);
	}

	@Override
	public int updateBankNextCheckNumber(BankCheckNumberDto checkNumberDto) {
		//logger.info("CheckPrintDaoImpl -> updateBankNextCheckNumber");
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		commonDao.saveAPILog(methodName, "GTN", "updateBankNextCheckNumber"+checkNumberDto,null);
		try {
			return sessionTemplate.update("checkPrintSqlMap.updateBankNextCheckNumber", checkNumberDto);
		}catch(Exception e) {
			commonDao.saveAPILog(methodName, "GTN", "Exception Message : "+e.getStackTrace()[1].getClassName()+" and Method :"+e.getStackTrace()[1].getMethodName()+":"+e.getMessage(), null);
			throw e;
		}
	}

	@Override
	public int testCheckNumbersAssigned(BankCheckNumberDto checkNumberDto) {
		logger.info("CheckPrintDaoImpl -> testCheckNumbersAssigned");
		return sessionTemplate.selectOne("checkPrintSqlMap.testCheckNumbersAssigned", checkNumberDto);
	}

	@Override
	public int applyCheckNumbersToPaySheet(BankCheckNumberDto checkNumberDto) {
		logger.info("CheckPrintDaoImpl -> applyCheckNumbersToPaySheet");
		return sessionTemplate.update("checkPrintSqlMap.applyCheckNumbersToPaySheet", checkNumberDto);
	}

	@Override
	public String checkMissingPaySheetCheckNumbers(BankCheckNumberDto checkNumberDto) throws Exception {
		logger.info("CheckPrintDaoImpl -> checkMissingPaySheetCheckNumbers");
		return sessionTemplate.selectOne("checkPrintSqlMap.checkMissingPaySheetCheckNumbers", checkNumberDto);
	}

	@Override
	public String checkMissingPayments(BankCheckNumberDto checkNumberDto) throws Exception {
		logger.info("CheckPrintDaoImpl -> checkMissingPayments");
		return sessionTemplate.selectOne("checkPrintSqlMap.checkMissingPayments", checkNumberDto);
	}

	@Override
	public int applyCheckNumbersToPayments(BankCheckNumberDto checkNumberDto) {
		logger.info("CheckPrintDaoImpl -> applyCheckNumbersToPayments");
		return sessionTemplate.update("checkPrintSqlMap.applyCheckNumbersToPayments", checkNumberDto);
	}

	@Override
	public void applyMemoLinesToChecks(BankCheckNumberDto checkNumberDto) throws Exception {
		logger.info("CheckPrintDaoImpl -> applyMemoLinesToChecks");
		sessionTemplate.update("checkPrintSqlMap.applyMemoLinesToChecks", checkNumberDto);
	}

	@Override
	public int updateInvoiceGroupBank(BankCheckNumberDto checkNumberDto) {
		logger.info("CheckPrintDaoImpl -> updateInvoiceGroupBank");
		return sessionTemplate.update("checkPrintSqlMap.updateInvoiceGroupBank", checkNumberDto);
	}

	@Override
	public void createCheckNumberAudit(BankCheckNumberAudit checkNumberAudit) throws Exception {
		logger.info("CheckPrintDaoImpl -> createCheckNumberAudit");
		entityManager.persist(checkNumberAudit);
		entityManager.flush();
	}

	@Override
	public void insertPrinterAudit(PrinterAudit printerAudit) {
		logger.info("CheckPrintDaoImpl -> insertPrinterAudit");
		entityManager.persist(printerAudit);
		entityManager.flush();
	}
	
	@Override
	public GtnCheckPrintingDto getInvoiceGroupDetailsById(Long invoiceGroupId) {
		logger.info("CheckPrintDaoImpl -> getInvoiceGroupDetailsById");
		return sessionTemplate.selectOne("checkPrintSqlMap.getInvoiceGroupDetailsById", invoiceGroupId);
	}
	
	@Override
	public void updateInvoiceGroupsForCheck(List<GtnCheckPrintingDto> checkPrintingDtos) throws Exception {
		logger.info("CheckPrintDaoImpl -> updateInvoiceGroup");
		sessionTemplate.update("checkPrintSqlMap.updateInvoiceGroupsForCheck", checkPrintingDtos);
	}
	
	@Override
	public void updateChecksPrintedDate(List<Long> invoiceGroupIds) {
		logger.info("CheckPrintDaoImpl -> updateInvoiceGroup" + " Invoice Group Ids " + invoiceGroupIds);
		sessionTemplate.update("checkPrintSqlMap.updateChecksPrintedDate", invoiceGroupIds);
	}
	
	@Override
	public PaySheetDto getDuplicateCheckNumbersData(Long invoiceGroupId) {
		logger.info("CheckPrintDaoImpl -> getDuplicateCheckNumbersData");
		return sessionTemplate.selectOne("checkPrintSqlMap.getDuplicateCheckNumbersData", invoiceGroupId);		
	}
	
	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW)
	public void revertCheckNumbersAssignment(Long invoiceGroupId, int userId) {
		logger.info("CheckPrintDaoImpl -> revertCheckNumbersAssignment");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("invoiceGroupId", invoiceGroupId);
		params.put("userId", userId);
		sessionTemplate.update("checkPrintSqlMap.revertCheckNumbersAssignment", params);
	}

	@Override
	public void updatePayDateInPaySheet(List<GtnCheckPrintingDto> checkPrintingDtos) throws Exception {
		logger.info("CheckPrintDaoImpl -> updatePayDateInPaySheet");
		sessionTemplate.update("checkPrintSqlMap.updatePayDateInPaySheet", checkPrintingDtos);
	}

	@Override
	public void updateInvoiceGroupsForCheckAndPayDateInPaysheet(List<GtnCheckPrintingDto> checkPrintingDtos)
			throws Exception {
		logger.info("CheckPrintDaoImpl -> updateInvoiceGroupsForCheckAndPayDateInPaysheet");
		sessionTemplate.update("checkPrintSqlMap.updateInvoiceGroupsForCheckAndPayDateInPaysheet", checkPrintingDtos);
		
	}

	@Override
	public List<ReportGroupAutomationDetailDto> getReportGroupDetailsByInvGrp(long invoiceGroupId) throws Exception {
		logger.info("CheckPrintDaoImpl -> getReportGroupDetailsByInvGrp" + " Invoice Group Id " +invoiceGroupId);
		return sessionTemplate.selectList("checkPrintSqlMap.getReportGroupDetailsByInvGrp", invoiceGroupId);		
	}
	
	@Override
	public void updateFlagForAutoChecksPrint(Long invoiceGroupId, Integer status) {
		InvoiceGroup invcGrp=commonDao.getEntityById(InvoiceGroup.class, invoiceGroupId);		
		invcGrp.setIsReadyToPrint(status);
		invcGrp.setUpdatedOn(DateUtil.getFullDate());
		entityManager.merge(invcGrp);
	}
	
	@Override
	public String getLockNotificationEmail(int bankId) {
		logger.info("CheckPrintDaoImpl -> getLockNotificationEmail");
		return sessionTemplate.selectOne("checkPrintSqlMap.getLockNotificationEmail", bankId);
	}

	@Override
	public Integer isBankMappingValid(Long invoiceGroupId) {
		
		return  sessionTemplate.selectOne("checkPrintSqlMap.isBankMappingValid", invoiceGroupId);
	}
	
	@Override
	public void updatingReportIdAndReportGroupId(Long invoiceGroupId, Long reportId, Long reportGroupId, Integer updateUser) throws Exception {
		//Get PaysheetId By InvoiceGroupId
		try{
			List<Long> paySheetIds = sessionTemplate.selectList("checkPrintSqlMap.getPaysheetIdByInvoiceGroupId", invoiceGroupId);
			if(paySheetIds != null && paySheetIds.size() > 0) {
				for ( Long paySheetId : paySheetIds) {
					PaySheet paySheet = commonDao.getEntityById(PaySheet.class, paySheetId);
					paySheet.setReportId(Math.toIntExact(reportId));
					paySheet.setReportGroupId(Math.toIntExact(reportGroupId));
					paySheet.setUpdateUser(CommonUtil.nullCheck(updateUser) == 0 ? paySheet.getUpdateUser() : updateUser);
					paySheet.setUpdateDatetime(new Date());
					hourTimecardDao.saveNetAmount(paySheet);
				}
			}
		} catch (Exception e) {
			throw e;
		}
	}

	@Override
	public void vacationAccrualCalculation(Long invoiceGroupId, Integer updateBy) {
		logger.info("CheckPrintDaoImpl -> vacationAccrualCalculation");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("invoiceGroupId", invoiceGroupId);
		params.put("updatedBy", updateBy);
		sessionTemplate.update("checkPrintSqlMap.vacationAccrualCalculation", params);
	}
	
	@Override
	public void getCheckPrintDate(Long invoiceGroupId) throws ParseException {
		logger.info("CheckPrintDaoImpl -> getCheckPrintDate");
		List<Map<String, Object>>  pyList=sessionTemplate.selectList("checkPrintSqlMap.getClearedDateForAdjustmentNetZeroBatches", invoiceGroupId);
		for(Map<String,Object> mp:pyList){
			Payment py=commonDao.getEntityById(Payment.class, Long.parseLong(mp.get("paymentId").toString()));
			DateUtil dateUtil = new DateUtil();
			py.setClearedDateTime(dateUtil.parseDate(mp.get("checkPrintedOn").toString()));
			py.setPaymentStatus("C");
			entityManager.merge(py);
		}
		}
}
