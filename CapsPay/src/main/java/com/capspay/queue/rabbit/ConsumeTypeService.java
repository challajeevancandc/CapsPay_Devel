package com.capspay.queue.rabbit;

import static com.capspay.utils.GtnConstants.PROCESSED;
import static com.capspay.utils.GtnConstants.RUNNING;

import java.util.List;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dto.eor.PreInvoiceAuditDto;
import com.capspay.dto.eor.PreInvoiceBatchDataVO;
import com.capspay.dto.gtn.PrintJobDto;
import com.capspay.service.eor.PreInvoiceAuditService;
import com.capspay.service.gtn.GtnCheckPrintService;
import com.capspay.service.gtn.GtnService;
import com.capspay.service.reports.SubmitReportService;
import com.capspay.utils.ApplicationConstants;
import com.fasterxml.jackson.core.type.TypeReference;
import com.fasterxml.jackson.databind.ObjectMapper;

@Service
public class ConsumeTypeService {

	@Autowired
	PreInvoiceAuditService preInvoiceAuditService;

	@Autowired
	GtnService gtnService;

	@Autowired
	SubmitReportService submitReportService;

	@Autowired
	GtnCheckPrintService gtnCheckPrintService;


	public void processConsumerByType(String type, String str)throws Exception {
		ObjectMapper mapper = new ObjectMapper();
		if(type == null) {
			return ;
		} else if(type.equals(ApplicationConstants.QUEUE_TYPE_GTN)) {
			PreInvoiceBatchDataVO preInvoiceBatchDataVO = mapper.readValue(str, PreInvoiceBatchDataVO.class);
			int isPensionAdjustment = preInvoiceBatchDataVO.getIsPensionAdjustment();
			preInvoiceAuditService.runAfterGtnProcessFromConsumer(preInvoiceBatchDataVO.getBatchInfo(), preInvoiceBatchDataVO.getResult(), preInvoiceBatchDataVO.getUpdatedUser());
			this.runInvoice(preInvoiceBatchDataVO.getBatchInfo().getBatchId(), preInvoiceBatchDataVO.getResult(), isPensionAdjustment);
		} else if(type.equals(ApplicationConstants.QUEUE_TYPE_INVOICE)) {

		} else if(type.equals(ApplicationConstants.QUEUE_TYPE_RPT)) {
			PreInvoiceAuditDto preInvoice = mapper.readValue(str, PreInvoiceAuditDto.class) ;
			preInvoice = submitReportService.generateReports(preInvoice, false);
		} else if(type.equals(ApplicationConstants.QUEUE_TYPE_CHKPRINT)) {
			List<PrintJobDto> printJobs = mapper.readValue(str, new TypeReference<List<PrintJobDto>>() {}) ;
			gtnCheckPrintService.printChecksFromQueue(printJobs);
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

}
