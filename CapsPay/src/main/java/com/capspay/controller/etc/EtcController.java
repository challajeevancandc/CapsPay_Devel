package com.capspay.controller.etc;

import static com.capspay.utils.ApplicationConstants.EMPTY_STRING;
import static com.capspay.utils.ApplicationConstants.STATUS_OPEN;
import static com.capspay.utils.ApplicationConstants.STR_COMMA_SPACE;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

import org.apache.commons.beanutils.BeanUtils;
import org.apache.commons.lang.StringUtils;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import com.capspay.controller.ErrorHandlingController;
import com.capspay.dto.common.MessageDto;
import com.capspay.dto.etc.EtcAddressVerficationDto;
import com.capspay.dto.timecard.CrewTimecardHeaderDto;
import com.capspay.dto.timecard.HourTimecardDto;
import com.capspay.service.projects.ProjectLocationService;
import com.capspay.service.reports.SubmitReportService;
import com.capspay.service.symmetry.impl.AddressVerificationData;
import com.capspay.service.timecard.CrewTimecardService;
import com.capspay.service.timecard.FringeService;
import com.capspay.service.timecard.HtgDeductionService;
import com.symmetry.ste.STEException;

@RestController
public class EtcController extends ErrorHandlingController {

	private static final Logger logger = LoggerFactory.getLogger(EtcController.class);
	

	static String STR_ONE = "1";
	static String STR_ZERO = "0";
	static String STR_FALSE = "false";

	static String STR_USER_NAME = "ETC"; // hard coded user id. later we will create a system generated user to process it.
	static String STR_USER_ID = "9"; // hard coded user id. later we will create a system generated user to process it.
	static int INT_USER_ID = 9; // hard coded user id. later we will create a system generated user to process it.
	private static String REPORT_ID = "716";
	private static String CHECK_REGISTER_REPORT_ID = "994";
	
	
	@Autowired
	CrewTimecardService crewTimecardService;
	
	@Autowired
	FringeService fringeService;
	
	@Autowired
	HtgDeductionService htgDeductionService;
	
	@Autowired
	ProjectLocationService projectLocationService;
	
	@Autowired
	private SubmitReportService submitReportService;
	
