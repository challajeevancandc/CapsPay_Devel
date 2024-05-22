package com.capspay.service.gtn.impl;

import static com.capspay.utils.ApplicationConstants.EMPTY_STRING;

import java.io.File;
import java.io.FileInputStream;
import java.io.FileNotFoundException;
import java.io.InputStream;
import java.math.BigDecimal;
import java.math.RoundingMode;
import java.sql.Connection;
import java.text.NumberFormat;
import java.util.ArrayList;
import java.util.Date;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.ResourceBundle;
import java.util.UUID;

import javax.naming.Context;
import javax.naming.InitialContext;
import javax.sql.DataSource;

import com.capspay.model.gtn.Payment;
import org.apache.commons.io.FileUtils;
import org.apache.commons.io.IOUtils;
import org.apache.commons.lang.StringUtils;
import org.apache.ibatis.reflection.invoker.SetFieldInvoker;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.context.annotation.PropertySource;
import org.springframework.core.env.Environment;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.gtn.CheckPrintDao;
import com.capspay.dto.eor.PaySheetDto;
import com.capspay.dto.eor.PreInvoiceAuditDto;
import com.capspay.dto.gtn.BankCheckNumberDto;
import com.capspay.dto.gtn.GtnCheckPrintingDto;
import com.capspay.dto.gtn.PrintJobDto;
import com.capspay.dto.projects.ReportGroupAutomationDetailDto;
import com.capspay.model.gtn.PrinterAudit;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.gtn.GtnCalculationService;
import com.capspay.service.gtn.GtnCheckPrintService;
import com.capspay.service.gtn.GtnService;
import com.capspay.service.printer.PrinterService;
import com.capspay.service.reports.SubmitReportService;
import com.capspay.utils.ApplicationConstants;
import com.capspay.utils.DateUtil;
import com.capspay.utils.EmailService;
import com.capspay.utils.GtnConstants;
import com.capspay.utils.PrintStatus;
import com.capspay.utils.PrintType;
import com.capspay.utils.ProcessTypeEnum;
import com.capspay.utils.reports.InvalidPrinterException;
import com.capspay.utils.reports.ReportUtil;

import net.sf.jasperreports.engine.JRParameter;
import net.sf.jasperreports.engine.JasperExportManager;
import net.sf.jasperreports.engine.JasperFillManager;
import net.sf.jasperreports.engine.JasperReport;
import net.sf.jasperreports.engine.util.JRLoader;
import com.capspay.dao.common.CommonDao;

@Service(value = "gtnCheckPrintService")
@PropertySource("file:///var/capspay/login.properties")
@Transactional
public class GtnCheckPrintServiceImpl extends ConcurrencyControllServiceUtility implements GtnCheckPrintService {

	private static final Logger logger = LoggerFactory.getLogger(GtnCheckPrintServiceImpl.class);

	@Autowired
	Environment environment;

	@Autowired
	CheckPrintDao checkPrintDao;

	@Autowired
	GtnCalculationService gtnCalculationService;
	
	@Autowired
	GtnService gtnService;
	
	@Autowired PrinterService printerService;
	
	@Autowired
	SubmitReportService submitReportService;
	
	@Autowired
	EmailService emailService;
		
	@Autowired
	CommonDao commonDao;

	@Override
	@Transactional(propagation = Propagation.REQUIRED, timeout = 1200)
	public List<PrintJobDto> printChecks(List<PrintJobDto> jobs) throws Exception {
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		commonDao.saveAPILog(methodName, "printChecks", "Started", null);
		//logger.info("GtnCheckPrintServiceImpl: printChecks - Started");
		Map<Long, GtnCheckPrintingDto>  checkPrintingMaps = new HashMap<Long, GtnCheckPrintingDto>();
		List<GtnCheckPrintingDto> checkPrintingDtos = new ArrayList<GtnCheckPrintingDto>();
		
		List<PrintJobDto> processedJobs = new ArrayList<PrintJobDto>();
		List<ReportGroupAutomationDetailDto> checkReports = new ArrayList<ReportGroupAutomationDetailDto>();
		boolean isReprintChecks = false;
		BankCheckNumberDto checkNumberDto = new BankCheckNumberDto();
		BigDecimal totalNetAmount = BigDecimal.ZERO;
		totalNetAmount.setScale(2, RoundingMode.HALF_UP);
		
		for (PrintJobDto job : jobs) {
			if (job.getPrintType().equals(PrintType.CHECK)) {
				long invoiceGroupId = job.getInvoiceGroupId();
					List<ReportGroupAutomationDetailDto> automatedReports = gtnCalculationService.getReportGroupDetailsByInvGrp(invoiceGroupId);
					if(!automatedReports.isEmpty()) {
						if (StringUtils.isNotBlank(automatedReports.get(0).getStatus()) && (/* automatedReports.get(0).getStatus().equals(GtnConstants.RUNNING)  ||*/ automatedReports.get(0).getStatus().equals(GtnConstants.ERRORED))) { 
							String errorMessage = "Invoice Group is " + automatedReports.get(0).getStatus() + " and Checks can not be printed at this time.";
							job.setErrorMessage(errorMessage); logger.error(errorMessage+job.getInvoiceGroupId());
							processedJobs.add(job); 
							continue; 
						}
					}else {
						String errorMessage = "ERROR: Print Checks on Invoice Group " + invoiceGroupId + " has failed.  No Report Group found!";
						job.setErrorMessage(errorMessage); logger.error(errorMessage+"-"+job.getInvoiceGroupId());
						processedJobs.add(job); 
						continue; 
					}
					checkReports = new ArrayList<ReportGroupAutomationDetailDto>();
					for (ReportGroupAutomationDetailDto report : automatedReports) {
						if (report.getIsCheck() == 1) {
							checkReports.add(report);
						}
					}
					
					// check whether project is configured with check report
					if (checkReports.isEmpty()) {
						String errorMessage = "ERROR: No Checks have been configured for the Invoice Group: " + invoiceGroupId;
						job.setErrorMessage(errorMessage);
						processedJobs.add(job);
						logger.error(errorMessage+"-"+job.getInvoiceGroupId());
						continue;
					}
				
				if (job.getIsReprintChecks() == 0 && DateUtil.parseDate(job.getPayDate()).before(DateUtil.getFullDate())) { //paydate changes
					job.setPayDate(DateUtil.getCurrentDate());
				}
				GtnCheckPrintingDto checkPrintingDto = new GtnCheckPrintingDto();
				checkPrintingDto.setPayDate(job.getPayDate());
				job.setReports(checkReports);
				checkPrintingDto.setInvoiceGroupId(job.getInvoiceGroupId());
				checkPrintingDto.setClientId(job.getClientId());
				checkPrintingDto.setProjectId(job.getProjectId());
				checkPrintingDto.setStatus(GtnConstants.RUNNING);
				checkPrintingDto.setBankId(job.getBankId());
				checkPrintingDto.setUpdateUser(job.getUserId());
				checkPrintingDto.setIsReprintCheck(job.getIsReprintChecks());
				try {		
					checkPrintingDtos.add(checkPrintingDto);
					checkPrintingMaps.put(checkPrintingDto.getInvoiceGroupId(), checkPrintingDto);
				} catch (Exception e) {
					logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage()+"-"+job.getInvoiceGroupId());
					String errorMessage = "InvoiceGroupStatus could not be updated to 'Running'. Please refresh your list and resubmit.";
					job.setErrorMessage(errorMessage);
					processedJobs.add(job);
					continue;
				}
				if (job.getIsReprintChecks() == 1) {
					isReprintChecks = true;
				}
			}
		}
		
