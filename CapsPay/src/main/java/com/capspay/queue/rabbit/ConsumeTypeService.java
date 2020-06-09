package com.capspay.queue.rabbit;

import static com.capspay.utils.ApplicationConstants.EMPTY_STRING;
import static com.capspay.utils.GtnConstants.PROCESSED;
import static com.capspay.utils.GtnConstants.RUNNING;

import java.util.ArrayList;
import java.util.List;

import org.apache.commons.lang.StringUtils;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.security.UserDao;
import com.capspay.dto.eor.PreInvoiceAuditDto;
import com.capspay.dto.eor.PreInvoiceBatchDataVO;
import com.capspay.dto.gtn.PrintJobDto;
import com.capspay.model.security.User;
import com.capspay.service.eor.PreInvoiceAuditService;
import com.capspay.service.gtn.GtnCheckPrintService;
import com.capspay.service.gtn.GtnService;
import com.capspay.service.reports.SubmitReportService;
import com.capspay.utils.ApplicationConstants;
import com.capspay.utils.EmailService;
import com.capspay.utils.GtnConstants;
import com.capspay.utils.PrintType;
import com.fasterxml.jackson.core.type.TypeReference;
import com.fasterxml.jackson.databind.ObjectMapper;

@Service
public class ConsumeTypeService {

	private static final Logger logger = LoggerFactory.getLogger(ConsumeTypeService.class);

	@Autowired
	PreInvoiceAuditService preInvoiceAuditService;

	@Autowired
	GtnService gtnService;

	@Autowired
	SubmitReportService submitReportService;

	@Autowired
	GtnCheckPrintService gtnCheckPrintService;


	@Autowired
	private GtnCheckPrintService checkPrintService;
	
	@Autowired
	EmailService emailService;
	
	@Autowired
	UserDao userDao;



	public void processConsumerByType(String type, String str)throws Exception {
		ObjectMapper mapper = new ObjectMapper();
		if(type == null) {
			return ;
		} else if(type.equals(ApplicationConstants.QUEUE_TYPE_GTN)) {
			PreInvoiceBatchDataVO preInvoiceBatchDataVO = mapper.readValue(str, PreInvoiceBatchDataVO.class);
			int isPensionAdjustment = preInvoiceBatchDataVO.getIsPensionAdjustment();
			preInvoiceAuditService.runAfterGtnProcessFromConsumer(preInvoiceBatchDataVO.getBatchInfo(), preInvoiceBatchDataVO.getResult(), preInvoiceBatchDataVO.getUpdatedUser());
			this.runInvoice(preInvoiceBatchDataVO.getBatchInfo().getBatchId(), preInvoiceBatchDataVO.getResult(), isPensionAdjustment);
			User user = userDao.loadUserById(preInvoiceBatchDataVO.getUpdatedUser());
			emailService.sendEmail(user.getEmail(), null, "Pre-invoice for Invoice Group # "+ preInvoiceBatchDataVO.getResult().getInvoiceGroupId(), "Preinvoice completed for invoice group " + preInvoiceBatchDataVO.getResult().getInvoiceGroupId());
		} else if(type.equals(ApplicationConstants.QUEUE_TYPE_INVOICE)) {
			PreInvoiceAuditDto preInvoiceAuditDto = mapper.readValue(str, PreInvoiceAuditDto.class);
			preInvoiceAuditService.runInvoiceFromQueue(preInvoiceAuditDto.getClientId(), preInvoiceAuditDto.getInvoiceGroupId(), preInvoiceAuditDto.getEorId(), preInvoiceAuditDto.getUpdateUser(), preInvoiceAuditDto.getPayDate());
			User user = userDao.loadUserById(preInvoiceAuditDto.getUpdateUser());
			emailService.sendEmail(user.getEmail(), null, "Invoice for Invoice Group # "+preInvoiceAuditDto.getInvoiceGroupId(), "Invoice completed for invoice group " + preInvoiceAuditDto.getInvoiceGroupId());
		} else if(type.equals(ApplicationConstants.QUEUE_TYPE_RPT)) {
			PreInvoiceAuditDto preInvoice = mapper.readValue(str, PreInvoiceAuditDto.class) ;
			submitReportService.updateBatchInvoiceOffice(preInvoice.getInvoiceGroupId());
			preInvoice = submitReportService.generateReports(preInvoice, preInvoice.isAutomated());
			//User user = userDao.loadUserById(preInvoice.getUpdateUser());
			//emailService.sendEmail(user.getEmail(), null, "CapsPay Message", " Report generation processed for " + preInvoice.getInvoiceGroupId());
		} else if(type.equals(ApplicationConstants.QUEUE_TYPE_CHKPRINT)) {
			List<PrintJobDto> printJobs = mapper.readValue(str, new TypeReference<List<PrintJobDto>>() {}) ;
			this.printChecks(printJobs);
		} else if(type.equals(ApplicationConstants.QUEUE_TYPE_RERUNGTN)) {
			PreInvoiceAuditDto invoiceGroupDto = mapper.readValue(str, PreInvoiceAuditDto.class);
			preInvoiceAuditService.performRerunGtnProcessFromQueue(invoiceGroupDto.getClientId(), invoiceGroupDto.getInvoiceGroupId(), invoiceGroupDto.getEorId(), invoiceGroupDto.getUpdateUser(), invoiceGroupDto.getDate(), invoiceGroupDto.getBatchList(), invoiceGroupDto.getInvoiceList());
			User user = userDao.loadUserById(invoiceGroupDto.getUpdateUser());
			emailService.sendEmail(user.getEmail(), null, "Pre-invoice for Invoice Group # "+invoiceGroupDto.getInvoiceGroupId(), " Rerun invoice processed for " + invoiceGroupDto.getInvoiceGroupId());
		} else {

		}

	}

