package com.capspay.service.gtn.impl;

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

import net.sf.jasperreports.engine.JRParameter;
import net.sf.jasperreports.engine.JasperExportManager;
import net.sf.jasperreports.engine.JasperFillManager;
import net.sf.jasperreports.engine.JasperReport;
import net.sf.jasperreports.engine.util.JRLoader;

import org.apache.commons.beanutils.BeanUtils;
import org.apache.commons.beanutils.BeanUtilsBean;
import org.apache.commons.io.FileUtils;
import org.apache.commons.io.IOUtils;
import org.apache.commons.lang.StringUtils;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.context.annotation.PropertySource;
import org.springframework.core.env.Environment;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.eor.InvoiceDao;
import com.capspay.dao.gtn.CheckPrintDao;
import com.capspay.dao.projects.ReportGroupDetailProjectDao;
import com.capspay.dto.eor.InvoiceGroupDto;
import com.capspay.dto.gtn.BankCheckNumberDto;
import com.capspay.dto.gtn.PostGtnDto;
import com.capspay.dto.gtn.PrintJobDto;
import com.capspay.dto.projects.ReportGroupAutomationDetailDto;
import com.capspay.model.gtn.InvoiceGroup;
import com.capspay.model.gtn.PrinterAudit;
import com.capspay.service.gtn.GtnCalculationService;
import com.capspay.service.gtn.GtnCheckPrintService;
import com.capspay.utils.GtnConstants;
import com.capspay.utils.InvoiceGroupStatusEnum;
import com.capspay.utils.PrintStatus;
import com.capspay.utils.PrintType;
import com.capspay.utils.reports.InvalidPrinterException;
import com.capspay.utils.reports.PrintJobber;
import com.capspay.utils.reports.ReportUtil;

@Service(value = "gtnCheckPrintService")
@PropertySource("file:///var/capspay/login.properties")
@Transactional
public class GtnCheckPrintServiceImpl implements GtnCheckPrintService {

	private static final Logger logger = LoggerFactory.getLogger(GtnCheckPrintServiceImpl.class);

	@Autowired
	Environment environment;

	@Autowired
	InvoiceDao invoiceDao;

	@Autowired
	ReportGroupDetailProjectDao reportGroupDetailProjectDao;

	@Autowired
	CheckPrintDao checkPrintDao;

	Map<Long, InvoiceGroup> invoiceGroupMap;
	
	@Autowired
	GtnCalculationService gtnCalculationService;

