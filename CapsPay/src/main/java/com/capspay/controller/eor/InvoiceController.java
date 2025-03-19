package com.capspay.controller.eor;

import static com.capspay.utils.GtnConstants.ERRORED;
import static com.capspay.utils.GtnConstants.PENSION_BATCH;
import static com.capspay.utils.GtnConstants.PROCESSED;
import static com.capspay.utils.GtnConstants.RUNNING;

import java.text.DateFormat;
import java.text.SimpleDateFormat;
import java.util.*;
import java.util.concurrent.CompletableFuture;
import java.util.stream.Collectors;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import com.capspay.controller.reports.SubmitReportController;
import com.capspay.dao.common.CommonDao;
import com.capspay.dao.common.PayrollModificationsNotifierDao;
import com.capspay.dao.eor.InvoiceDao;
import com.capspay.dao.eor.PreInvoiceAuditDao;
import com.capspay.dao.projects.BatchDao;
import com.capspay.dto.eor.InvoiceGroupDataDto;
import com.capspay.dto.eor.InvoiceGroupStatusDto;
import com.capspay.dto.eor.SubmitReportDataDto;
import com.capspay.dto.gtn.PrintJobDto;
import com.capspay.dto.reports.ReportParamSubmitReport;
import com.capspay.dto.timecard.TimecardPaidGrossHeaderDto;
import com.capspay.queue.CommonProducer;
import com.capspay.queue.Priority;
import com.capspay.service.eor.PreInvoiceAuditService;
import com.capspay.utils.ApplicationConstants;
import com.capspay.utils.CommonUtil;
import com.fasterxml.jackson.core.JsonProcessingException;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.context.annotation.Lazy;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.multipart.MultipartFile;

import com.capspay.dao.eor.UploadAPIDao;
import com.capspay.controller.ErrorHandlingController;
import com.capspay.dto.eor.InvoiceGroupDto;
import com.capspay.dto.eor.PreInvoiceAuditDto;
import com.capspay.dto.eor.UnfinalizeInvoiceDto;
import com.capspay.dto.gtn.PostGtnDto;
import com.capspay.dto.setup.InvoiceDataVO;
import com.capspay.model.gtn.UploadFileDetails;
import com.capspay.quartz.schedule.UploadAPIService;
import com.capspay.quartz.schedule.vo.FileDataVO;
import com.capspay.service.eor.InvoiceBalanceService;
import com.capspay.service.eor.InvoicePacketService;
import com.capspay.service.eor.InvoiceService;
import com.capspay.service.gtn.GtnCalculationService;
import com.capspay.utils.EmailService;
import com.capspay.utils.FileUploadDestinationEnum;
import com.capspay.utils.ResponseList;
import com.fasterxml.jackson.core.type.TypeReference;

@RestController
public class InvoiceController extends ErrorHandlingController {

	private static final Logger logger = LoggerFactory.getLogger(InvoiceController.class);

	@Autowired
	InvoiceService invoiceService;

	@Autowired
	GtnCalculationService gtnCalculationService;

	@Autowired
	InvoiceBalanceService invoiceBalanceService;
	
	@Autowired
	EmailService emailService;
	
	@Autowired
	UploadAPIService uploadAPIService;
	
	@Autowired
	InvoicePacketService invoicePacketService;
	
	@Autowired
	UploadAPIDao uploadAPIDao;

	@Autowired
	BatchDao batchDao;

	@Autowired
	PayrollModificationsNotifierDao payrollModificationsNotifierDao;

	@Autowired
	SubmitReportController submitReportController;

	@Autowired
	InvoiceDao invoiceDao;

	@Autowired
	@Lazy
	@Qualifier("snsSendMessage")
	CommonProducer gtnProducer;

	@Autowired
	PreInvoiceAuditDao preInvoiceAuditDao;

	@Autowired
	CommonDao commonDao;

	@Autowired
	PreInvoiceAuditService preInvoiceAuditService;
	
