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
import java.util.UUID;

import javax.naming.Context;
import javax.naming.InitialContext;
import javax.sql.DataSource;

import org.apache.commons.io.FileUtils;
import org.apache.commons.io.IOUtils;
import org.apache.commons.lang.StringUtils;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.context.annotation.PropertySource;
import org.springframework.core.env.Environment;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.gtn.CheckPrintDao;
import com.capspay.dao.projects.ReportGroupDetailProjectDao;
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
import com.capspay.utils.ApplicationConstants;
import com.capspay.utils.GtnConstants;
import com.capspay.utils.PrintStatus;
import com.capspay.utils.PrintType;
import com.capspay.utils.reports.InvalidPrinterException;
import com.capspay.utils.reports.ReportUtil;

import net.sf.jasperreports.engine.JRParameter;
import net.sf.jasperreports.engine.JasperExportManager;
import net.sf.jasperreports.engine.JasperFillManager;
import net.sf.jasperreports.engine.JasperReport;
import net.sf.jasperreports.engine.util.JRLoader;



@Service(value = "gtnCheckPrintService")
@PropertySource("file:///var/capspay/login.properties")
@Transactional
public class GtnCheckPrintServiceImpl extends ConcurrencyControllServiceUtility implements GtnCheckPrintService {

	private static final Logger logger = LoggerFactory.getLogger(GtnCheckPrintServiceImpl.class);

	@Autowired
	Environment environment;

	@Autowired
	ReportGroupDetailProjectDao reportGroupDetailProjectDao;

	@Autowired
	CheckPrintDao checkPrintDao;

	@Autowired
	GtnCalculationService gtnCalculationService;
	
	@Autowired
	GtnService gtnService;
	
	@Autowired PrinterService printerService;

