package com.capspay.service.gtn.impl;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.util.ArrayList;
import java.util.Date;
import java.util.List;

import org.apache.commons.beanutils.BeanUtils;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.eor.InvoiceDao;
import com.capspay.dao.gtn.CheckPrintDao;
import com.capspay.dao.projects.ReportGroupDetailProjectDao;
import com.capspay.dto.eor.InvoiceGroupDto;
import com.capspay.dto.gtn.BankCheckNumberDto;
import com.capspay.dto.gtn.PrintJobDto;
import com.capspay.dto.projects.ReportGroupAutomationDetailDto;
import com.capspay.model.gtn.InvoiceGroup;
import com.capspay.service.gtn.GtnCheckPrintService;
import com.capspay.utils.InvoiceGroupStatusEnum;
import com.capspay.utils.PrintType;

@Service(value = "gtnCheckPrintService")
@Transactional
public class GtnCheckPrintServiceImpl implements GtnCheckPrintService {

	private static final Logger logger = LoggerFactory.getLogger(GtnCheckPrintServiceImpl.class);

	@Autowired
	InvoiceDao invoiceDao;

	@Autowired
	ReportGroupDetailProjectDao reportGroupDetailProjectDao;

	@Autowired
	CheckPrintDao checkPrintDao;

	@Override
	public List<PrintJobDto> printChecks(List<PrintJobDto> jobs) {
		long lastProjectId = 0;
		List<PrintJobDto> processedJobs = new ArrayList<PrintJobDto>();
		List<ReportGroupAutomationDetailDto> checkReports = new ArrayList<ReportGroupAutomationDetailDto>();
		boolean isReprintChecks = false;
		BankCheckNumberDto checkNumber = null;
		BigDecimal totalNetAmount = new BigDecimal("0.00");
		totalNetAmount.setScale(2, RoundingMode.HALF_UP);
		for (PrintJobDto job : jobs) {
			if (job.getPrintType().equals(PrintType.CHECK)) {
				long invoiceGroupId = job.getInvoiceGroupId();
				InvoiceGroupDto invoiceGroupDto = invoiceDao.getInvoiceGroupById(invoiceGroupId);
				String status = invoiceGroupDto.getStatus();
				if (status != null && !status.isEmpty() && (status.equals(InvoiceGroupStatusEnum.Running.name()) || status.equals(InvoiceGroupStatusEnum.Errored.name()))) {
					String errorMessage = "Invoice Group is " + status + " and Checks can not be printed at this time.";
					job.setErrorMessage(errorMessage);
					logger.error(errorMessage);
					processedJobs.add(job);
					continue;
				}
				long projectId = job.getProjectId();
				if (lastProjectId != projectId) {
					lastProjectId = projectId;
					Long reportGroupId = invoiceDao.getReportGroupByProjectId(projectId);
					if (reportGroupId == null) {
						String errorMessage = "ERROR: Print Checks on Invoice Group " + invoiceGroupId + " has failed.  No Report Group found!";
						job.setErrorMessage(errorMessage);
						logger.error(errorMessage);
						processedJobs.add(job);
						continue;
					} else {
						job.setReportGroupId(reportGroupId);
					}
					List<ReportGroupAutomationDetailDto> automatedReports = reportGroupDetailProjectDao.getReportGroupAutomationDetailList(projectId, reportGroupId);
					checkReports = new ArrayList<ReportGroupAutomationDetailDto>();
					for (ReportGroupAutomationDetailDto report : automatedReports) {
						if (report.isCheck()) {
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
				InvoiceGroup invoiceGroup = new InvoiceGroup();
				try {
					BeanUtils.copyProperties(invoiceGroup, invoiceGroupDto);
					invoiceGroup = invoiceDao.updateInvoiceGroup(invoiceGroup);
					BeanUtils.copyProperties(invoiceGroupDto, invoiceGroup);
				} catch (Exception e) {
					e.printStackTrace();
					String errorMessage = "InvoiceGroupStatus could not be updated to 'Running'. Please refresh your list and resubmit.";
					job.setErrorMessage(errorMessage);
					processedJobs.add(job);
					continue;
				}
				if (job.isReprintChecks()) {
					isReprintChecks = true;
				}
			}
		}

		jobs.removeAll(processedJobs);
		if (!isReprintChecks) {
			try {
				checkNumber = lockBankCheckNumber(jobs.get(0));
				if (!checkNumber.isOk()) {
					logger.error(checkNumber.getErrorMessage());
					jobs.get(0).setErrorMessage(checkNumber.getErrorMessage());
					setJobStatusToProcessed(jobs);
					processedJobs.add(jobs.get(0));
					return processedJobs;
				} else {
					checkNumber = getNextBankCheckNumber(checkNumber);
					if (checkNumber.getErrorMessage() != null) {
						jobs.get(0).setErrorMessage(checkNumber.getErrorMessage());
						processedJobs.add(jobs.get(0));
						return processedJobs;
					}
				}
				for (PrintJobDto job : jobs) {
					checkNumber.setInvoiceGroupId(job.getInvoiceGroupId());
					if (countChecks(checkNumber)) {
						job.setCountOfChecks(checkNumber.getChecksCount());
						job.setFirstCheckNumber(checkNumber.getNextCheckNumber());
						checkNumber.setNextCheckNumber(checkNumber.getNextCheckNumber() + checkNumber.getChecksCount());
						job.setLastCheckNumber(checkNumber.getNextCheckNumber() - 1);
						job.setSumNetAmount(checkNumber.getSumNetAmount());
						totalNetAmount = totalNetAmount.add(new BigDecimal(checkNumber.getSumNetAmount()));
					} else {
						job.setErrorMessage(checkNumber.getErrorMessage());
						logger.error("Error for Invoice Group " + job.getInvoiceGroupId() + ". " + checkNumber.getErrorMessage());
						processedJobs.add(job);
						return processedJobs;
					}
				}
				if(checkPrintDao.updateBankNextCheckNumber(checkNumber) != 1){
					String errorMessage = "Cannot update the Next Check number for the Bank";
					jobs.get(0).setErrorMessage(errorMessage);
					logger.error(errorMessage);
					processedJobs.add(jobs.get(0));
					return processedJobs;
				}
			} catch (Exception e) {
				e.printStackTrace();
				logger.error(e.getLocalizedMessage());
				jobs.get(0).setErrorMessage("Error: " + e.getLocalizedMessage());
				processedJobs.add(jobs.get(0));
				return processedJobs;
			} finally {
				if (checkNumber != null && checkNumber.getLockNumber() != 0) {
					checkPrintDao.unLockBankCheckNumber(checkNumber);
				}
			}
		}
		return null;
	}

	private boolean countChecks(BankCheckNumberDto checkNumber) {
		BankCheckNumberDto checkCount = checkPrintDao.countChecks(checkNumber);
		if (checkCount != null) {
			checkNumber.setChecksCount(checkCount.getChecksCount());
			checkNumber.setSumNetAmount(checkCount.getSumNetAmount());
			return true;
		} else {
			checkNumber.setErrorMessage("Cannot count the checks for the invoice group");
			return false;
		}
	}

	private BankCheckNumberDto getNextBankCheckNumber(BankCheckNumberDto bankCheckNumber) {
		BankCheckNumberDto checkNumber = checkPrintDao.getNextBankCheckNumber(bankCheckNumber);
		if (checkNumber == null) {
			bankCheckNumber.setErrorMessage("Cannot read the next check number for the bank");
		}
		bankCheckNumber.setNextCheckNumber(checkNumber.getNextCheckNumber());
		bankCheckNumber.setLockNumber(checkNumber.getLockNumber());
		bankCheckNumber.setLockUser(checkNumber.getLockUser());
		return bankCheckNumber;
	}

	private void setJobStatusToProcessed(List<PrintJobDto> jobs) {
		for (PrintJobDto job : jobs) {
			long invoiceGroupId = job.getInvoiceGroupId();
			setInvoiceGroupStatusToProcessed(invoiceGroupId);
		}
	}

	private void setInvoiceGroupStatusToProcessed(long invoiceGroupId) {
		InvoiceGroupDto invoiceGroupDto = invoiceDao.getInvoiceGroupById(invoiceGroupId);
		String status = invoiceGroupDto.getStatus();
		if (status != null && !status.isEmpty() && status.equals(InvoiceGroupStatusEnum.Running.name())) {
			invoiceGroupDto.setStatus(InvoiceGroupStatusEnum.Processed.name());
			InvoiceGroup invoiceGroup = new InvoiceGroup();
			try {
				BeanUtils.copyProperties(invoiceGroup, invoiceGroupDto);
				invoiceGroup = invoiceDao.updateInvoiceGroup(invoiceGroup);
				BeanUtils.copyProperties(invoiceGroupDto, invoiceGroup);
			} catch (Exception e) {
				logger.error(e.getLocalizedMessage());
				e.printStackTrace();
			}
		}
	}

	private BankCheckNumberDto lockBankCheckNumber(PrintJobDto printJob) {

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
		return checkNumber;
	}

}