		// remove already processed job
		jobs.removeAll(processedJobs);
		if(jobs.size() == 0) {
			for(PrintJobDto job : processedJobs) {
				if(job.getErrorMessage().length()>0) {
					gtnCalculationService.saveInvoiceMessage(job.getInvoiceGroupId(), "GTN-CHECK", ApplicationConstants.ERROR, job.getUserId(), job.getErrorMessage());
					gtnCalculationService.updateInvoiceGroupStatus(job.getInvoiceGroupId(), GtnConstants.ERRORED);
				}
			}
			return processedJobs;
		}
		
		// update invoice group status and pay sheet pay date
		gtnCalculationService.updateInvoiceGroupsForCheckAndPayDateInPaysheet(checkPrintingDtos);
		
		if (!isReprintChecks) {
			try {
				// get check number sequences
				PreInvoiceAuditDto invGrpDetails = gtnService.getInvoiceGroupDetails(jobs.get(0).getInvoiceGroupId());
				gtnService.saveInvoiceLog(jobs.get(0).getInvoiceGroupId(), jobs.get(0).getUserId(), "LockBankCheck", invGrpDetails);
				checkNumberDto = gtnService.lockBankCheckNumber(jobs.get(0));
				if (!checkNumberDto.isOk()) {
					logger.error(checkNumberDto.getErrorMessage()+"-"+invGrpDetails.getInvoiceGroupId());
					jobs.get(0).setErrorMessage(checkNumberDto.getErrorMessage());
					updateInvoiceGroupStatus(checkPrintingDtos, GtnConstants.PROCESSED);
					// update invoice group status 
					gtnCalculationService.updateInvoiceGroupsForCheck(checkPrintingDtos);
					processedJobs.add(jobs.get(0));
					// gtnService.unLockBankCheckNumber(checkNumberDto);
					return processedJobs;
				} else {
					checkNumberDto = getNextBankCheckNumber(checkNumberDto);
					if (checkNumberDto.getErrorMessage() != null) {
						jobs.get(0).setErrorMessage(checkNumberDto.getErrorMessage());
						updateInvoiceGroupStatus(checkPrintingDtos, GtnConstants.PROCESSED);
						// update invoice group status 
						gtnCalculationService.updateInvoiceGroupsForCheck(checkPrintingDtos);
						processedJobs.add(jobs.get(0));
						gtnService.unLockBankCheckNumber(checkNumberDto);
						return processedJobs;
					}
				}
				
				// Assign check numbers 
				for (PrintJobDto job : jobs) {
					try {
						checkNumberDto.setInvoiceGroupId(job.getInvoiceGroupId());
						if (countChecks(checkNumberDto)) {
							job.setCountOfChecks(checkNumberDto.getChecksCount());
							job.setFirstCheckNumber(checkNumberDto.getNextCheckNumber());
							checkNumberDto.setNextCheckNumber(checkNumberDto.getNextCheckNumber() + checkNumberDto.getChecksCount());
							job.setLastCheckNumber(checkNumberDto.getNextCheckNumber() - 1);
							job.setSumNetAmount(checkNumberDto.getSumNetAmount());
							totalNetAmount = totalNetAmount.add(new BigDecimal(checkNumberDto.getSumNetAmount()));
						} else {
							job.setErrorMessage(checkNumberDto.getErrorMessage());
							logger.error("Error for Invoice Group " + job.getInvoiceGroupId() + ". " + checkNumberDto.getErrorMessage());
							gtnCalculationService.saveInvoiceMessage(job.getInvoiceGroupId(), "GTN-CHECK", ApplicationConstants.ERROR, job.getUserId(), checkNumberDto.getErrorMessage());
							gtnCalculationService.updateInvoiceGroupStatus(job.getInvoiceGroupId(), GtnConstants.ERRORED);
							job.setInvoiceGroupStatus(GtnConstants.ERRORED);
						}
					} catch (Exception e) {
						logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
						logger.error(e.getLocalizedMessage()+"-"+job.getInvoiceGroupId());
					
						job.setErrorMessage("Error: " + e.getLocalizedMessage());
						gtnCalculationService.saveInvoiceMessage(job.getInvoiceGroupId(), "GTN-CHECK", ApplicationConstants.ERROR, job.getUserId(), job.getErrorMessage());
						gtnCalculationService.updateInvoiceGroupStatus(job.getInvoiceGroupId(), GtnConstants.ERRORED);
						job.setInvoiceGroupStatus(GtnConstants.ERRORED);
						processedJobs.add(job);
					}
				}
				
				
				
				// remove all errored/processed jobs
				jobs.removeAll(processedJobs);
				if(jobs.size() == 0) {
					return processedJobs;
				}
				gtnService.saveInvoiceLog(jobs.get(0).getInvoiceGroupId(), jobs.get(0).getUserId(), "UnlockBankCheck", invGrpDetails);
				if (gtnService.updateBankNextCheckNumber(checkNumberDto) != 1) {
					String errorMessage = "Cannot update the Next Check number for the Bank";
					jobs.get(0).setErrorMessage(errorMessage);
					logger.error(errorMessage+"-"+invGrpDetails.getInvoiceGroupId());
					gtnCalculationService.updateInvoiceGroupStatuses(getInvoiceGroupList(jobs, GtnConstants.PROCESSED));
					processedJobs.add(jobs.get(0));
					gtnService.unLockBankCheckNumber(checkNumberDto);
					return processedJobs;
				}
			} catch (Exception e) {
				logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
				logger.error(e.getLocalizedMessage());
				jobs.get(0).setErrorMessage("Error: " + e.getLocalizedMessage());
				gtnCalculationService.updateInvoiceGroupStatuses(getInvoiceGroupList(jobs, GtnConstants.PROCESSED));
				processedJobs.add(jobs.get(0));
				return processedJobs;
			} 
		}
		
