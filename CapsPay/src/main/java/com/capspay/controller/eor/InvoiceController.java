package com.capspay.controller.eor;

import static com.capspay.utils.GtnConstants.ERRORED;
import static com.capspay.utils.GtnConstants.PROCESSED;
import static com.capspay.utils.GtnConstants.RUNNING;

import java.text.DateFormat;
import java.text.SimpleDateFormat;
import java.util.Calendar;
import java.util.Date;
import java.util.HashMap;
import java.util.List;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.multipart.MultipartFile;

import com.capspay.controller.ErrorHandlingController;
import com.capspay.dto.eor.InvoiceGroupDto;
import com.capspay.dto.eor.PreInvoiceAuditDto;
import com.capspay.dto.eor.UnfinalizeInvoiceDto;
import com.capspay.dto.gtn.PostGtnDto;
import com.capspay.dto.setup.InvoiceDataVO;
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
	
	
	@RequestMapping(value = "/invoiceController/getInvoiceList", method = RequestMethod.GET)
	@ResponseBody
	public ResponseList<List<PreInvoiceAuditDto>> getInvoiceList(Integer eorId, Long invoiceGroupId, Long invoiceNumber, Long batchId, Integer officeId, Integer clientId, Integer projectId, String batchType, String status, Integer showActive, Integer loginUserId, String searchStartDate, String searchEndDate, Integer startIndex, Integer pageSize) throws Exception {
		logger.info("InvoiceController -> getInvoiceList - START");
		batchType = escapeHtml(batchType);
		status = escapeHtml(status);
		searchStartDate = escapeHtml(searchStartDate);
		searchEndDate = escapeHtml(searchEndDate);
		List<PreInvoiceAuditDto> invoiceList = invoiceService.getInvoiceList(eorId, invoiceGroupId, invoiceNumber, batchId, officeId, clientId, projectId, batchType, status, showActive, loginUserId, searchStartDate, searchEndDate, startIndex, pageSize, 0);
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
		unfinalizeInvoiceList = encodeClassList( new TypeReference<List<UnfinalizeInvoiceDto>>() {}, unfinalizeInvoiceList);
		return invoiceService.unFinalizeInvoice(unfinalizeInvoiceList, isAdmin);
	}

	@RequestMapping(value = "/invoiceController/updateInvoiceGroupOnHold", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	Integer updateInvoiceGroupOnHold(@RequestParam String invoiceGroupIds, @RequestParam Integer isOnHold) throws Exception {
		logger.info("InvoiceController -> updateInvoiceGroupOnHold");
		invoiceGroupIds = escapeHtml(invoiceGroupIds);
		return invoiceService.updateInvoiceGroupOnHold(invoiceGroupIds, isOnHold);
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
	

	@RequestMapping(value = "/invoiceController/achDebitApprove", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	Integer achDebitApprove(@RequestParam Long invoiceGroupId, @RequestParam Integer updateUser) throws Exception {
		logger.info("InvoiceController -> achDebitApprove");
		invoiceService.achDebitApprove(invoiceGroupId, updateUser);
		logger.info("InvoiceController -> sendFundRecEmailtoCoordinator");
		return invoiceService.sendFundRecMail(invoiceGroupId);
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
	Object uploadInvoiceFile(@RequestParam("file") MultipartFile file, HttpServletResponse response, @RequestParam("invoiceGroupId") Integer invoiceGroupId) throws Exception {
		logger.info("InvoiceController -> uploadInvoiceFile");
		String fileRefId = invoiceService.getFileRefIdByInvoiceGroupID(invoiceGroupId);
		if(invoiceGroupId == null) {
			throw new Exception("Invalid request");
		}
		
		try {
			if(fileRefId == null) {
				List<PreInvoiceAuditDto> preInvoiceAuditDtos = invoiceService.getInvoiceList(null, invoiceGroupId.longValue(), 
						null, null,null, null, null, null,
						null, 0, null, null, null, 0, 400, 1);
				if(preInvoiceAuditDtos != null && !preInvoiceAuditDtos.isEmpty()) {
					invoicePacketService.processInvoicePacket(preInvoiceAuditDtos.get(0), null, null, null);
				}
			}
			
			fileRefId = invoiceService.getFileRefIdByInvoiceGroupID(invoiceGroupId);
			FileDataVO fileDataVO = new FileDataVO();
			fileDataVO.setIsInvoiceReport(true);
			fileDataVO.setFileName(file.getOriginalFilename());
			fileDataVO.setFileRefId(fileRefId);
			fileDataVO.setFile(file);
			fileDataVO.setDestinationSourceId(FileUploadDestinationEnum.STUDIO_PLUS.ordinal());
			uploadAPIService.uploadCall(fileDataVO, new HashMap<String, Object>());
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
	
	@RequestMapping(value = "/invoiceController/getInvoiceDataByIds", method = RequestMethod.GET, headers = "Accept=application/json")
	@ResponseBody
	public List<InvoiceDataVO> getInvoiceDataById(String invoiceGroupIds, HttpServletResponse response, HttpServletRequest request) throws Exception {
		invoiceGroupIds = escapeHtml(invoiceGroupIds);
		List<InvoiceDataVO> invoiceGroupDto = gtnCalculationService.getInvoiceDataByInvoiceNumber(invoiceGroupIds);
		return invoiceGroupDto;
	}
	@RequestMapping(value = "/invoiceController/saveAutoFields", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	String saveAutoFields(@RequestParam("checkPrintDate") String checkPrintDate, @RequestParam("approvalStatus") String approvalStatus,  @RequestParam("invoiceGroups") String invoiceGroupIds, @RequestParam("userId") Integer userId, @RequestParam("isAutoMode") Boolean isAutoMode ) throws Exception {
		logger.info("invoiceController -> checkACHDebitConfirmForSelectedInvoices");
		
		if (invoiceGroupIds == null && checkPrintDate == null && approvalStatus == null) {
			throw new Exception("Invoice group or Check Print Date or approval Status is required");
		}

		DateFormat formatter = new SimpleDateFormat("yyyy-MM-dd");
		Date chkPrintDate = null;
		if(checkPrintDate != null && checkPrintDate != "") {
		chkPrintDate = formatter.parse(checkPrintDate);
		this.validateDate(chkPrintDate);
		}
		invoiceService.updateInvoiceGroup(invoiceGroupIds, chkPrintDate, approvalStatus, userId, isAutoMode);
		return "Success";
	}
}