	@RequestMapping(value = "/invoiceController/getInvoiceList", method = RequestMethod.GET,headers = "Accept=application/json")
	@ResponseBody
	public ResponseList<List<PreInvoiceAuditDto>> getInvoiceList(Integer eorId, Long invoiceGroupId, Long invoiceNumber, Long batchId, Integer officeId, Integer clientId, Integer projectId, String batchType, String status, Integer showActive, Integer showAutoMode, Integer loginUserId, String searchStartDate, String searchEndDate, Integer startIndex, Integer pageSize) throws Exception {
		logger.info("InvoiceController -> getInvoiceList - START");
		batchType = escapeHtml(batchType);
		status = escapeHtml(status);
		searchStartDate = escapeHtml(searchStartDate);
		searchEndDate = escapeHtml(searchEndDate);
		List<PreInvoiceAuditDto> invoiceList = invoiceService.getInvoiceList(eorId, invoiceGroupId, invoiceNumber, batchId, officeId, clientId, projectId, batchType, status, showActive, showAutoMode, loginUserId, searchStartDate, searchEndDate, startIndex, pageSize, 0);
		int totalRecords = 0;
		if (invoiceList != null && !invoiceList.isEmpty()) {
			totalRecords = invoiceList.get(0).getTotalCount();
		}
		ResponseList<List<PreInvoiceAuditDto>> response = new ResponseList<List<PreInvoiceAuditDto>>(invoiceList, totalRecords, true);
		logger.info("InvoiceController -> getInvoiceList - END");
		//response.getData().get(0).getIsReadyToPrint();
		return response;
	}

	@RequestMapping(value = "/invoiceController/unFinalizeInvoice", method = RequestMethod.POST, headers = "Accept=application/json")
	@ResponseBody
	public Integer unFinalizeInvoice(@RequestBody List<UnfinalizeInvoiceDto> unfinalizeInvoiceList, boolean isAdmin) throws Exception {
		logger.info("InvoiceController -> unFinalizeInvoice");
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		List<String> invoiceGroupIdsChk = new ArrayList<String>();
		unfinalizeInvoiceList = encodeClassList( new TypeReference<List<UnfinalizeInvoiceDto>>() {}, unfinalizeInvoiceList);
		Integer result =0;
		String errorMessage = "";
		int invoiceGroupHasConcurrencyIssues = 0;
		for (UnfinalizeInvoiceDto unfinalizeInvoiceDto : unfinalizeInvoiceList) {
			List<InvoiceGroupStatusDto> invoiceStatuses = preInvoiceAuditService.checkForPrintCheckStatus(unfinalizeInvoiceDto.getInvoiceGroupId().toString());
			List<InvoiceGroupStatusDto> savedInvoiceGroups =
					invoiceStatuses.stream().
							filter(invoiceStatus -> invoiceStatus.getIsCheckPrinted() == 1 && invoiceStatus.getIsFinalized() == 1)
							.collect(Collectors.toList());
			if (savedInvoiceGroups.size() > 0 && "Processed".equalsIgnoreCase(unfinalizeInvoiceDto.getInvoiceGroupStatus())) {
				errorMessage = "Invoice Group " + unfinalizeInvoiceDto.getInvoiceGroupId() + " has status Processed-CP(H), Refreshing the screen";
				invoiceGroupHasConcurrencyIssues = 1;
				break;
			}
		}

		if (invoiceGroupHasConcurrencyIssues == 1) {
			throw new Exception(errorMessage);
		}

		result = invoiceService.unFinalizeInvoice(unfinalizeInvoiceList, isAdmin);

		//Unconsolidating Pension Only Batches
		for (UnfinalizeInvoiceDto invoice : unfinalizeInvoiceList) {
			if(PENSION_BATCH.equalsIgnoreCase(CommonUtil.nullCheck(invoice.getBatchType()))){
				try{
					preInvoiceAuditDao.unConsolidateInvoiceGroup(invoice.getInvoiceGroupId(),invoice.getUserId(),0);
				}catch (Exception ex){
					commonDao.saveAPILog(methodName, "unConsolidate",  "Unconsildating failed for invoice group  "+invoice.getInvoiceGroupId(),invoice.getUserId()+"");
				}
			}
		}

		return result;
	}