	@Override
	public List<PrintJobDto> printChecks(List<PrintJobDto> jobs) {
		logger.info("printChecks - Started");
		long lastProjectId = 0;
		invoiceGroupMap = new HashMap<Long, InvoiceGroup>();
		List<PrintJobDto> processedJobs = new ArrayList<PrintJobDto>();
		List<ReportGroupAutomationDetailDto> checkReports = new ArrayList<ReportGroupAutomationDetailDto>();
		boolean isReprintChecks = false;
		BankCheckNumberDto checkNumberDto = null;
		BigDecimal totalNetAmount = BigDecimal.ZERO;
		totalNetAmount.setScale(2, RoundingMode.HALF_UP);
		
		for (PrintJobDto job : jobs) {
			if (job.getPrintType().equals(PrintType.CHECK)) {
				long invoiceGroupId = job.getInvoiceGroupId();
				InvoiceGroupDto invoiceGroupDto = invoiceDao.getInvoiceGroupById(invoiceGroupId);
				invoiceGroupDto.setPayDate(job.getPayDate());
				String status = invoiceGroupDto.getStatus();
				if (status != null && !status.isEmpty() && (status.equals(InvoiceGroupStatusEnum.Running.name()) || status.equals(InvoiceGroupStatusEnum.Errored.name()))) {
					String errorMessage = "Invoice Group is " + status + " and Checks can not be printed at this time.";
					job.setErrorMessage(errorMessage);
					logger.error(errorMessage);
					processedJobs.add(job);
					continue;
				}
				Integer projectId = invoiceGroupDto.getProjectId();
				job.setProjectId(projectId);
				if (lastProjectId != projectId) {
					lastProjectId = projectId;
					Integer reportGroupId = gtnCalculationService.getReportGroupByProjectId(projectId);
					if (reportGroupId == null) {
						String errorMessage = "ERROR: Print Checks on Invoice Group " + invoiceGroupId + " has failed.  No Report Group found!";
						job.setErrorMessage(errorMessage);
						logger.error(errorMessage);
						processedJobs.add(job);
						continue;
					} else {
						job.setReportGroupId(reportGroupId);
					}
					List<ReportGroupAutomationDetailDto> automatedReports = gtnCalculationService.getReportGroupAutomationDetailList(projectId, reportGroupId);
					checkReports = new ArrayList<ReportGroupAutomationDetailDto>();
					for (ReportGroupAutomationDetailDto report : automatedReports) {
						if (report.getIsCheck() == 1) {
							checkReports.add(report);
						}
					}
					if (checkReports.size() < 1) {
						String errorMessage = "ERROR: No Checks have been cofigured for the Invoice Group: " + invoiceGroupId;
						job.setErrorMessage(errorMessage);
						processedJobs.add(job);
						logger.error(errorMessage);
						continue;
					}
				}
				job.setReports(checkReports);

				invoiceGroupDto.setStatus(InvoiceGroupStatusEnum.Running.name());
				invoiceGroupDto.setBankId(job.getBankId());
				InvoiceGroup invoiceGroup = new InvoiceGroup();
				try {
					BeanUtilsBean.getInstance().getConvertUtils().register(false, false, 0);
					BeanUtils.copyProperties(invoiceGroup, invoiceGroupDto);
					
					if (invoiceGroup.getBankDdId() == null || invoiceGroup.getBankDdId() == 0) {
						invoiceGroup.setBankDdId(null);
					}
					if (invoiceGroup.getBankId() == null || invoiceGroup.getBankId() == 0) {
						invoiceGroup.setBankId(null);
					}
					if (invoiceGroup.getClientId()== null || invoiceGroup.getClientId() == 0) {
						invoiceGroup.setClientId(null);
					}
					if (invoiceGroup.getInvoiceOfficeId() == null || invoiceGroup.getInvoiceOfficeId() == 0) {
						invoiceGroup.setInvoiceOfficeId(null);
					}
					if (invoiceGroup.getOfficeId() == null || invoiceGroup.getOfficeId() == 0) {
						invoiceGroup.setOfficeId(null);
					}
					if (invoiceGroup.getProjectId() == null || invoiceGroup.getProjectId() == 0) {
						invoiceGroup.setProjectId(null);
					}
					if (invoiceGroup.getWcGroupId() == null || invoiceGroup.getWcGroupId() == 0) {
						invoiceGroup.setWcGroupId(null);
					}
					invoiceGroup = invoiceDao.updateInvoiceGroup(invoiceGroup);
//					BeanUtils.copyProperties(invoiceGroupDto, invoiceGroup);
					invoiceGroupMap.put(invoiceGroup.getInvoiceGroupId(), invoiceGroup);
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

		jobs.removeAll(processedJobs);
		if(jobs.size() == 0) {
			return processedJobs;
		}
		if (!isReprintChecks) {
			try {
				checkNumberDto = lockBankCheckNumber(jobs.get(0));
				if (!checkNumberDto.isOk()) {
					logger.error(checkNumberDto.getErrorMessage());
					jobs.get(0).setErrorMessage(checkNumberDto.getErrorMessage());
					setJobStatus(jobs, InvoiceGroupStatusEnum.Processed);
					processedJobs.add(jobs.get(0));
					return processedJobs;
				} else {
					checkNumberDto = getNextBankCheckNumber(checkNumberDto);
					if (checkNumberDto.getErrorMessage() != null) {
						jobs.get(0).setErrorMessage(checkNumberDto.getErrorMessage());
						setJobStatus(jobs, InvoiceGroupStatusEnum.Processed);
						processedJobs.add(jobs.get(0));
						return processedJobs;
					}
				}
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
							setInvoiceGroupStatus(job.getInvoiceGroupId(), InvoiceGroupStatusEnum.Errored);
							processedJobs.add(job);
						}
					} catch (Exception e) {
						e.printStackTrace();
						logger.error(e.getLocalizedMessage());
						job.setErrorMessage("Error: " + e.getLocalizedMessage());
						setInvoiceGroupStatus(job.getInvoiceGroupId(), InvoiceGroupStatusEnum.Errored);
						processedJobs.add(job);
					}
				}
				jobs.removeAll(processedJobs);
				if(jobs.size() == 0) {
					return processedJobs;
				}
				if (checkPrintDao.updateBankNextCheckNumber(checkNumberDto) != 1) {
					String errorMessage = "Cannot update the Next Check number for the Bank";
					jobs.get(0).setErrorMessage(errorMessage);
					logger.error(errorMessage);
					setJobStatus(jobs, InvoiceGroupStatusEnum.Processed);
					processedJobs.add(jobs.get(0));
					return processedJobs;
				}
			} catch (Exception e) {
				e.printStackTrace();
				logger.error(e.getLocalizedMessage());
				jobs.get(0).setErrorMessage("Error: " + e.getLocalizedMessage());
				setJobStatus(jobs, InvoiceGroupStatusEnum.Processed);
				processedJobs.add(jobs.get(0));
				return processedJobs;
			} finally {
				if (checkNumberDto != null && checkNumberDto.getLockNumber() != 0) {
					try {
						checkPrintDao.unLockBankCheckNumber(checkNumberDto);
					} catch (Exception e) {
						e.printStackTrace();
						logger.error(e.getLocalizedMessage());
						jobs.get(0).setErrorMessage("Error: " + e.getLocalizedMessage());
						setJobStatus(jobs, InvoiceGroupStatusEnum.Processed);
						processedJobs.add(jobs.get(0));
						return processedJobs;
					}
				}
			}
		}
		for (PrintJobDto job : jobs) {
			try {
				job.setTotalNetAmount(NumberFormat.getCurrencyInstance().format(totalNetAmount));
				printCheckJob(job, checkNumberDto);
				processedJobs.add(job);
			} catch (Exception e) {
				e.printStackTrace();
				logger.error(e.getLocalizedMessage());
				job.setErrorMessage("Error: " + e.getLocalizedMessage());
				setInvoiceGroupStatus(job.getInvoiceGroupId(), InvoiceGroupStatusEnum.Errored);
				processedJobs.add(job);
			}
		}
		logger.info("printChecks - Completed");
		return processedJobs;
	}