	@Override
	@Transactional(propagation = Propagation.REQUIRED, timeout = 1200)
	public List<PrintJobDto> printChecks(List<PrintJobDto> jobs) throws Exception {
		logger.info("printChecks - Started");
		long lastProjectId = 0;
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
				GtnCheckPrintingDto checkPrintingDto = gtnCalculationService.getInvoiceGroupDetailsById(job.getInvoiceGroupId());
				// check whether invoice group already processing or erroed
				if (StringUtils.isNotBlank(checkPrintingDto.getStatus()) && (checkPrintingDto.getStatus().equals(GtnConstants.RUNNING) || checkPrintingDto.getStatus().equals(GtnConstants.ERRORED))) {
					String errorMessage = "Invoice Group is " + checkPrintingDto.getStatus() + " and Checks can not be printed at this time.";
					job.setErrorMessage(errorMessage);
					logger.error(errorMessage);
					processedJobs.add(job);
					continue;
				}
				
				job.setProjectId(checkPrintingDto.getProjectId());
				if (lastProjectId != checkPrintingDto.getProjectId()) {
					lastProjectId = checkPrintingDto.getProjectId();
					Integer reportGroupId = gtnCalculationService.getReportGroupByProjectId(checkPrintingDto.getProjectId());
					
					// check check report is assigned to project or client
					if (reportGroupId == null) {
						String errorMessage = "ERROR: Print Checks on Invoice Group " + invoiceGroupId + " has failed.  No Report Group found!";
						job.setErrorMessage(errorMessage);
						logger.error(errorMessage);
						processedJobs.add(job);
						continue;
					} else {
						job.setReportGroupId(reportGroupId);
					}
					
					// Get all automated report for the check prints
					List<ReportGroupAutomationDetailDto> automatedReports = gtnCalculationService.getReportGroupAutomationDetailList(checkPrintingDto.getProjectId(), reportGroupId);
					
					checkReports = new ArrayList<ReportGroupAutomationDetailDto>();
					for (ReportGroupAutomationDetailDto report : automatedReports) {
						if (report.getIsCheck() == 1) {
							checkReports.add(report);
						}
					}
					
					// check whether project is configured with check report
					if (checkReports.isEmpty()) {
						String errorMessage = "ERROR: No Checks have been cofigured for the Invoice Group: " + invoiceGroupId;
						job.setErrorMessage(errorMessage);
						processedJobs.add(job);
						logger.error(errorMessage);
						continue;
					}
				}
				
				checkPrintingDto.setPayDate(job.getPayDate());
				job.setReports(checkReports);

				checkPrintingDto.setStatus(GtnConstants.RUNNING);
				checkPrintingDto.setBankId(job.getBankId());
				checkPrintingDto.setUpdateUser(job.getUserId());
				try {		
					checkPrintingDtos.add(checkPrintingDto);
					checkPrintingMaps.put(checkPrintingDto.getInvoiceGroupId(), checkPrintingDto);
				} catch (Exception e) {
					e.printStackTrace();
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
			return processedJobs;
		}
		
		// update invoice group status
		gtnCalculationService.updateInvoiceGroupsForCheck(checkPrintingDtos);
		
		if (!isReprintChecks) {
			try {
				// get check number sequences
				gtnService.saveInvoiceLog(jobs.get(0).getInvoiceGroupId(), jobs.get(0).getUserId(), "LockBankCheck");
				checkNumberDto = gtnService.lockBankCheckNumber(jobs.get(0));
				if (!checkNumberDto.isOk()) {
					logger.error(checkNumberDto.getErrorMessage());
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
							processedJobs.add(job);
						}
					} catch (Exception e) {
						e.printStackTrace();
						logger.error(e.getLocalizedMessage());
						job.setErrorMessage("Error: " + e.getLocalizedMessage());
						gtnCalculationService.saveInvoiceMessage(job.getInvoiceGroupId(), "GTN-CHECK", ApplicationConstants.ERROR, job.getUserId(), job.getErrorMessage());
						gtnCalculationService.updateInvoiceGroupStatus(job.getInvoiceGroupId(), GtnConstants.ERRORED);
						processedJobs.add(job);
					}
				}
				
				
				
				// remove all errored/processed jobs
				jobs.removeAll(processedJobs);
				if(jobs.size() == 0) {
					return processedJobs;
				}
				gtnService.saveInvoiceLog(jobs.get(0).getInvoiceGroupId(), jobs.get(0).getUserId(), "UnlockBankCheck");
				if (gtnService.updateBankNextCheckNumber(checkNumberDto) != 1) {
					String errorMessage = "Cannot update the Next Check number for the Bank";
					jobs.get(0).setErrorMessage(errorMessage);
					logger.error(errorMessage);
					gtnCalculationService.updateInvoiceGroupStatuses(getInvoiceGroupList(jobs, GtnConstants.PROCESSED));
					processedJobs.add(jobs.get(0));
					gtnService.unLockBankCheckNumber(checkNumberDto);
					return processedJobs;
				}
			} catch (Exception e) {
				e.printStackTrace();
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
				job.setTotalNetAmount(NumberFormat.getCurrencyInstance().format(totalNetAmount));
				printCheckJob(job, checkNumberDto);
				processedJobs.add(job);
				
				if (StringUtils.isNotBlank(job.getErrorMessage())) {
					gtnCalculationService.saveInvoiceMessage(job.getInvoiceGroupId(), "GTN-CHECK", ApplicationConstants.ERROR, job.getUserId(), job.getErrorMessage());
				}
			} catch (Exception e) {
				e.printStackTrace();
				logger.error(e.getLocalizedMessage());
				job.setErrorMessage("Error: " + e.getLocalizedMessage());
				gtnCalculationService.updateInvoiceGroupStatus(job.getInvoiceGroupId(), GtnConstants.ERRORED);
				processedJobs.add(job);
			}
		}
		logger.info("printChecks - Completed");
		return processedJobs;
	}

	public void printCheckJob(PrintJobDto job, BankCheckNumberDto checkNumberDto) throws Exception{
		logger.info("printCheckJob - Started");
		String skipUpdatePaydate = environment.getProperty("SKIP_UPDATE_PAY_DATE");
		
		if (job.getIsReprintChecks() != 1) {
			if (skipUpdatePaydate == null || !skipUpdatePaydate.equals("Y")) {
				int updated = gtnCalculationService.updateInvoiceGroupPayDate(job.getInvoiceGroupId(), job.getPayDate(), job.getUserId());
				
				if (!job.getBatchType().equalsIgnoreCase("FEEONLY") && updated < 1) {
					String errorMessage = "Error updating pay-date before check print";
					logger.error(errorMessage);
					job.setErrorMessage(errorMessage);
					gtnCalculationService.updateInvoiceGroupStatus(job.getInvoiceGroupId(), GtnConstants.ERRORED);
					return;
				}
			}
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
			checkPrintParams.put("pPrinter", job.getPrinter().getPrinterName());
			checkNumberDto.setInvoiceGroupId(job.getInvoiceGroupId());
			checkNumberDto.setFirstCheckNumber(job.getFirstCheckNumber());
			checkNumberDto.setNextCheckNumber(job.getFirstCheckNumber());
			checkNumberDto.setLastCheckNumber(job.getLastCheckNumber());
			checkNumberDto.setChecksCount(job.getCountOfChecks());
			checkNumberDto.setCheckSortOrder(job.getCheckSortOrder());
			
			// Assign check numbers to paysheets, ps_payments and pr_invoice_group
			checkNumberDto = gtnService.assignCheckNumbers(checkNumberDto);
			
			if (StringUtils.isNotBlank(checkNumberDto.getErrorMessage())) {
				logger.error(checkNumberDto.getErrorMessage());
				job.setErrorMessage(checkNumberDto.getErrorMessage());
				gtnCalculationService.updateInvoiceGroupStatus(job.getInvoiceGroupId(), GtnConstants.ERRORED);
				return;
			} 
		}
		printCheckReport(job, checkPrintParams, checkNumberDto);
		logger.info("printCheckJob - Completed");
	}

	// print report 
	private void printCheckReport(PrintJobDto job, Map<String, String> checkPrintParams, BankCheckNumberDto checkNumberDto) throws Exception {
		logger.info("printCheckReport - Started");
		boolean isErrored = true;
		for (ReportGroupAutomationDetailDto report : job.getReports()) {
			String fileServerReportPath = environment.getProperty("FILESERVER_RPTPATH");
			if (StringUtils.isBlank(fileServerReportPath)) {
				fileServerReportPath = "/var/reports_pay/";
			}
			
			logger.info("fileServerReportPath  " + fileServerReportPath);
			
			String fileServerOutPath = environment.getProperty("FILESERVER_OUTPATH");
			if (StringUtils.isBlank(fileServerOutPath)) {
				fileServerOutPath = "/var/tmp/";
			}
			
			logger.info("fileServerOutPath  " + fileServerOutPath);
			try {
				if (!"Y".equalsIgnoreCase(environment.getProperty("SKIP_CHECK_PRINT")) && (!checkNumberDto.isNoNewChecksInBatch())) {
					logger.info("build check report started");
					checkPrintParams.put("pPrintCheck", "true");
					File reportFile = buildJasperCheckPdf(report, checkPrintParams, fileServerReportPath, fileServerOutPath);
					logger.info("build check report completed");
					if (job.getIsReprintChecks() == 0) {
						gtnService.saveInvoiceLog(job.getInvoiceGroupId(), job.getUserId(), "ChkPrintStart");
					}
					
					printerService.printJob(job, reportFile);
					
					if (job.getIsReprintChecks() == 0) {
						gtnService.saveInvoiceLog(job.getInvoiceGroupId(), job.getUserId(), "ChkPrintEnd");
					}
					logger.info("printing job");
					if (job.getPrintStatus() != null && !job.getPrintStatus().equals(PrintStatus.ERRORED)) {
						isErrored = false;
						gtnCalculationService.setChecksPrinted(job.getInvoiceGroupId());
					}

				} else {
					isErrored = false;
					gtnCalculationService.setChecksPrinted(job.getInvoiceGroupId());
				}
				
			} catch (FileNotFoundException fnfe) {
				String msg = "File for report '" + report.getReportName() + "' could not be found on the file system " + fileServerReportPath;
				logger.error(msg);
				job.setErrorMessage(msg);
			} catch (InvalidPrinterException ipe) {
				String msg = "The printer '" + job.getPrinter().getPrinterName() + "' could not be found in the list of printers for the system.";
				logger.error(msg);
				job.setErrorMessage(msg);
			} catch (Exception e) {
				logger.error(e.toString());
				e.printStackTrace();
				job.setErrorMessage(e.toString());
				throw new RuntimeException(e);
			} finally {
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
						e.printStackTrace();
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
		logger.info("printCheckReport - Completed");
	}
	
	@Override
	public void printInvoiceReprots(PrintJobDto job, File reportFile)  throws Exception {
	
		logger.info("printCheckReport - Started");
		boolean isErrored = true;
		for (ReportGroupAutomationDetailDto report : job.getReports()) {
			String fileServerReportPath = environment.getProperty("FILESERVER_RPTPATH");
			if (StringUtils.isBlank(fileServerReportPath)) {
				fileServerReportPath = "/var/reports_pay/";
			}
			
			logger.info("fileServerReportPath  " + fileServerReportPath);
			
			String fileServerOutPath = environment.getProperty("FILESERVER_OUTPATH");
			if (StringUtils.isBlank(fileServerOutPath)) {
				fileServerOutPath = "/var/tmp/";
			}
			
			logger.info("fileServerOutPath  " + fileServerOutPath);
			try {
				if (!"Y".equalsIgnoreCase(environment.getProperty("SKIP_CHECK_PRINT"))) {
					logger.info("build check report started");
					logger.info("build check report completed");
					printerService.printJob(job, reportFile);
				} else {
					isErrored = false;
					gtnCalculationService.setChecksPrinted(job.getInvoiceGroupId());
				}
				
			} catch (FileNotFoundException fnfe) {
				String msg = "File for report '" + report.getReportName() + "' could not be found on the file system " + fileServerReportPath;
				logger.error(msg);
				job.setErrorMessage(msg);
			} catch (InvalidPrinterException ipe) {
				String msg = "The printer '" + job.getPrinter().getPrinterName() + "' could not be found in the list of printers for the system.";
				logger.error(msg);
				job.setErrorMessage(msg);
			} catch (Exception e) {
				logger.error(e.toString());
				e.printStackTrace();
				job.setErrorMessage(e.toString());
				throw new RuntimeException(e);
			} finally {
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
						e.printStackTrace();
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
		logger.info("printCheckReport - Completed");
	}
	private File buildJasperCheckPdf(ReportGroupAutomationDetailDto report, Map<String, String> checkPrintParams, String fileServerReportPath, String fileServerOutPath) throws FileNotFoundException {
		logger.info("buildJasperCheckPDF - Started");
		String outputFilename = "." + UUID.randomUUID().toString();
		String fileServerTmpPath = environment.getProperty("FILESERVER_TMPPATH");
		fileServerTmpPath = fileServerTmpPath != null && !fileServerTmpPath.isEmpty() ? fileServerTmpPath : "/var/tmp/";
		File outputFile = new File(fileServerOutPath, outputFilename + ".pdf");

		String fileName = report.getFileName();
		String reportName = report.getReportName();

		File sourceFile = new File(fileServerReportPath, fileName);
		if (!sourceFile.exists()) {
			String message = "Report " + reportName + " cannot be found on the server. " + "Please be sure it has been compiled and placed on the server.";
			throw new FileNotFoundException(message);
		}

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

			Context context = new InitialContext();
			DataSource dataSource = (DataSource) context.lookup("java:comp/env/jdbc/capspayReport");
			connection = dataSource.getConnection();

			fillFile = new File(fileServerTmpPath, outputFilename + ".jprint");
			JasperFillManager.fillReportToFile(sourceFile.getAbsolutePath(), fillFile.getAbsolutePath(), fillParameters, connection);

			// ****Do the PDF
			JasperExportManager.exportReportToPdfFile(fillFile.getAbsolutePath(), outputFile.getAbsolutePath());
		} catch (Exception e) {
			throw new RuntimeException(e);
		} finally {
			try {
				if (connection != null && !connection.isClosed()) {
					connection.close();
				}
			} catch (Exception e) {
				e.printStackTrace();
			}
			IOUtils.closeQuietly(fileInputStream);
			FileUtils.deleteQuietly(fillFile);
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
}