	@RequestMapping(value = "/invoiceController/updateInvoiceGroupOnHold", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	Integer updateInvoiceGroupOnHold(@RequestParam String invoiceGroupIds, @RequestParam Integer isOnHold, @RequestParam Integer updatedBy) throws Exception {
		logger.info("InvoiceController -> updateInvoiceGroupOnHold");
		invoiceGroupIds = escapeHtml(invoiceGroupIds);
		int result = invoiceService.updateInvoiceGroupOnHold(invoiceGroupIds, isOnHold);
		SubmitReportDataDto submitReportDataDto = new SubmitReportDataDto();
		submitReportDataDto.setUpdatedBy(updatedBy);
		submitReportDataDto.setInvoiceGroupIds(invoiceGroupIds);
		submitReportDataDto.setSource("releaseHold");
		submitReportDataDto = encodeClass(SubmitReportDataDto.class, submitReportDataDto);
		logger.info("Before Send To Queue Invoice GroupIds " +invoiceGroupIds);
		boolean status = gtnProducer.sendToQueue(CommonUtil.convertObjectToStr(submitReportDataDto), ApplicationConstants.QUEUE_TYPE_SUBMIT_REPORT, Priority.HIGH, invoiceGroupIds, invoiceGroupIds);
		logger.info("After Send To Queue Invoice GroupIds: " +invoiceGroupIds);
		List<Long> igs = Arrays.stream(invoiceGroupIds.split(","))
				.map(Long::parseLong)
				.collect(Collectors.toList());

		for (Long ig : igs) {
			Map<String, Object> input = new HashMap<String, Object>();
			input.put("invoiceGroupId", ig);
			input.put("action", "Update");
			CompletableFuture.runAsync(() -> {
				try {
					payrollModificationsNotifierDao.payrollModificationsNotifier(input);
				} catch (Exception e) {
					logger.error("Notifications exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method : " + e.getStackTrace()[1].getMethodName() + " : " + e.getMessage());
				}
			});
		}

		return result;
	}

	@RequestMapping(value = "/invoiceController/updateAchDebit", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	void updateAchDebit(@RequestParam Long invoiceGroupId) throws Exception {
		logger.info("InvoiceController -> updateAchDebit");
		invoiceService.updateAchDebit(invoiceGroupId, 1);
	}
	@RequestMapping(value = "/invoiceController/updateAchDebitUnclick", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	void updateAchDebitUnclick(@RequestParam Long invoiceGroupId) throws Exception {
		logger.info("InvoiceController -> updateAchDebitUnclick");
		InvoiceGroupDto dto = gtnCalculationService.getInvoiceGroupById(invoiceGroupId);
		if(dto.getIsSentToAccounting() == 1 
				|| (dto.getIsInvoiceLockedForACHDebit() != null
				&& dto.getIsInvoiceLockedForACHDebit() == 1 )) {
			throw new Exception("Unclick COD fail");
		}
		
		invoiceService.updateAchDebit(invoiceGroupId, 0);
	}

	@RequestMapping(value = "/invoiceController/remapFringes", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	PostGtnDto remapFringes(@RequestParam Long invoiceGroupId, @RequestParam Integer updateUser) throws Exception {
		logger.info("InvoiceController -> remapFringes");
		PostGtnDto postGtnDto = new PostGtnDto();
		gtnCalculationService.updateInvoiceGroupStatus(invoiceGroupId, RUNNING);

		//Remap Fringe TK values
		postGtnDto = invoiceService.remapFringes(invoiceGroupId, updateUser);

		if (postGtnDto.getProcedureReturnCode() < 0) {
			gtnCalculationService.updateInvoiceGroupStatus(invoiceGroupId, ERRORED);
		} else {
			gtnCalculationService.updateInvoiceGroupStatus(invoiceGroupId, PROCESSED);
		}

		return postGtnDto;
	}

	@RequestMapping(value = "/invoiceController/checkACHDebitToConfirmOrNot", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	String checkACHDebitToConfirmOrNot(@RequestParam String invoiceGroupIds) throws Exception {
		logger.info("InvoiceController -> checkACHDebitConfirmForSelectedInvoices");
		invoiceGroupIds = escapeHtml(invoiceGroupIds);
		return invoiceService.checkACHDebitToConfirmOrNot(invoiceGroupIds);
	}

	@RequestMapping(value = "/invoiceController/addDDEffectiveDate", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	String addDDEffectiveDate(@RequestParam("ddEffectiveDate") String ddEffectiveDate,  @RequestParam("invoiceGroups") String invoiceGroupIds, @RequestParam("userId") Integer userId) throws Exception {
		logger.info("InvoiceController -> checkACHDebitConfirmForSelectedInvoices");
		if (invoiceGroupIds == null) {
			throw new Exception("Invoice id is required");
		}
		if (ddEffectiveDate == null) {
			throw new Exception("DD Effective Date id is required");
		}

		DateFormat formatter = new SimpleDateFormat("yyyy-MM-dd");
		Date date = formatter.parse(ddEffectiveDate);
		this.validateDate(date);
		List<String> invoice = invoiceService.getInvoiceGroupByInvoiceGroupID(invoiceGroupIds);
		if (invoice == null) {
			throw new Exception("No Invoice found with given id");
		}
		invoiceService.updateInvoiceGroup(invoiceGroupIds, date, userId);
		return "Success";
	}
	@RequestMapping(value = "/invoiceController/uploadInvoiceFile", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	Object uploadInvoiceFile(@RequestParam("file") MultipartFile file, HttpServletResponse response, @RequestParam("invoiceGroupId") Integer invoiceGroupId, @RequestParam("createdBy") Integer createdBy) throws Exception {
		logger.info("InvoiceController -> uploadInvoiceFile");
		String fileRefId = invoiceService.getFileRefIdByInvoiceGroupID(invoiceGroupId);
		if(invoiceGroupId == null) {
			throw new Exception("Invalid request");
		}
		
		try {
			if(fileRefId == null) {
				List<PreInvoiceAuditDto> preInvoiceAuditDtos = invoiceService.getInvoiceList(null, invoiceGroupId.longValue(), 
						null, null,null, null, null, null,
						null, 0, 0, null, null, null, 0, 400, 1);
				if(preInvoiceAuditDtos != null && !preInvoiceAuditDtos.isEmpty()) {
					invoicePacketService.processInvoicePacket(preInvoiceAuditDtos.get(0), null, null);
				}
			}
			
			fileRefId = invoiceService.getFileRefIdByInvoiceGroupID(invoiceGroupId);
			FileDataVO fileDataVO = new FileDataVO();
			fileDataVO.setIsInvoiceReport(true);
			fileDataVO.setFileName(file.getOriginalFilename());
			fileDataVO.setFileRefId(fileRefId);
			fileDataVO.setFile(file);
			fileDataVO.setCreatedBy(createdBy);
			fileDataVO.setInvoiceGroupId(invoiceGroupId.longValue());
			fileDataVO.setDestinationSourceId(FileUploadDestinationEnum.STUDIO_PLUS.ordinal());
			fileDataVO.setStudioPlusRequest(false);
			String result = uploadAPIService.uploadCall(fileDataVO, new HashMap<String, Object>());
			if(result != null) {
				UploadFileDetails uploadFileDetails = new UploadFileDetails();
				uploadFileDetails.setUploadFileId(null);
				uploadFileDetails.setFileName(fileDataVO.getFileName());
				uploadFileDetails.setFileReferenceId(result);
				uploadFileDetails.setInvoiceGroupId(fileDataVO.getInvoiceGroupId().intValue());
				uploadFileDetails.setCreatedBy(fileDataVO.getCreatedBy());
				uploadFileDetails.setFileScanStatus("P");
				uploadFileDetails.setCreatedOn(new Date());
				uploadAPIDao.saveUploadFileDetails(uploadFileDetails);
			}
		} catch (Exception e) {
			throw new Exception("Error while uploading file");
		}
		return "{'success': true, 'msg': 'File uploded successfully'}";
	}

	private void validateDate(Date date) throws Exception {
		Date currentDate = new Date();
		currentDate = removeTime(currentDate);
		if(date.getTime() < currentDate.getTime()) {
			throw new Exception("Selected date could not be less than current date");
		}
	}

	public static Date removeTime(Date date) {    
        Calendar cal = Calendar.getInstance();  
        cal.setTime(date);  
        cal.set(Calendar.HOUR_OF_DAY, 0);  
        cal.set(Calendar.MINUTE, 0);  
        cal.set(Calendar.SECOND, 0);  
        cal.set(Calendar.MILLISECOND, 0);  
        return cal.getTime(); 
    }
	
	@RequestMapping(value = "/invoiceController/getInvoiceDataById", method = RequestMethod.GET, headers = "Accept=application/json")
	@ResponseBody
	public List<InvoiceDataVO> getInvoiceDataById(String invoiceGroupIds, HttpServletResponse response, HttpServletRequest request) throws Exception {
		invoiceGroupIds = escapeHtml(invoiceGroupIds);
		invoiceGroupIds = unescapeHtml(invoiceGroupIds);
		List<InvoiceDataVO> invoiceGroupDto = gtnCalculationService.getInvoiceDataByInvoiceNumber(invoiceGroupIds);
		return invoiceGroupDto;
	}
	@RequestMapping(value = "/invoiceController/saveApproved", method = RequestMethod.POST, headers = "Accept=application/json")
	@ResponseBody
	public void saveOrupdateApproveStatus(@RequestParam List<String> invoiceGroupIdList, @RequestParam  Integer updateBy) throws Exception {
	invoiceService.saveApproved(invoiceGroupIdList,updateBy);
	
	}
}