	private void printCheckJob(PrintJobDto job, BankCheckNumberDto checkNumberDto) throws Exception{
		logger.info("printCheckJob - Started");
		String skipUpdatePaydate = environment.getProperty("SKIP_UPDATE_PAY_DATE");
		InvoiceGroup invoiceGroup = invoiceGroupMap.get(job.getInvoiceGroupId());
		
		if (job.getIsReprintChecks() != 1) {
			if (skipUpdatePaydate == null || !skipUpdatePaydate.equals("Y")) {
				int updated = invoiceDao.updateInvoiceGroupPayDate(job.getInvoiceGroupId(), job.getPayDate(), job.getUserId());
				
				/*if (updated < 1) {
					List<String> batchTypeList = invoiceDao.getBatchTypes(job.getInvoiceGroupId());
					for (String batchType : batchTypeList) {
						if (batchType.equalsIgnoreCase("FEEONLY")) {
							updated = 1;
							break;
						}
					}
				}*/
				
				if (!job.getBatchType().equalsIgnoreCase("FEEONLY") && updated < 1) {
					String errorMessage = "Error updating pay-date before check print";
					logger.error(errorMessage);
					job.setErrorMessage(errorMessage);
					invoiceGroup.setStatus(InvoiceGroupStatusEnum.Errored.name());
					
					if (invoiceGroup.getBankDdId() == null || invoiceGroup.getBankDdId() == 0) {
						invoiceGroup.setBankDdId(null);
					}
					if (invoiceGroup.getBankId() == null || invoiceGroup.getBankId() == 0) {
						invoiceGroup.setBankId(null);
					}
					if (invoiceGroup.getClientId()== null || invoiceGroup.getClientId() == 0) {
						invoiceGroup.setClientId(null);
					}
					if (invoiceGroup.getInvoiceOfficeId() == null || invoiceGroup.getInvoiceOfficeId() == 0) {
						invoiceGroup.setInvoiceOfficeId(null);
					}
					if (invoiceGroup.getOfficeId() == null || invoiceGroup.getOfficeId() == 0) {
						invoiceGroup.setOfficeId(null);
					}
					if (invoiceGroup.getProjectId() == null || invoiceGroup.getProjectId() == 0) {
						invoiceGroup.setProjectId(null);
					}
					if (invoiceGroup.getWcGroupId() == null || invoiceGroup.getWcGroupId() == 0) {
						invoiceGroup.setWcGroupId(null);
					}
					
					try {
						invoiceDao.updateInvoiceGroup(invoiceGroup);
					} catch (Exception e) {
						e.printStackTrace();
						throw e;
					}
					return;
				}
			}
		}
		Map<String, String> checkPrintParams = new HashMap<String, String>();
		checkPrintParams.put("peor", job.getEorId() + "");
		checkPrintParams.put("pUserId", job.getUserId() + "");
		checkPrintParams.put("pOrderBy", job.getCheckSortOrder());
		if (job.getIsReprintChecks() == 1) {
			checkPrintParams.put("pCheckNumber_from", job.getFirstCheckNumber() + "");
			checkPrintParams.put("pCheckNumber_to", job.getLastCheckNumber() + "");
		} else {
			checkPrintParams.put("pInvoiceGroup_to", job.getInvoiceGroupId() + "");
			checkPrintParams.put("pInvoiceGroup_from", job.getInvoiceGroupId() + "");
			checkPrintParams.put("pPrinter", job.getPrinter().getPrinterName());
			checkNumberDto.setInvoiceGroupId(job.getInvoiceGroupId());
			checkNumberDto.setFirstCheckNumber(job.getFirstCheckNumber());
			checkNumberDto.setNextCheckNumber(job.getFirstCheckNumber());
			checkNumberDto.setLastCheckNumber(job.getLastCheckNumber());
			checkNumberDto.setChecksCount(job.getCountOfChecks());
			checkNumberDto.setCheckSortOrder(job.getCheckSortOrder());
			checkNumberDto = assignCheckNumbers(checkNumberDto);
			
			if (checkNumberDto.getErrorMessage() != null && !checkNumberDto.getErrorMessage().isEmpty()) {
				logger.error(checkNumberDto.getErrorMessage());
				job.setErrorMessage(checkNumberDto.getErrorMessage());
				invoiceGroup.setStatus(InvoiceGroupStatusEnum.Errored.name());
				try {
					invoiceDao.updateInvoiceGroup(invoiceGroup);
				} catch (Exception e) {
					e.printStackTrace();
					throw e;
				}
				return;
			} else {
				invoiceGroup.setIsCheckNumbersAssigned(1);
			} 
		}
		printCheckReport(job, checkPrintParams, checkNumberDto);
		logger.info("printCheckJob - Completed");
	}