	private void runInvoice(Long batchId, PreInvoiceAuditDto preInvoice, int isPensionAdjustment) throws Exception {
		Integer updateUser = preInvoice.getUpdateUser();
		if(isPensionAdjustment == 1) {
			preInvoice.setUserId(updateUser.toString());
			preInvoice.setInvoiceGroupStatus(RUNNING);
			preInvoice.setStatus(RUNNING);

			//Process Pension Adjustment Payments and Taxes
			gtnService.processPensionAdjustments(preInvoice.getInvoiceGroupId(), preInvoice.getPayDate(), updateUser);

			//update Invoice group Status as finalized
			gtnService.updateInvoiceGroupStatus(preInvoice.getInvoiceGroupId(), updateUser, preInvoice.getPayDate(), preInvoice.getStatus(), 1);

			// generate reports 
			preInvoice = submitReportService.generateReports(preInvoice, true);
			preInvoice.setStatus(PROCESSED);
			if (preInvoice.getStatus().equals(PROCESSED)) {
				gtnService.updateFirstPreInvoicedDateByInvoiceGroupId(preInvoice.getInvoiceGroupId());
			}
			preInvoice.setIsFinalized(1);
		}
	}

	private void printChecks(List<PrintJobDto> printJobs) throws Exception {

		List<Long> invoiceGroupIds = new ArrayList<Long>();
		StringBuilder duplicateCheckNumberErrorMessage = new StringBuilder();

		for (PrintJobDto printJobDto : printJobs) {
			printJobDto.setPrintType(PrintType.CHECK);
			invoiceGroupIds.add(printJobDto.getInvoiceGroupId());
		}
		checkPrintService.updateChecksPrintedDate(invoiceGroupIds);
		printJobs = checkPrintService.printChecks(printJobs);
		logger.info("Re-generating Reports after checks printed");
		int count = 0;
		int copies = 0;
		String msg= "";
		for (PrintJobDto job : printJobs) {
			if(job.getErrorMessage() == null) {
				msg += "Check Print has been submitted for " + job.getCountOfChecks() 
				+ " Check(s): " + job.getFirstCheckNumber() + " through "
				+ job.getLastCheckNumber() + " for Invoice Group #" 
				+ job.getInvoiceGroupId() + " \n";
				count = job.getCountOfChecks();
				copies = job.getCopies();
			}
			if (job.getIsReprintChecks() != 1 && StringUtils.isBlank(job.getErrorMessage())) {
				PreInvoiceAuditDto invoiceData = new PreInvoiceAuditDto();
				invoiceData.setInvoiceGroupId(job.getInvoiceGroupId());
				invoiceData.setInvoiceGroupStatus(GtnConstants.PROCESSED);
				invoiceData.setReportGroupId((int) job.getReportGroupId());
				invoiceData.setProjectId(job.getProjectId());
				invoiceData.setIsCheckReissue(job.getCheckReissue());
				invoiceData.setUserId(job.getUserId() + EMPTY_STRING);
				invoiceData.setEorId((int) job.getEorId());
				try {
					submitReportService.updateBatchInvoiceOffice(invoiceData.getInvoiceGroupId());
					submitReportService.generateReports(invoiceData, true);
					submitReportService.updateDDEffectiveDateInInvoiceGroup(job.getInvoiceGroupId());
				} catch (Exception e) {
					e.printStackTrace();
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

		if(printJobs != null && printJobs.size() > 0) {
			User user = userDao.loadUserById(printJobs.get(0).getUserId());
			String message = msg + "A total of " + count + " Checks have been printed for " + copies + " Invoice Groups, check numbers " + printJobs.get(0).getFirstCheckNumber() + " through " + printJobs.get(printJobs.size()-1).getLastCheckNumber() + " for a total value of " + printJobs.get(0).getTotalNetAmount();
			emailService.sendEmail(user.getEmail(), null, "Checks print for Invoice Group #"+printJobs.get(0).getInvoiceGroupId(), message);
		}
	}

}