		// verify and print check
		for (PrintJobDto job : jobs) {
			try {
				commonDao.saveAPILog(methodName, "printChecks", "PrintCheckJob "+job.getInvoiceGroupId(),String.valueOf(job.getUserId()));
				job.setTotalNetAmount(NumberFormat.getCurrencyInstance().format(totalNetAmount));
				// print check job initiation, printCheckReport 
					printCheckJob(job, checkNumberDto);
					processedJobs.add(job);

				
				if (StringUtils.isNotBlank(job.getErrorMessage())) {
					gtnCalculationService.saveInvoiceMessage(job.getInvoiceGroupId(), "GTN-CHECK", ApplicationConstants.ERROR, job.getUserId(), job.getErrorMessage());
				} else {
					if(job.getIsReprintChecks() != 1) {
						commonDao.saveAPILog(methodName, "printChecks", "UpdateDDEffectiveDateInInvoiceGroup "+job.getInvoiceGroupId(),String.valueOf(job.getUserId()));
						submitReportService.updateDDEffectiveDateInInvoiceGroup(job.getInvoiceGroupId());
					}
				}
			} catch (Exception e) {
				logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
				logger.error(e.getLocalizedMessage()+"-"+job.getInvoiceGroupId());
				job.setErrorMessage(e.getLocalizedMessage());
				if(!job.getErrorMessage().contains("Duplicate Check Number")) { 
				gtnCalculationService.updateInvoiceGroupStatus(job.getInvoiceGroupId(), GtnConstants.ERRORED);
				}
				processedJobs.add(job);
				if(job.getIsAutoMode() != null && job.getIsAutoMode().equalsIgnoreCase("Y") && e.getMessage() != null && !e.getMessage().isEmpty()) {
					String toAddresses = environment.getProperty("CAPSPAY_DEV_EMAIL");
					String ccAddresses = EMPTY_STRING;
					StringBuilder message = new StringBuilder();
					long invoiceGroupId = job.getInvoiceGroupId();
					ResourceBundle resource = ResourceBundle.getBundle("buildInfo");
					String serverEnvironment = resource.getString("serverEnvironment");
					String environmentName = "";
					if (!"PROD".equals(serverEnvironment)) {
						environmentName = " in "+serverEnvironment;
					}
					String subject = "Invoice Group Id " + invoiceGroupId + " Errored "+environmentName;
					message.append("Hi,\n\nInvoice Group Id " ).append( invoiceGroupId ) .append(" is Errored in Checks Print Process \n" );
					message.append(e.getMessage()).append(" \n");
					message.append("\n\nThanks\nCapsPay Team");
					emailService.sendEmail(toAddresses, ccAddresses, subject, message.toString());
				}
			}
			if(job.getIsAutoMode()!= null && job.getIsAutoMode().equalsIgnoreCase("Y") && job.getInvoiceGroupStatus() != null && job.getInvoiceGroupStatus().equals(GtnConstants.ERRORED)) {
				StringBuilder message = new StringBuilder();
				String subject = EMPTY_STRING;
				String toAddresses = EMPTY_STRING;
				String ccAddresses = EMPTY_STRING;
				long invoiceGroupId = job.getInvoiceGroupId();
				ResourceBundle resource = ResourceBundle.getBundle("buildInfo");
				String serverEnvironment = resource.getString("serverEnvironment");
				String environmentName = "";
				if (!"PROD".equals(serverEnvironment)) {
					environmentName = " in "+serverEnvironment;
					toAddresses = environment.getProperty("NON_PROD_EMAILS");
				}
				else {
					toAddresses = environment.getProperty("AUTO_CHECKS_PRINT_EMAIL");
				}
				subject = "Invoice Group Id" + invoiceGroupId + " Errored "+environmentName;
				message.append("Hi,\n\nInvoice Group Id " ).append( invoiceGroupId ) .append(" is Errored in Checks Print Process" );
				message.append("\n\nThanks\nCapsPay Team");
				toAddresses=toAddresses.trim();
				if(!toAddresses.isEmpty())
				emailService.sendEmail(toAddresses, ccAddresses, subject, message.toString());
				}
		}
		//logger.info("printChecks - Completed");
		commonDao.saveAPILog(methodName, "printChecks", "Completed",null);
		return processedJobs;
	}

	public void printCheckJob(PrintJobDto job, BankCheckNumberDto checkNumberDto) throws Exception{
		logger.info("printCheckJob - Started"+"-"+job.getInvoiceGroupId());
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		String skipUpdatePaydate = environment.getProperty("SKIP_UPDATE_PAY_DATE");
		
		if (job.getIsReprintChecks() != 1 && (skipUpdatePaydate == null || !skipUpdatePaydate.equals("Y"))) {
			gtnCalculationService.updateInvoiceGroupPayDate(job.getInvoiceGroupId(), job.getPayDate(), job.getUserId());
		}
		
		Map<String, String> checkPrintParams = new HashMap<String, String>();
		checkPrintParams.put("peor", job.getEorId() + EMPTY_STRING);
		checkPrintParams.put("pUserId", job.getUserId() + EMPTY_STRING);
		checkPrintParams.put("pOrderBy", job.getCheckSortOrder());
		if (job.getIsReprintChecks() == 1) {
			checkPrintParams.put("pCheckNumber_from", job.getFirstCheckNumber() + EMPTY_STRING);
			checkPrintParams.put("pCheckNumber_to", job.getLastCheckNumber() + EMPTY_STRING);
		} else {
			checkPrintParams.put("pInvoiceGroup_to", job.getInvoiceGroupId() + EMPTY_STRING);
			checkPrintParams.put("pInvoiceGroup_from", job.getInvoiceGroupId() + EMPTY_STRING);
			checkPrintParams.put("pPrinter", job.getPrinter()!=null ? job.getPrinter().getPrinterName() : null);
			checkNumberDto.setInvoiceGroupId(job.getInvoiceGroupId());
			checkNumberDto.setFirstCheckNumber(job.getFirstCheckNumber());
			checkNumberDto.setNextCheckNumber(job.getFirstCheckNumber());
			checkNumberDto.setLastCheckNumber(job.getLastCheckNumber());
			checkNumberDto.setChecksCount(job.getCountOfChecks());
			checkNumberDto.setCheckSortOrder(job.getCheckSortOrder());
			
			String printerName = job.getPrinter()!=null ? job.getPrinter().getPrinterName() : null;
			commonDao.saveAPILog(methodName, "printCheckJob Invgrp:"+job.getInvoiceGroupId(),"Checks printing for Printer:|"+printerName+ "| and BankId:"+job.getBankId(),String.valueOf(job.getUserId()));
			// Assign check numbers to paysheets, ps_payments and pr_invoice_group
			checkNumberDto = gtnService.assignCheckNumbers(checkNumberDto);
			
			if (StringUtils.isNotBlank(checkNumberDto.getErrorMessage())) {
				commonDao.saveAPILog(methodName, "printCheckJob Invgrp:"+job.getInvoiceGroupId(),checkNumberDto.getErrorMessage()+"-"+job.getInvoiceGroupId(),String.valueOf(job.getUserId()));
				job.setErrorMessage(checkNumberDto.getErrorMessage());
				gtnCalculationService.updateInvoiceGroupStatus(job.getInvoiceGroupId(), GtnConstants.ERRORED);
				job.setInvoiceGroupStatus(GtnConstants.ERRORED);
				return;
			} 
		}
		
		PaySheetDto paySheetDto = new PaySheetDto();
		paySheetDto = checkPrintDao.getDuplicateCheckNumbersData(checkNumberDto.getInvoiceGroupId());
		if (paySheetDto != null) {
			job.setErrorMessage("Duplicate Check Number assigned for SSN #xxxxx" + paySheetDto.getSsn().substring(5,9)+ " Last Name "+paySheetDto.getLastName()+" First Name "+paySheetDto.getFirstName()+" in Invoice Group Id " + paySheetDto.getInvoiceGroupId()+ ". Please Print Checks again.");
			gtnCalculationService.updateInvoiceGroupStatus(job.getInvoiceGroupId(), GtnConstants.PROCESSED);
			checkPrintDao.revertCheckNumbersAssignment(checkNumberDto.getInvoiceGroupId(), checkNumberDto.getLockUser());
			throw new Exception(job.getErrorMessage());
		}
		if (job.getIsReprintChecks() != 1) {
			try {
				logger.info("VacationAccrualCalculation started");
				checkPrintDao.vacationAccrualCalculation(job.getInvoiceGroupId(), job.getUserId());
			} catch (Exception e) {
				logger.error("Exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method : " + e.getStackTrace()[1].getMethodName() + " : " + e.getMessage());
				commonDao.saveAPILog(methodName, "printCheckJob", "In VacationAccrualCalculation" + e.getMessage(), String.valueOf(job.getUserId()));
			}
			logger.info("VacationAccrualCalculation completed");
		}
		// update cleared date for adjustment net zero batches
		try {
			if ("Adjustment".equalsIgnoreCase(job.getBatchType())) {
				commonDao.saveAPILog(methodName, "printCheckJob Invgrp:"+job.getInvoiceGroupId(),"updating clearedDate Starts for batch type  "+job.getBatchType(),String.valueOf(job.getUserId()));
				commonDao.saveAPILog(methodName, "printCheckJob Invgrp:"+job.getInvoiceGroupId(),"before getCheckPrintDateForAdjustmentNetZeroBatches",String.valueOf(job.getUserId()));
					List<Map<String,Object>>	pyList=gtnService.getCheckPrintDateForAdjustmentNetZeroBatches(job.getInvoiceGroupId());
				commonDao.saveAPILog(methodName, "printCheckJob Invgrp:"+job.getInvoiceGroupId(),"after getCheckPrintDateForAdjustmentNetZeroBatches : size of netzero payments :"+pyList.size(),String.valueOf(job.getUserId()));
					for(Map<String,Object> mp:pyList){
						Payment py=commonDao.getEntityById(Payment.class, Long.parseLong(mp.get("paymentId").toString()));
						DateUtil dateUtil = new DateUtil();
						py.setClearedDateTime(dateUtil.parseDate(mp.get("checkPrintedOn").toString()));
						py.setPaymentStatus("C");
					}
				commonDao.saveAPILog(methodName, "printCheckJob Invgrp:"+job.getInvoiceGroupId(),"updated clearedDate for Zero netAmount Adjustment Batch" ,String.valueOf(job.getUserId()));
				}
		}catch (Exception e){
			commonDao.saveAPILog(methodName, "printCheckJob Invgrp:"+job.getInvoiceGroupId(),"Error in updating cleredDate : "+e.getMessage(),String.valueOf(job.getUserId()));
		}
		printCheckReport(job, checkPrintParams, checkNumberDto);
		logger.info("printCheckJob - Completed"+"-"+job.getInvoiceGroupId());
	}

	// print report 
	private void printCheckReport(PrintJobDto job, Map<String, String> checkPrintParams, BankCheckNumberDto checkNumberDto) throws Exception {
		logger.info("printCheckReport - Started"+"-"+job.getInvoiceGroupId());
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		boolean isErrored = true;
		PreInvoiceAuditDto invGrpDetails = gtnService.getInvoiceGroupDetails(job.getInvoiceGroupId());
		
		for (ReportGroupAutomationDetailDto report : job.getReports()) {
			String fileServerReportPath = environment.getProperty("FILESERVER_RPTPATH");
			if (StringUtils.isBlank(fileServerReportPath)) {
				fileServerReportPath = "/var/reports_pay/";
			}
			
			logger.debug("fileServerReportPath  " + fileServerReportPath);
			
			//String fileServerOutPath = environment.getProperty("FILESERVER_OUTPATH");
			String fileServerOutPath = environment.getProperty("FILESERVER_CHK_OUTPATH");
			if (StringUtils.isBlank(fileServerOutPath)) {
				//fileServerOutPath = "/var/tmp/";
				fileServerOutPath = "/var/chk/";
			}
			logger.debug("fileServerOutPath  " + fileServerOutPath);
			//commonDao.saveAPILog(methodName,"invoiceGrpId : "+job.getInvoiceGroupId()+" , printerName : "+job.getPrinter().getPrinterName(), "TO check the printer used to print the checks ",String.valueOf(job.getUserId()));
			try {
				if (job.getIsAutoMode().equalsIgnoreCase("Y") || (!"Y".equalsIgnoreCase(environment.getProperty("SKIP_CHECK_PRINT")) && (!checkNumberDto.isNoNewChecksInBatch()) && !"NULLPRINTER".equalsIgnoreCase(job.getPrinter().getPrinterName().toString()))) {
					logger.debug("build check report started");
					checkPrintParams.put("pPrintCheck", "true");
					if(report.getReportName().equalsIgnoreCase("Payroll Check Generic - Static Pay Period")) {
						checkPrintParams.put("pReportId", "1");
					} else if(report.getReportName().equalsIgnoreCase("Payroll Check Generic -Semi-monthly")) {
						checkPrintParams.put("pReportId","2");
					} else if(report.getReportName().equalsIgnoreCase("Payroll Check Generic - Biweekly")) {
						checkPrintParams.put("pReportId","3");
					} else if(report.getReportName().equalsIgnoreCase("Payroll Check Generic - Weekly (Mon-Sun)")) {
						checkPrintParams.put("pReportId","4");
					} else if(report.getReportName().equalsIgnoreCase("Payroll Check Generic - Biweekly2")) {
						checkPrintParams.put("pReportId","5");
					} else if(report.getReportName().equalsIgnoreCase("Payroll Check Generic - Biweekly (Sat-Fri)")) {
						checkPrintParams.put("pReportId","6");
					} else if(report.getReportName().equalsIgnoreCase("Payroll Check Generic - Biweekly (Thurs-Wed)")) {
						checkPrintParams.put("pReportId","7");
					} else if(report.getReportName().equalsIgnoreCase("Payroll Check Generic - Biweekly (Mon-Sun)")) {
						checkPrintParams.put("pReportId","8");
					} else if(report.getReportName().equalsIgnoreCase("Payroll Check Generic - Weekly (Thurs-Wed)")) {
						checkPrintParams.put("pReportId","9");
					} else if(report.getReportName().equalsIgnoreCase("Payroll Check Generic - Biweekly2 (Mon-Sun)")) {
						checkPrintParams.put("pReportId","10");
					} else if(report.getReportName().equalsIgnoreCase("Payroll Check Generic - Weekly (Sat-Fri)")) {
						checkPrintParams.put("pReportId","11");
					} else if(report.getReportName().equalsIgnoreCase("Paycheck_features - Semi-Monthly")) {
						checkPrintParams.put("pReportId","12");
					} else if(report.getReportName().equalsIgnoreCase("Payroll Check Generic - Weekly (Tues-Mon)")) {
						checkPrintParams.put("pReportId","13");
					}
					
					checkPrintParams.put("isReprint", job.getIsReprintChecks()+"");
					//Updating reportId & reportGroupId into Ps_Pay_Sheet table 
					checkPrintDao.updatingReportIdAndReportGroupId(job.getInvoiceGroupId(), report.getReportId(), report.getReportGroupId(), job.getUserId());
					File reportFile = buildJasperCheckPdf(report, checkPrintParams, fileServerReportPath, fileServerOutPath, job.getInvoiceGroupId()+"");
					logger.debug("after buildJasperCheckPdf" + job.getInvoiceGroupId());
					if(reportFile.exists()) {
						
						gtnService.saveInvoiceLog(job.getInvoiceGroupId(), job.getUserId(), "ChkFileCreated", invGrpDetails);
					}else {
						logger.error("Check File not created"+"-"+job.getInvoiceGroupId());
					}
					
					logger.info("build check report completed"+"-"+job.getInvoiceGroupId());
					if (job.getIsReprintChecks() == 0) {
						gtnService.saveInvoiceLog(job.getInvoiceGroupId(), job.getUserId(), "ChkPrintStart", invGrpDetails);
					}
					
					if(job.getIsAutoMode().equalsIgnoreCase("Y")) {
						checkPrintDao.updateFlagForAutoChecksPrint(job.getInvoiceGroupId(), 1);
						isErrored = false;
					}else {
						if (job.getIsReprintChecks() == 0) {
							if(reportFile.exists()) {
								gtnService.saveInvoiceLog(job.getInvoiceGroupId(), job.getUserId(), "ChkPrintStart", invGrpDetails);		
							}else {
								logger.error("Check File not created" + job.getInvoiceGroupId());
							}
						}

						printerService.printJob(job, reportFile);
						
						if (job.getIsReprintChecks() == 0) {
							gtnService.saveInvoiceLog(job.getInvoiceGroupId(), job.getUserId(), "ChkPrintEnd", invGrpDetails);
						}
						logger.debug("printing job");
						if (job.getPrintStatus() != null && !job.getPrintStatus().equals(PrintStatus.ERRORED)) {
							isErrored = false;
							gtnCalculationService.setChecksPrinted(job.getInvoiceGroupId());
						}	
					}
					
					
				} else {
					isErrored = false;
					gtnCalculationService.setChecksPrinted(job.getInvoiceGroupId());
				}
				
			} catch (FileNotFoundException fnfe) {
				String msg = "File for report '" + report.getReportName() + "' could not be found on the file system " + fileServerReportPath;
				logger.error(msg+"-"+job.getInvoiceGroupId());
				job.setErrorMessage(msg);
			} catch (InvalidPrinterException ipe) {
				String msg = "The printer '" + job.getPrinter().getPrinterName() + "' could not be found in the list of printers for the system.";
				logger.error(msg+"-"+job.getInvoiceGroupId());
				job.setErrorMessage(msg);
			} catch (Exception e) {
				logger.error(e.toString()+"-"+job.getInvoiceGroupId());
				logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
				job.setErrorMessage(e.toString());
				throw new RuntimeException(e);
			} finally {
				if(!job.getIsAutoMode().equalsIgnoreCase("Y")) {
				
					PrinterAudit printerAudit = new PrinterAudit();
					printerAudit.setError(isErrored);
					if (isErrored) {
						gtnCalculationService.updateInvoiceGroupStatus(job.getInvoiceGroupId(), GtnConstants.ERRORED);
						printerAudit.setErrorMessage(job.getErrorMessage());
					} else if (job.getIsReprintChecks() == 1) {
						try {
							// If isReprintchecks the status needs to be changed back to Processed
							gtnCalculationService.updateInvoiceGroupStatus(job.getInvoiceGroupId(), GtnConstants.PROCESSED);
						} catch (Exception e) {
							logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
						}
					}

					if (job.getIsReprintChecks() == 1) {
						printerAudit.setErrorMessage("REPRINT CHECKS : " + (new Date()).toString() + " " + printerAudit.getErrorMessage());
					}
					printerAudit.setPrinterName(job.getPrinter().getPrinterName());
					printerAudit.setReportAuditId((int) job.getReportAuditId());
					printerAudit.setInvoiceGroupId(job.getInvoiceGroupId());
					printerAudit.setOfficeId(job.getOfficeId());
					printerAudit.setFileName(EMPTY_STRING);
					printerAudit.setReportNameId(job.getReportName());
					printerAudit.setReportType(job.getPrintType().name());
					printerAudit.setUpdatedBy(job.getUserId());
					
					if (printerAudit.getInvoiceGroupId() == null || printerAudit.getInvoiceGroupId() == 0) {
						printerAudit.setInvoiceGroupId(null);
					}
					if (printerAudit.getOfficeId() == null || printerAudit.getOfficeId() == 0) {
						printerAudit.setOfficeId(null);
					}
					if (printerAudit.getReportAuditId() == null || printerAudit.getReportAuditId() == 0) {
						printerAudit.setReportAuditId(null);
					}
					checkPrintDao.insertPrinterAudit(printerAudit);
				}
				
			}
		}
		logger.info("printCheckReport - Completed"+"-"+job.getInvoiceGroupId());
	}
	
	
	@Override
	public PrintJobDto printAutochecks(PrintJobDto job) throws Exception {
		logger.info("Entered Into printAutochecks block" + job.getInvoiceGroupId());
		boolean isErrored = true;
		String fileServerReportPath = environment.getProperty("FILESERVER_RPTPATH");
		logger.info("Entered Into File Server Report Path" + job.getInvoiceGroupId());
		//String fileServerOutPath = environment.getProperty("FILESERVER_OUTPATH");
		String fileServerOutPath = environment.getProperty("FILESERVER_CHK_OUTPATH");
		logger.info("Entered Into File Server Out Path" + job.getInvoiceGroupId());
		String outputFilename = job.getInvoiceGroupId()+"_Checks"+ ".pdf";
		logger.info("Output file name :" + outputFilename);
		File checkFile = new File(fileServerOutPath, outputFilename);
		logger.info("Entering into invoice group details " + job.getInvoiceGroupId());
		PreInvoiceAuditDto invGrpDetails = gtnService.getInvoiceGroupDetails(job.getInvoiceGroupId());
		logger.info("Invoice group details are :" + invGrpDetails);
		job.setFileName(outputFilename);
		
		try {
			logger.info("Entering into printJob service " + job.getInvoiceGroupId());
			logger.info(checkFile.getName()+"| file.exists() : "+checkFile.exists()+"|"+" file.canRead() : "+checkFile.canRead());
			if(checkFile.exists()) {
				gtnService.saveInvoiceLog(job.getInvoiceGroupId(), job.getUserId(), "AutoPrintCheckStarted", invGrpDetails);
				printerService.printJob(job, checkFile);
			}else {
				logger.error("CheckFile do not exist - " + job.getInvoiceGroupId());
				throw new Exception("CheckFile do not exist - " + job.getInvoiceGroupId());
			}

			
			if (job.getIsReprintChecks() == 0) {
				logger.info("Entering into saveInvoiceLog " + job.getInvoiceGroupId());
				gtnService.saveInvoiceLog(job.getInvoiceGroupId(), job.getUserId(), "ChkPrintEnd", invGrpDetails);
			}
			logger.debug("printing job" + job.getInvoiceGroupId());
			if (job.getPrintStatus() != null && !job.getPrintStatus().equals(PrintStatus.ERRORED)) {
				isErrored = false;
				// set the is_ready_to_print =0 , chekcs_printed=1., status=PROCESSED-CP
				logger.info("Entering into setAutoChecksPrinted " + job.getInvoiceGroupId());
				gtnCalculationService.setAutoChecksPrinted(job.getInvoiceGroupId());
			}
			
		} catch (FileNotFoundException fnfe) {
			String msg = "File for report '" + outputFilename + "' could not be found on the file system " + fileServerReportPath;
			logger.error(msg);
			job.setErrorMessage(msg);
		} catch (InvalidPrinterException ipe) {
			String msg = "The printer '" + job.getPrinter().getPrinterName() + "' could not be found in the list of printers for the system.";
			logger.error(msg);
			job.setErrorMessage(msg);
		} catch (Exception e) {
			logger.error(e.toString());
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			job.setErrorMessage(e.toString());
			throw new RuntimeException(e);
		} finally {
			
			PrinterAudit printerAudit = new PrinterAudit();
			logger.info("Setting values to printerAudit Object");
			printerAudit.setError(isErrored);
			if (isErrored) {
				//Error implementation
				logger.info("updating invoice group status as 'ERRORED' " + job.getInvoiceGroupId());
				gtnCalculationService.updateInvoiceGroupStatus(job.getInvoiceGroupId(), GtnConstants.ERRORED);
				logger.info("setting error message : " + job.getErrorMessage());
				printerAudit.setErrorMessage(job.getErrorMessage());
			} else if (job.getIsReprintChecks() == 1) {
				try {
					// If isReprintchecks the status needs to be changed back to Processed
					logger.info("updating invoice group status as 'PROCESSED' " + job.getInvoiceGroupId());
					gtnCalculationService.updateInvoiceGroupStatus(job.getInvoiceGroupId(), GtnConstants.PROCESSED);
				} catch (Exception e) {
					logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
				}
			}

			if (job.getIsReprintChecks() == 1) {
				printerAudit.setErrorMessage("REPRINT CHECKS : " + (new Date()).toString() + " " + printerAudit.getErrorMessage());
			}
			printerAudit.setPrinterName(job.getPrinter().getPrinterName());
			printerAudit.setReportAuditId((int) job.getReportAuditId());
			printerAudit.setInvoiceGroupId(job.getInvoiceGroupId());
			logger.info("Invoice group id : " + printerAudit.getInvoiceGroupId());
			printerAudit.setOfficeId(job.getOfficeId());
			printerAudit.setFileName(EMPTY_STRING);
			printerAudit.setReportNameId(job.getReportName());
			printerAudit.setReportType(job.getPrintType().name());
			printerAudit.setUpdatedBy(job.getUserId());
			logger.info("printer audit values : " + printerAudit);
			
			if (printerAudit.getInvoiceGroupId() == null || printerAudit.getInvoiceGroupId() == 0) {
				printerAudit.setInvoiceGroupId(null);
			}
			if (printerAudit.getOfficeId() == null || printerAudit.getOfficeId() == 0) {
				printerAudit.setOfficeId(null);
			}
			if (printerAudit.getReportAuditId() == null || printerAudit.getReportAuditId() == 0) {
				printerAudit.setReportAuditId(null);
			}
			logger.info("Entering Into insertPrinterAudit " + printerAudit.getInvoiceGroupId());
			checkPrintDao.insertPrinterAudit(printerAudit);
		}
		
		try {
			logger.info("Entered Into try block");
			if (StringUtils.isBlank(job.getErrorMessage())) {
				logger.info("updatingInvoiceProcessStatus as 'QUEUE_TYPE_CHKPRINT'" + job.getInvoiceGroupId());
				gtnCalculationService.updateInvoiceProcesStatus(job.getInvoiceGroupId(), ProcessTypeEnum.getPrcessTypeStatusByType(ApplicationConstants.QUEUE_TYPE_CHKPRINT));
			}else {
				throw new Exception(job.getErrorMessage());
			}			
		} catch (Exception e) {
			logger.info("Entered Into catch block");
			logger.info("updatingInvoiceProcessStatus as 'ERRORED'" +job.getInvoiceGroupId());
			gtnCalculationService.updateInvoiceGroupStatus(job.getInvoiceGroupId(), GtnConstants.ERRORED);
			throw new Exception(e.getMessage());
		}
		logger.info("returing job : " + job.getInvoiceGroupId());
		return job;	
	}
	
	@Override
	public void printInvoiceReports(PrintJobDto job, File reportFile)  throws Exception {
	
		logger.info("printCheckReport - Started");
		try {
			if (!"Y".equalsIgnoreCase(environment.getProperty("SKIP_CHECK_PRINT")) && !"NULLPRINTER".equalsIgnoreCase(job.getPrinter().getPrinterName().toString())) {
				printerService.printJob(job, reportFile);
			} 
			
		} catch (FileNotFoundException fnfe) {
			String msg = "File could not be found on the file system ";
			logger.error(msg);
			job.setErrorMessage(msg);
		} catch (InvalidPrinterException ipe) {
			String msg = "The printer '" + job.getPrinter().getPrinterName() + "' could not be found in the list of printers for the system.";
			logger.error(msg);
			job.setErrorMessage(msg);
		} catch (Exception e) {
			logger.error(e.toString());
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			job.setErrorMessage(e.toString());
			throw new RuntimeException(e);
		} finally {
			
		}
		logger.info("printCheckReport - Completed");
	}
	private File buildJasperCheckPdf(ReportGroupAutomationDetailDto report, Map<String, String> checkPrintParams, String fileServerReportPath, String fileServerOutPath, String invoiceGrpId) throws FileNotFoundException {
		logger.info("buildJasperCheckPDF - Started"+"-"+invoiceGrpId);
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		//String outputFilename = "." + UUID.randomUUID().toString(); // inv grp id
		String outputFilename = invoiceGrpId+"_Checks"; // inv grp id
		String fileServerTmpPath = environment.getProperty("FILESERVER_TMPPATH");
		String orgnlPrntChkPath= environment.getProperty("FILESERVER_PRNTDCHK_OUTPATH");
		fileServerTmpPath = fileServerTmpPath != null && !fileServerTmpPath.isEmpty() ? fileServerTmpPath : "/var/tmp/";
		File outputFile = new File(fileServerOutPath, outputFilename + ".pdf");
		logger.info(outputFile.getName());
		
		String fileName = report.getFileName();
		String reportName = report.getReportName();

		File sourceFile = new File(fileServerReportPath, fileName);
		if (!sourceFile.exists()) {
			String message = "Report " + reportName + " cannot be found on the server. " + "Please be sure it has been compiled and placed on the server.";
			throw new FileNotFoundException(message);
		}
		Integer isReprint=Integer.valueOf(checkPrintParams.get("isReprint"));
		checkPrintParams.remove("isReprint");
		Connection connection = null;
		InputStream fileInputStream = null;
		File fillFile = null;
		try {
			fileInputStream = new FileInputStream(sourceFile);
			JasperReport jasperReport = (JasperReport) JRLoader.loadObject(fileInputStream);

			JRParameter[] inputParameters = jasperReport.getParameters();
			Map<String, Object> fillParameters = new HashMap<String, Object>();
			for (JRParameter parameter : inputParameters) {
				if (parameter.isSystemDefined()) {
					continue;
				}
				String value = checkPrintParams.get(parameter.getName());
				if (value == null) {
					fillParameters.put(parameter.getName(), null);
					continue;
				} else if (parameter.getValueClass().equals(String.class)) {
					fillParameters.put(parameter.getName(), value);
				} else {
					fillParameters.put(parameter.getName(), ReportUtil.typeParameter(parameter.getValueClass(), parameter.getName(), value));
				}
			}
			fillParameters.put("SUBREPORT_DIR", fileServerReportPath);
//			fillParameters.put("pIsGtnProcess", true);
			fillParameters.put("pIsGTN", true);

			Context context = new InitialContext();
			DataSource dataSource = (DataSource) context.lookup("java:comp/env/jdbc/capspayReport");
			connection = dataSource.getConnection();

			fillFile = new File(fileServerTmpPath, outputFilename + ".jprint");
			logger.info("Fill file create start"+"-"+invoiceGrpId);
			JasperFillManager.fillReportToFile(sourceFile.getAbsolutePath(), fillFile.getAbsolutePath(), fillParameters, connection);
			logger.info("Fill file created"+"-"+invoiceGrpId);

			// ****Do the PDF
			logger.info("Export to pdf start"+"-"+invoiceGrpId);
			JasperExportManager.exportReportToPdfFile(fillFile.getAbsolutePath(), outputFile.getAbsolutePath());
			
			if(isReprint!=1) {
				commonDao.saveAPILog(methodName,"PCHK","invoiceGrpId : "+invoiceGrpId+" , isReprint : "+isReprint,null);
				File OrginalPrntChk=new File(orgnlPrntChkPath,outputFilename + ".pdf");
				JasperExportManager.exportReportToPdfFile(fillFile.getAbsolutePath(), OrginalPrntChk.getAbsolutePath());
				commonDao.saveAPILog(methodName,"PCHK","invoiceGrpId : "+invoiceGrpId+" , file exist ? : "+OrginalPrntChk.exists()+" & size of the file : "+FileUtils.sizeOf(OrginalPrntChk),null);

			}
			//logger.info(outputFile.getName()+" created on path "+outputFile.getAbsolutePath());
			
			
			/*below code to generate check file into mount path for troubleshooting checks print issues(code not meant for prod)*/
			String fileServerMountPath = environment.getProperty("MOUNT_PATH")+"printedChecks/";
			File outputMountFile = new File(fileServerMountPath, outputFilename + ".pdf");
			
			//Insert PDF To ochk Pat/
			
			File fillFileMountPath = new File(fileServerTmpPath, outputFilename + ".jprint");
			JasperFillManager.fillReportToFile(sourceFile.getAbsolutePath(), fillFileMountPath.getAbsolutePath(), fillParameters, connection);
			JasperExportManager.exportReportToPdfFile(fillFileMountPath.getAbsolutePath(), outputMountFile.getAbsolutePath());

						/*  ******************************************************************************************************************* */
						
		} catch (Exception e) {
			throw new RuntimeException(e);
		} finally {
			try {
				if (connection != null && !connection.isClosed()) {
					connection.close();
				}
			} catch (Exception e) {
				logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			}
			IOUtils.closeQuietly(fileInputStream);
			//FileUtils.deleteQuietly(fillFile);
			logger.debug("******************* ReportAutomatedService.buildJasperPDF EVENTS");
		}
		logger.info("buildJasperCheckPDF - Completed");
		return outputFile;
	}

	private boolean countChecks(BankCheckNumberDto checkNumberDto) {
		BankCheckNumberDto checkCount = checkPrintDao.countChecks(checkNumberDto);
		if (checkCount != null) {
			checkNumberDto.setChecksCount(checkCount.getChecksCount());
			checkNumberDto.setSumNetAmount(checkCount.getSumNetAmount() != null ? checkCount.getSumNetAmount() : "0.00");
			return true;
		} else {
			checkNumberDto.setErrorMessage("Cannot count the checks for the invoice group");
			return false;
		}
	}

	private BankCheckNumberDto getNextBankCheckNumber(BankCheckNumberDto bankCheckNumberDto) {
		BankCheckNumberDto checkNumberDto = checkPrintDao.getNextBankCheckNumber(bankCheckNumberDto);
		if (checkNumberDto == null) {
			bankCheckNumberDto.setErrorMessage("Cannot read the next check number for the bank");
			return bankCheckNumberDto;
		}
		bankCheckNumberDto.setNextCheckNumber(checkNumberDto.getNextCheckNumber());
		bankCheckNumberDto.setLockNumber(checkNumberDto.getLockNumber());
		bankCheckNumberDto.setLockUser(checkNumberDto.getLockUser());
		bankCheckNumberDto.setBankCheckNumberId(checkNumberDto.getBankCheckNumberId());
		return bankCheckNumberDto;
	}

	
	// return list of invoice groups with status
	private List<GtnCheckPrintingDto> getInvoiceGroupList(List<PrintJobDto> jobs, String status) {
		List<GtnCheckPrintingDto> invoiceGroupList = new ArrayList<GtnCheckPrintingDto>();
		
		for (PrintJobDto job : jobs) {
			GtnCheckPrintingDto checkPrintinigJob = new GtnCheckPrintingDto();
			checkPrintinigJob.setInvoiceGroupId(job.getInvoiceGroupId());
			checkPrintinigJob.setStatus(status);
			invoiceGroupList.add(checkPrintinigJob);
		}
		return invoiceGroupList;
	}
	
	private void updateInvoiceGroupStatus(List<GtnCheckPrintingDto> checkPrintingDtos, String status) {
		for (GtnCheckPrintingDto gtnCheckPrintingDto : checkPrintingDtos) {
			gtnCheckPrintingDto.setStatus(status);
		}
	}
	
	public void updateChecksPrintedDate(List<Long> invoiceGroupIds) {
		checkPrintDao.updateChecksPrintedDate(invoiceGroupIds);
	}
	
	@Override
	public void printChecksFromQueue(List<PrintJobDto> printJobs) throws Exception {
		List<Long> invoiceGroupIds = new ArrayList<Long>();
		StringBuilder duplicateCheckNumberErrorMessage = new StringBuilder();
		
		for (PrintJobDto printJobDto : printJobs) {
			printJobDto.setPrintType(PrintType.CHECK);
			invoiceGroupIds.add(printJobDto.getInvoiceGroupId());
		}
		this.updateChecksPrintedDate(invoiceGroupIds);
		printJobs = this.printChecks(printJobs);
		logger.debug("Re-generating Reports after checks printed");
		for (PrintJobDto job : printJobs) {
			if (job.getIsReprintChecks() != 1 && StringUtils.isBlank(job.getErrorMessage())) {
				PreInvoiceAuditDto invoiceData = new PreInvoiceAuditDto();
				invoiceData.setInvoiceGroupId(job.getInvoiceGroupId());
				invoiceData.setInvoiceGroupStatus(GtnConstants.PROCESSED);
				invoiceData.setReportGroupId((int) job.getReportGroupId());
				invoiceData.setProjectId(job.getProjectId());
				invoiceData.setIsCheckReissue(job.getCheckReissue());
				invoiceData.setUserId(job.getUserId() + EMPTY_STRING);
				invoiceData.setEorId((int) job.getEorId());
				invoiceData.setIsSubmitReport(0);
				try {
					submitReportService.updateBatchInvoiceOffice(invoiceData.getInvoiceGroupId());
					submitReportService.generateReports(invoiceData, false);
					submitReportService.updateDDEffectiveDateInInvoiceGroup(job.getInvoiceGroupId());
				} catch (Exception e) {
					logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
				}
			}
			else {
				if (job.getErrorMessage() != null && job.getErrorMessage().contains(GtnConstants.DUPLICATE)) {
					if (duplicateCheckNumberErrorMessage.length() > 0) {
						duplicateCheckNumberErrorMessage.append(job.getErrorMessage()).append(" , ");
					} else {
						duplicateCheckNumberErrorMessage.append(job.getErrorMessage());
					}
				}
			}
		}
		if(duplicateCheckNumberErrorMessage.length() > 0) {
			throw new Exception(duplicateCheckNumberErrorMessage.toString());
		}
	}
	
	public String getLockNotificationEmail(int bankId) {
		String message = checkPrintDao.getLockNotificationEmail(bankId);
		return message;
	}

	@Override
	public Boolean isBankMappingValid(Long invoiceGroupId) {
		return checkPrintDao.isBankMappingValid(invoiceGroupId)==0 ? true:false;
	}
	
	
}