	private void printCheckReport(PrintJobDto job, Map<String, String> checkPrintParams, BankCheckNumberDto checkNumberDto) throws Exception {
		logger.info("printCheckReport - Started");
		boolean isErrored = true;
		InvoiceGroup invoiceGroup = invoiceGroupMap.get(job.getInvoiceGroupId());
		for (ReportGroupAutomationDetailDto report : job.getReports()) {
			String fileServerReportPath = environment.getProperty("FILESERVER_RPTPATH");
			fileServerReportPath = fileServerReportPath != null && !fileServerReportPath.isEmpty() ? fileServerReportPath : "/var/reports_pay/";
			String fileServerOutPath = environment.getProperty("FILESERVER_OUTPATH");
			fileServerOutPath = fileServerOutPath != null && !fileServerOutPath.isEmpty() ? fileServerOutPath : "/var/tmp/";
			try {
				if (!"Y".equalsIgnoreCase(environment.getProperty("SKIP_CHECK_PRINT")) && (!checkNumberDto.isNoNewChecksInBatch())) {
					checkPrintParams.put("pPrintCheck", "true");
					File reportFile = buildJasperCheckPDF(report, checkPrintParams, fileServerReportPath, fileServerOutPath);
					PrintJobber printJobber = PrintJobber.getInstance();
					printJobber.printJob(job, reportFile);
					if (job.getPrintStatus() != null && !job.getPrintStatus().equals(PrintStatus.ERRORED)) {
						isErrored = false;
						setChecksPrinted(job);
					}

				} else {
					isErrored = false;
					setChecksPrinted(job);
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
				job.setErrorMessage(e.toString());
				throw new RuntimeException(e);
			} finally {
				PrinterAudit printerAudit = new PrinterAudit();
				printerAudit.setError(isErrored);
				if (isErrored) {
					invoiceGroup.setStatus(InvoiceGroupStatusEnum.Errored.name());
					try {
						if (invoiceGroup.getBankDdId() == null || invoiceGroup.getBankDdId() == 0) {
							invoiceGroup.setBankDdId(null);
						}
						if (invoiceGroup.getBankId() == null || invoiceGroup.getBankId() == 0) {
							invoiceGroup.setBankId(null);
						}
						if (invoiceGroup.getClientId()== null || invoiceGroup.getClientId() == 0) {
							invoiceGroup.setClientId(null);
						}
						if (invoiceGroup.getInvoiceOfficeId() == null || invoiceGroup.getInvoiceOfficeId() == 0) {
							invoiceGroup.setInvoiceOfficeId(null);
						}
						if (invoiceGroup.getOfficeId() == null || invoiceGroup.getOfficeId() == 0) {
							invoiceGroup.setOfficeId(null);
						}
						if (invoiceGroup.getProjectId() == null || invoiceGroup.getProjectId() == 0) {
							invoiceGroup.setProjectId(null);
						}
						if (invoiceGroup.getWcGroupId() == null || invoiceGroup.getWcGroupId() == 0) {
							invoiceGroup.setWcGroupId(null);
						}
						invoiceDao.updateInvoiceGroup(invoiceGroup);
					} catch (Exception e) {
						e.printStackTrace();
					}
					printerAudit.setErrorMessage(job.getErrorMessage());
				}
				// If isReprintchecks the status needs to be changed back to
				// Processed
				else if (job.getIsReprintChecks() == 1) {
					try {
						invoiceGroup.setStatus(InvoiceGroupStatusEnum.Processed.name());
						invoiceDao.updateInvoiceGroup(invoiceGroup);
					} catch (Exception e) {
						e.printStackTrace();
					}
				}

				if (job.getIsReprintChecks() == 1)
					printerAudit.setErrorMessage("REPRINT CHECKS : " + (new Date()).toString() + " " + printerAudit.getErrorMessage());
				printerAudit.setPrinterName(job.getPrinter().getPrinterName());
				printerAudit.setReportAuditId((int) job.getReportAuditId());
				printerAudit.setInvoiceGroupId(job.getInvoiceGroupId());
				printerAudit.setOfficeId((int) job.getOfficeId());
				printerAudit.setFileName("");
				printerAudit.setReportNameId(job.getReportName());
				printerAudit.setReportType(job.getPrintType().name());
				printerAudit.setUpdatedBy((int) job.getUserId());
				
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

	private void setChecksPrinted(PrintJobDto job) throws Exception {
		InvoiceGroup invoiceGroup = invoiceGroupMap.get(job.getInvoiceGroupId());
		invoiceGroup.setIsChecksPrinted(1);
		invoiceGroup.setUpdatedBy((int) job.getUserId());
		invoiceGroup.setUpdatedOn(new Date());
		String currentStatus = invoiceGroup.getStatus();
		if (currentStatus != null && !currentStatus.isEmpty() && currentStatus.equals(InvoiceGroupStatusEnum.Running.name())) {
			invoiceGroup.setStatus(InvoiceGroupStatusEnum.Processed.name());
		}
		if (invoiceGroup.getBankDdId() == null || invoiceGroup.getBankDdId() == 0) {
			invoiceGroup.setBankDdId(null);
		}
		if (invoiceGroup.getBankId() == null || invoiceGroup.getBankId() == 0) {
			invoiceGroup.setBankId(null);
		}
		if (invoiceGroup.getClientId()== null || invoiceGroup.getClientId() == 0) {
			invoiceGroup.setClientId(null);
		}
		if (invoiceGroup.getInvoiceOfficeId() == null || invoiceGroup.getInvoiceOfficeId() == 0) {
			invoiceGroup.setInvoiceOfficeId(null);
		}
		if (invoiceGroup.getOfficeId() == null || invoiceGroup.getOfficeId() == 0) {
			invoiceGroup.setOfficeId(null);
		}
		if (invoiceGroup.getProjectId() == null || invoiceGroup.getProjectId() == 0) {
			invoiceGroup.setProjectId(null);
		}
		if (invoiceGroup.getWcGroupId() == null || invoiceGroup.getWcGroupId() == 0) {
			invoiceGroup.setWcGroupId(null);
		}
		invoiceDao.updateInvoiceGroup(invoiceGroup);
	}

	private File buildJasperCheckPDF(ReportGroupAutomationDetailDto report, Map<String, String> checkPrintParams, String fileServerReportPath, String fileServerOutPath) throws FileNotFoundException {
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
			DataSource dataSource = (DataSource) context.lookup("java:comp/env/jdbc/capspayAdmin");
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
			if (logger.isDebugEnabled()) {
				logger.debug("******************* ReportAutomatedService.buildJasperPDF EVENTS");
			}
		}
		logger.info("buildJasperCheckPDF - Completed");
		return outputFile;
	}

	private BankCheckNumberDto assignCheckNumbers(BankCheckNumberDto checkNumberDto) throws Exception{
		logger.info("assignCheckNumbers - Started");
		PostGtnDto postGtnDto = new PostGtnDto();
		postGtnDto.setInvoiceGroupId(checkNumberDto.getInvoiceGroupId());
		postGtnDto.setIsFinalized(1);
		postGtnDto.setUpdateUser(checkNumberDto.getLockUser());
		postGtnDto.setProcedureReturnCode(0);
		postGtnDto.setErrorMessage("");
		postGtnDto = invoiceDao.runPostGtnByInvoiceGroupId(postGtnDto);
		
		if (postGtnDto.getProcedureReturnCode() < 0) {
			checkNumberDto.setErrorMessage("Post-GTN error : " + postGtnDto.getErrorMessage());
			return checkNumberDto;
		}
		
		int checkNumbersAssigned = checkPrintDao.testCheckNumbersAssigned(checkNumberDto);
		if (checkNumbersAssigned > 0) {
			return checkNumberDto;
		}
		if (checkNumberDto.getChecksCount() > 0) {
			int updated = checkPrintDao.applyCheckNumbersToPaySheet(checkNumberDto);
			if (updated < 1) {
				checkNumberDto.setErrorMessage("Cannot apply check numbers to the Invoice Group Pay-Sheets");
				return checkNumberDto;
			}
			String message = checkPrintDao.checkMissingPaySheetCheckNumbers(checkNumberDto);
			if (message != null && !message.isEmpty()) {
				checkNumberDto.setErrorMessage(message);
				return checkNumberDto;
			}
			message = checkPrintDao.checkMissingPayments(checkNumberDto);
			if (message != null && !message.isEmpty()) {
				checkNumberDto.setErrorMessage(message);
				return checkNumberDto;
			}
			updated = checkPrintDao.applyCheckNumbersToPayments(checkNumberDto);
			if (updated < 1) {
				checkNumberDto.setErrorMessage("Cannot apply check numbers to the Invoice Group Checks");
				return checkNumberDto;
			}
			checkPrintDao.applyMemoLinesToChecks(checkNumberDto);
			updated = checkPrintDao.updateInvoiceGroupBank(checkNumberDto);
			if (updated < 1) {
				checkNumberDto.setErrorMessage("Cannot update Bank Account in the Invoice Group");
				return checkNumberDto;
			}
			
			if (checkNumberDto.getBankId() == null || checkNumberDto.getBankId() == 0) {
				checkNumberDto.setBankId(null);
			}
			checkPrintDao.createCheckNumberAudit(checkNumberDto);
		} else {
			checkNumberDto.setFirstCheckNumber(0);
			checkNumberDto.setLastCheckNumber(0);
			checkNumberDto.setChecksCount(0);
			checkNumberDto.setNoNewChecksInBatch(true);
			return checkNumberDto;
		}
		logger.info("assignCheckNumbers - Completed");
		return checkNumberDto;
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
		return bankCheckNumberDto;
	}

	private void setJobStatus(List<PrintJobDto> jobs, InvoiceGroupStatusEnum status) {
		for (PrintJobDto job : jobs) {
			long invoiceGroupId = job.getInvoiceGroupId();
			setInvoiceGroupStatus(invoiceGroupId, status);
		}
	}

	private void setInvoiceGroupStatus(long invoiceGroupId, InvoiceGroupStatusEnum status) {
		InvoiceGroup invoiceGroup = invoiceGroupMap.get(invoiceGroupId);
		String currentStatus = invoiceGroup.getStatus();
		if (StringUtils.isNotBlank(currentStatus) && currentStatus.equals(GtnConstants.RUNNING)) {
			invoiceGroup.setStatus(status.name());
			try {
				if (invoiceGroup.getBankDdId() == null || invoiceGroup.getBankDdId() == 0) {
					invoiceGroup.setBankDdId(null);
				}
				if (invoiceGroup.getBankId() == null || invoiceGroup.getBankId() == 0) {
					invoiceGroup.setBankId(null);
				}
				if (invoiceGroup.getClientId()== null || invoiceGroup.getClientId() == 0) {
					invoiceGroup.setClientId(null);
				}
				if (invoiceGroup.getInvoiceOfficeId() == null || invoiceGroup.getInvoiceOfficeId() == 0) {
					invoiceGroup.setInvoiceOfficeId(null);
				}
				if (invoiceGroup.getOfficeId() == null || invoiceGroup.getOfficeId() == 0) {
					invoiceGroup.setOfficeId(null);
				}
				if (invoiceGroup.getProjectId() == null || invoiceGroup.getProjectId() == 0) {
					invoiceGroup.setProjectId(null);
				}
				if (invoiceGroup.getWcGroupId() == null || invoiceGroup.getWcGroupId() == 0) {
					invoiceGroup.setWcGroupId(null);
				}
				invoiceGroup = invoiceDao.updateInvoiceGroup(invoiceGroup);
			} catch (Exception e) {
				logger.error(e.getLocalizedMessage());
				e.printStackTrace();
			}
		}
	}

	private BankCheckNumberDto lockBankCheckNumber(PrintJobDto printJob) {
		logger.info("lockBankCheckNumber - Started");
		long lockNumber = new Date().getTime();
		BankCheckNumberDto checkNumber = new BankCheckNumberDto();
		checkNumber.setLockNumber(lockNumber);
		checkNumber.setLockUser((int) printJob.getUserId());
		checkNumber.setBankId(printJob.getBankId());
		int updatedRows = 0;
		for (int i = 0; i < 30 && updatedRows < 1; i++) {
			updatedRows = checkPrintDao.lockCheckNumberForBank(checkNumber);
			try {
				Thread.sleep(500);
			} catch (InterruptedException e) {
			}
		}
		if (updatedRows == 1) {
			checkNumber.setOk(true);
		} else {
			checkNumber.setErrorMessage("Cannot lock the Bank Check number");
		}
		logger.info("lockBankCheckNumber - Completed");
		return checkNumber;
	}
}