	@RequestMapping(value = "/etcController/getGeocodeByAddress", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody AddressVerificationData getGeocodeByAddress(@RequestBody EtcAddressVerficationDto etcAddress) throws STEException {
		AddressVerificationData avd = new AddressVerificationData();
		if (StringUtils.isBlank(etcAddress.getCity())) {
			String zipCode = etcAddress.getZip();
			
			if (zipCode.length() > 5) {
				zipCode = zipCode.substring(0, 5);
			}
			String geocode = projectLocationService.getGeocodeByZip(zipCode);
			
			if (StringUtils.isNotBlank(geocode)) {
				avd.setGeoCoded(true);
				avd.setAddressGeocode(geocode);
				return avd;
			}
		}
		if (StringUtils.isNotBlank(etcAddress.getAddress1()) && (etcAddress.getAddress1().startsWith("PO") || etcAddress.getAddress1().startsWith("P.O."))) {
			avd.setOriginalAddress1(EMPTY_STRING);
		} else {
			avd.setOriginalAddress1(etcAddress.getAddress1());
		}
		avd.setOriginalAddress1(etcAddress.getAddress1());
		avd.setOriginalAddress2(EMPTY_STRING);
		avd.setOriginalCity(etcAddress.getCity());
		avd.setOriginalState(etcAddress.getState());
		avd.setOriginalZip(etcAddress.getZip());

		avd.setOriginalAddress(etcAddress.getAddress1()
				+ STR_COMMA_SPACE
				+ EMPTY_STRING
				+ STR_COMMA_SPACE
				+ etcAddress.getCity()
				+ STR_COMMA_SPACE
				+ etcAddress.getState()
				+ STR_COMMA_SPACE
				+ etcAddress.getZip());
		return projectLocationService.getSymmetryAddress(avd);
	}
	
	@RequestMapping(value = "/etcController/getInvoice", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody Map<String, String> getInvoice(String eorId, String invoiceGroupId) throws Exception {
		Map<String, String> parameters = new HashMap<String, String>();
		
		parameters.put("pOffice", null);
		parameters.put("pClient_from", null);
		parameters.put("pClient_to", null);
		parameters.put("pProject_from", null);
		parameters.put("pProject_to", null);
		parameters.put("pInvoiceGroup_from", invoiceGroupId);
		parameters.put("pInvoiceGroup_to", invoiceGroupId);
		parameters.put("pInvoice_from", null);
		parameters.put("pInvoice_to", null);
		parameters.put("pBatch_from", null);
		parameters.put("pBatch_to", null);
		parameters.put("pInvoiceDate_from", null);		
		parameters.put("pInvoiceDate_to", null);
		parameters.put("pWorkDate_from", null);
		parameters.put("pWorkDate_to", null);
		parameters.put("pInvoiceState", STR_ZERO);
		parameters.put("pRadioButton", STR_ZERO);
		parameters.put("pOrderBy", "Invoice");
		parameters.put("pPrintParams", STR_FALSE);
		parameters.put("pRptFmt", "PDF");
		parameters.put("pUserId",STR_USER_ID);
		parameters.put("peor", eorId);
		parameters.put("idReport", REPORT_ID);
		parameters.put("userName", STR_USER_NAME); // hard coded user id. later we will create a system generated user to process it.
		parameters.put("isCrystal", STR_ZERO);		
		parameters.put("pdfOnly", STR_ZERO);
		parameters.put("reportSubmitType", "USER_SUBMITTED");
		parameters.put("userViewable", STR_ONE);
		
		return submitReportService.buildReport(parameters);
	}
	
	@RequestMapping(value = "/etcController/getEmpoyeeCheck", method = RequestMethod.GET, headers = "Accept=application/json")
	public Map<String, String> getEmpoyeeCheck(String checkNumber, Integer clientId, Integer isCheckStub, Integer userId, Integer eorId) throws Exception {
		logger.info("SubmitReportController -> generateReports");
		Integer reportId = 0;

		reportId = submitReportService.getCheckStubReportId(clientId);
		
		Map<String, String> params = new HashMap<String, String>();
		params.put("pCheckNumber_from", checkNumber.toString());
		params.put("pCheckNumber_to", checkNumber.toString());
		params.put("pUserId", userId + EMPTY_STRING);
		params.put("peor", eorId + EMPTY_STRING);
		params.put("pCheckStub", isCheckStub + EMPTY_STRING);
		params.put("reportId", reportId + EMPTY_STRING);
		params.put("exportDirectory", "/var/export_dir");
		params.put("isCrystal", "0");
		params.put("pdfOnly", "1");
		params.put("reportName", STR_USER_NAME);
		params.put("reportSubmitType", "UserSubmitted");
		params.put("userViewable", "1");
		params.put("exportDirectory", "1");

		return this.submitReportService.buildReport(params);
	}
	
	@RequestMapping(value = "/etcController/getEmployeeEarningReport", method = RequestMethod.GET, headers = "Accept=application/json")
	public Map<String, String> getEmployeeEarningReport(String reportParameters) throws Exception {
		Map<String, String> parameters = new HashMap<String, String>();
		return submitReportService.buildReport(parameters);
	}
	
	@RequestMapping(value = "/etcController/displayTimeCardReport", method = RequestMethod.GET, headers = "Accept=application/json")
	public Map<String, String> displayTimeCardReport() throws Exception {
		Map<String, String> parameters = new HashMap<String, String>();
		return submitReportService.buildReport(parameters);
	}

	@RequestMapping(value = "/etcController/computeTimeCard", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	CrewTimecardHeaderDto computeTimeCard(@RequestBody CrewTimecardHeaderDto crewTimecardHeaderDto) throws Exception {

		logger.info("CrewTimecardController -> saveOrUpdateCrewTimecard");
		
		HourTimecardDto hourTimecardDto = new HourTimecardDto();
		boolean isFirstCompute = false;
		try {
			if(crewTimecardHeaderDto.getTimecardHeaderId() == null || crewTimecardHeaderDto.getTimecardHeaderId() < 1) {
				isFirstCompute = true;
			}
			crewTimecardHeaderDto = crewTimecardService.saveOrUpdateCrewTimecard(crewTimecardHeaderDto);
			
			//Calculating Fringes
			if (crewTimecardHeaderDto.getTimecardHeaderId() != null) {
				if (crewTimecardHeaderDto.getBatchType() == "ACCR-PAYOUT") {
					Boolean result = fringeService.calculateTimeCardFringes(crewTimecardHeaderDto.getTimecardHeaderId(), crewTimecardHeaderDto.getUpdateUser(), true, false);
					if (!result) {
						crewTimecardHeaderDto.setFringeStatus("fringeError");
					}
				} else {
					Boolean result = fringeService.calculateTimeCardFringes(crewTimecardHeaderDto.getTimecardHeaderId(), crewTimecardHeaderDto.getUpdateUser(), true, true);
					if (!result) {
						crewTimecardHeaderDto.setFringeStatus("fringeError");
					}
				}
				int isSuccess = crewTimecardHeaderDto.getIsSucces();
				
				List<MessageDto> messages = crewTimecardHeaderDto.getMessageList();
				if (crewTimecardHeaderDto.getIsSucces() == 1) {
					crewTimecardHeaderDto = crewTimecardService.getCrewTimecardHeaderDetail(crewTimecardHeaderDto.getTimecardHeaderId(), crewTimecardHeaderDto.getTimecardType(), isFirstCompute);
					crewTimecardHeaderDto.setIsSucces(isSuccess);
				
					if (messages != null && !messages.isEmpty()) {
						if (crewTimecardHeaderDto.getMessageList() != null) {
							crewTimecardHeaderDto.getMessageList().addAll(messages);	
						} else {
							crewTimecardHeaderDto.setMessageList(messages);
						}
					}
					crewTimecardHeaderDto.setTotalList(crewTimecardService.getTotalWindowData(crewTimecardHeaderDto.getTimecardHeaderId()));
				}
				
				if (crewTimecardHeaderDto != null && crewTimecardHeaderDto.getBatchStatus().equalsIgnoreCase(STATUS_OPEN)) {
					// Re-Calculate Deductions  
					BeanUtils.copyProperties(hourTimecardDto, crewTimecardHeaderDto);
					hourTimecardDto.setTotalGross(crewTimecardHeaderDto.getTotalEmployeeGross());
					htgDeductionService.calculateHtgDeductions(hourTimecardDto);
				}
			}
			return crewTimecardHeaderDto;
		} catch (Exception e) {
			e.printStackTrace();
			logger.error(e.getMessage());
			throw e;
		}
	
	}
	
}
