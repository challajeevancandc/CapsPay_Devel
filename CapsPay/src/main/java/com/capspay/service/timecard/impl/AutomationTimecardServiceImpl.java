package com.capspay.service.timecard.impl;

import static com.capspay.utils.ApplicationConstants.EMPTY_STRING;

import java.io.File;
import java.text.DateFormat;
import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.Calendar;
import java.util.Date;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.ResourceBundle;

import org.apache.commons.beanutils.BeanUtils;
import org.apache.http.client.methods.CloseableHttpResponse;
import org.apache.http.client.methods.HttpPost;
import org.apache.http.entity.StringEntity;
import org.apache.http.impl.client.CloseableHttpClient;
import org.apache.http.impl.client.HttpClients;
import org.apache.http.util.EntityUtils;
import org.json.JSONArray;
import org.json.JSONObject;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.context.annotation.Lazy;
import org.springframework.core.env.Environment;
import org.springframework.stereotype.Service;
import org.springframework.util.StringUtils;

import com.capspay.dao.batch.TimecardDao;
import com.capspay.dao.client.ClientCoordinatorDao;
import com.capspay.dao.client.ProjectDao;
import com.capspay.dao.projects.BatchDao;
import com.capspay.dao.projects.PayrollInputDao;
import com.capspay.dao.timecard.CrewTimecardDao;
import com.capspay.dao.timecard.HourTimecardDao;
import com.capspay.dao.timecard.HtgCalculationDao;
import com.capspay.dto.client.ClientCoordinatorDto;
import com.capspay.dto.projects.BatchDto;
import com.capspay.dto.projects.ProjectEmployeeOccupationDto;
import com.capspay.dto.timecard.AutomationInput;
import com.capspay.dto.timecard.AutomationPayrollInputDto;
import com.capspay.dto.timecard.AutomationProjectEmployeeDto;
import com.capspay.dto.timecard.BatchFileUploadDto;
import com.capspay.dto.timecard.CrewTimecardHeaderDto;
import com.capspay.dto.timecard.FileInputDto;
import com.capspay.dto.timecard.PayrollInputDto;
import com.capspay.model.projects.PayrollInput;
import com.capspay.model.projects.ProjectEmployee;
import com.capspay.model.setup.Contract;
import com.capspay.quartz.schedule.vo.AuthResponse;
import com.capspay.quartz.schedule.vo.FileDataVO;
import com.capspay.queue.CommonProducer;
import com.capspay.queue.Priority;
import com.capspay.service.batch.TimecardService;
import com.capspay.service.client.ClientService;
import com.capspay.service.eor.PreInvoicePacketService;
import com.capspay.service.projects.BatchService;
import com.capspay.service.timecard.AutomationTimecardService;
import com.capspay.service.timecard.HourTimecardService;
import com.capspay.upload.ipcp.vo.SendTcDetailsResponse;
import com.capspay.upload.studioplus.StudioPlusOrganizationService;
import com.capspay.upload.studioplus.StudioPlusUserService;
import com.capspay.upload.studioplus.vo.FileUploadFinishResponseDto;
import com.capspay.utils.ApplicationConstants;
import com.capspay.utils.BatchStatus;
import com.capspay.utils.CommonUtil;
import com.capspay.utils.EmailService;
import com.capspay.utils.FileStatusEnum;
import com.capspay.utils.FileUploadDestinationEnum;
import com.capspay.utils.ReviewFileUploadUtilEnum;
import com.capspay.utils.URLConstants;
import com.fasterxml.jackson.databind.DeserializationFeature;
import com.fasterxml.jackson.databind.ObjectMapper;

@Service(value = "automationTimecardService")
public class AutomationTimecardServiceImpl implements AutomationTimecardService {
	private static final Logger logger = LoggerFactory.getLogger(AutomationTimecardServiceImpl.class);

	@Autowired
	BatchDao batchDao;

	@Autowired
	BatchService batchService;

	@Autowired
	ClientService clientService;

	@Autowired
	ClientCoordinatorDao coordinatorDao;

	@Autowired
	private CrewTimecardDao crewTimecardDao;

	@Autowired
	EmailService emailService;

	@Autowired
	Environment environment;

	@Autowired
	@Lazy
	@Qualifier("snsSendMessage")
	CommonProducer gtnProducer;

	@Autowired
	HourTimecardDao hourTimecardDao;

	@Autowired
	HourTimecardService hourTimecardService;

	@Autowired
	HtgCalculationDao htgCalculationDao;

	final String inputType = "payrollInputType";

	@Autowired
	PayrollInputDao payrollInputDao;

	@Autowired
	PreInvoicePacketService PreInvoicePacketService;

	@Autowired
	ProjectDao projectDao;

	final String sourceType = "source";

	@Autowired
	StudioPlusOrganizationService studioPlusOrganizationService;

	@Autowired
	StudioPlusUserService studioPlusUserService;

	@Autowired
	TimecardDao timecardDao;
	@Autowired
	TimecardService timecardService;

	public AutomationTimecardServiceImpl() {
	}

	public AutomationTimecardServiceImpl(Environment environment) {
		super();
		this.environment = environment;
	}

	@Override
	public void createDefaultBatch(AutomationInput input, Long payrollInputId) throws Exception {
		logger.info("AutomationTimercardService -> createDefaultBatch");
		final String packageTrackingId = input.getPackageTrackingId();
		final String project = input.getProject();
		final Date date = Calendar.getInstance().getTime();
		final DateFormat dateFormat = new SimpleDateFormat("yyyy-MM-dd HH:mm");
		final String strDate = dateFormat.format(date).toString();
		String url = "";
		String subject = "";
		final StringBuilder msg = new StringBuilder();

		try {

			if (payrollInputId == 0) {
				payrollInputId = saveAutomationPayload(input, 1);

			} else if (payrollInputId > 0) {
				crewTimecardDao.updatePayrollInputErrored(payrollInputId, 1);

				logger.debug("Creating default batch for Json on payroll id - " + payrollInputId);
				BatchDto batchDto = batchDao.getProjectLocationForBatch(Integer.parseInt(project.split("\\|")[2]));
				batchDto.setProjectId(Integer.parseInt(project.split("\\|")[2]));
				batchDto.setWorkStartDate(strDate.substring(0, 11));
				batchDto.setArrivalDate(strDate.substring(0, 11));
				batchDto.setArrivalTime(strDate.substring(11));
				batchDto.setOfficeId(1);
				batchDto.setBatchType("CREW");
				batchDto.setIsAllowWalkingMeals(0);
				batchDto.setIsInternalUse(1);
				batchDto.setPayrollSourceId(10);
				batchDto.setPayrollInputId(payrollInputId);
				batchDto.setLiveChecksOnly(0);
				batchDto.setBatchStatus(ApplicationConstants.STATUS_OPEN);
				batchDto.setErrorMessage("");
				batchDto.setBatchDescription("Batch Created by Automation process with default values.");
				batchDto = batchService.saveOrUpdateBatch(batchDto);

				if (batchDto.getBatchId() != null) {
					url = timecardService.getPreSignedURLByFileID(packageTrackingId);
					subject = "Batch Id:" + batchDto.getBatchId()
							+ " - Payroll file failed to create timecards in Capspay application";
					msg.append(
							"Hi,\n\nPayroll file failed to create timecards in capspay application for the file mentioned within the below link. ")
							.append("\n\n");
					msg.append(url);
					msg.append("\n\nThanks\nCapsPay Team");
					sendEmail(environment.getProperty("AUTOMATION_INGESTION_EMAIL"), subject, msg.toString());
				}
			}

		} catch (final Exception e) {
			logger.error("Exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method : "
					+ e.getStackTrace()[1].getMethodName() + " : " + e.getMessage());
			throw e;
		}
	}

	@Override
	public Map<String, Map<Integer, String>> getEnumMap() {
		String enumSrt = "";
		final Map<String, Map<Integer, String>> enumMap = new HashMap<String, Map<Integer, String>>();
		final Map<Integer, String> inputTypeMap = new HashMap<Integer, String>();
		final Map<Integer, String> sourceMap = new HashMap<Integer, String>();

		for (final ReviewFileUploadUtilEnum en : ReviewFileUploadUtilEnum.values()) {
			enumSrt = en.toString();
			if (enumSrt.contains(inputType)) {
				inputTypeMap.put(Integer.parseInt(enumSrt.substring(inputType.length())), en.getStatus());
			} else if (enumSrt.contains(sourceType)) {
				sourceMap.put(Integer.parseInt(enumSrt.substring(sourceType.length())), en.getStatus());
			}
		}
		enumMap.put(inputType, inputTypeMap);
		enumMap.put(sourceType, sourceMap);
		return enumMap;
	}

	FileDataVO prepareUploadMetaData(FileDataVO fileDataVO, BatchFileUploadDto batchFileUploadDto) {
		logger.info("AutomationTimercardService -> prepareUploadMetaData" + batchFileUploadDto.getBatchId());
		final Calendar cal = Calendar.getInstance();
		final SimpleDateFormat ft = new SimpleDateFormat("yyyy-MM-dd");
		String day = null;
		String month = null;
		final Map<String, String> studioPlusMap = new HashMap<>();
		final String[] filename = fileDataVO.getFileName().split("_");
		final StringBuffer name = new StringBuffer();
		for (int i = 0; i < filename.length - 2; i++) {
			name.append(i == 0 ? filename[i] : "_" + filename[i]);
		}
		fileDataVO.setUploadFileName(name.toString());
		try {
			cal.setTime(ft.parse(batchFileUploadDto.getWorkStartDate()));
			cal.add(Calendar.DATE,
					cal.get(Calendar.DAY_OF_WEEK) != Calendar.SATURDAY ? Calendar.FRIDAY - cal.get(Calendar.DAY_OF_WEEK)
							: 6);
			// extracting day & Month of date, Month starts from 0
			day = cal.get(Calendar.DAY_OF_MONTH) < 10 ? "0" + cal.get(Calendar.DAY_OF_MONTH)
					: cal.get(Calendar.DAY_OF_MONTH) + "";
			month = cal.get(Calendar.MONTH) + 1 < 10 ? "0" + (cal.get(Calendar.MONTH) + 1)
					: cal.get(Calendar.MONTH) + 1 + "";
		} catch (final java.text.ParseException e) {
			logger.error("Exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method : "
					+ e.getStackTrace()[1].getMethodName() + " : " + e.getMessage());
		}
		studioPlusMap.put("CategoryName", ApplicationConstants.STUDIO_PLUS_CATEGORY_REVIEW);
		studioPlusMap.put("InvoiceType", ApplicationConstants.STUDIO_PLUS_INVOICE_TYPE_CLIENT_UPLOAD);
		studioPlusMap.put("WeekEnding", month + day);
		fileDataVO.setStudioPlusMetadataMap(studioPlusMap);
		return fileDataVO;
	}

	@Override
	public Long saveAutomationPayload(AutomationInput input, Integer isErrored) throws Exception {
		logger.info("AutomationTimercardService -> saveIpcpPayload");
		final ObjectMapper mapper = new ObjectMapper();
		PayrollInput payrollIp = null;
		PayrollInputDto payrollInput = null;
		final Map<String, Map<Integer, String>> enumMap = this.getEnumMap();
		final AutomationPayrollInputDto automationPayrollInputDto = null;

		try {
			payrollIp = new PayrollInput();
			if (isErrored == 0) {
				// mapper.disable(DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES);
				if (input.getSource() == 1) {
					payrollInput = mapper.readValue(input.getPayrollInputStr(), PayrollInputDto.class);
				}
			}
			if (input.getSource() == 1) {
				payrollIp.setPayrollInput(
						isErrored == 0 ? mapper.writeValueAsString(payrollInput) : input.getPayrollInputStr());
			} else {
				payrollIp.setPayrollInputSent(input.getPayrollInputStr());
			}

			payrollIp.setPackageTrackingId(input.getPackageTrackingId());
			payrollIp.setPayrollInputSource(enumMap.get(sourceType).get(input.getSource()));
			payrollIp.setPayrollInputType(enumMap.get(inputType).get(input.getPayrollInputType()));
			payrollIp.setIsErrored(isErrored);
			payrollIp.setIsProcessed(0);

			payrollIp = payrollInputDao.saveOrUpdatePayrollInput(payrollIp, input.getIpcpUser());

		} catch (final Exception e) {
			logger.error("Exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method : "
					+ e.getStackTrace()[1].getMethodName() + " : " + e.getMessage());
			throw e;
		}

		return payrollIp.getPayrollInputId();
	}

	@Override
	public void saveProjectEmployee(Long payrollInputId, Integer UserId) throws Exception {

		final String jsonStr = crewTimecardDao.getPayrollInput(payrollInputId);
		final JSONObject payrollInput = new JSONObject(jsonStr);
		final JSONObject packageHeader = payrollInput.getJSONObject("PackageHeader");
		final JSONObject timecards = payrollInput.getJSONObject("Timecards");
		final JSONObject employee = timecards.getJSONObject("Employee");
		final JSONArray timecardDetails = timecards.getJSONArray("TimecardDetails");
		final AutomationProjectEmployeeDto ProjEmpDto = new AutomationProjectEmployeeDto();

		ProjEmpDto.setSsn(employee.getString("Code"));
		ProjEmpDto.getSsn().replaceAll("-", "").replaceAll("\\s", "");
		final String[] name = employee.getString("Name").split(" ");
		ProjEmpDto.setLastName(name[name.length - 1].trim());
		final List<String> names = Arrays.asList(name);
		names.remove(names.size() - 1);
		// names.stream().forEach(str ->
		// ProjEmpDto.setFirstName(ProjEmpDto.getFirstName()+str.trim()));

		final String[] projectArr = packageHeader.getString("Project").split("|");
		ProjEmpDto.setClientId(Integer.parseInt(projectArr[1].trim()));
		ProjEmpDto.setProjectId(Integer.parseInt(projectArr[2].trim()));
		ProjEmpDto.setUnion(timecards.getString("Union").trim());
		ProjEmpDto.setOccCode(timecards.getJSONObject("Occupation").getString("Code").trim());

		ProjEmpDto.setZip(timecardDetails.getJSONObject(0).getString("Location"));
		// Check for proj emp.

		// ProjEmpDto = crewTimecardDao.getAutomationProjectEmpDetails(ProjEmpDto);

		final Contract contract = new Contract();
		final CrewTimecardHeaderDto crewTimecardDto = new CrewTimecardHeaderDto();
		final Map<String, Object> params = new HashMap<String, Object>();
		params.put("projectId", ProjEmpDto.getProjectId());
		params.put("clientId", ProjEmpDto.getClientId());
		params.put("locationId", ProjEmpDto.getLocationId());
		params.put("unionLocalId", crewTimecardDto.getUnionLocalId());
		params.put("scheduleOccCode", ProjEmpDto.getOccCode());
		params.put("contractType", crewTimecardDto.getContractType());
		// params.put("hireLocationId", crewTimecardDto.getHireLocationId());
		params.put("unionId", ProjEmpDto.getContractUnionId());

		List<Integer> contractIds = null;
		if (crewTimecardDto.getHireLocationId() != null && crewTimecardDto.getHireLocationId() != 0) {
			contractIds = htgCalculationDao.getUniqueContractIdByHireLocations(params);
		} else {
			contractIds = htgCalculationDao.getUniqueContractId(params);
		}

		if (contractIds == null || contractIds.isEmpty()) {
			// No Contract Found
			// tch.setIsSucces(0);
			// tch.getMessageList().add(new MessageDto(0, "Error - No Active Contract Found,
			// check the Work / Hire Location / Union Id / Job combination or contact System
			// Support - Compute cancelled."));
		} else if (contractIds.size() > 1) {
			// More than one contract found; check for hire location
			crewTimecardDto.setIsRequiredHireLocation(1);
			params.put("hireLocationId", crewTimecardDto.getHireLocationId());
			contractIds = htgCalculationDao.getUniqueContractIdByHireLocations(params);

			if (contractIds == null || contractIds.isEmpty()) {
				// No Contract Found with hire location
				// tch.getMessageList().add(new MessageDto(0, "Error - More than 1 Contract
				// found for selected Union/Job, contact System Support - Compute cancelled."));

			} else if (contractIds.size() > 1) {
				// More than one contract found for same hire location
				// contract = getEntityById(Contract.class, contractIds.get(0));
			}
		}

		ProjEmpDto.setContractId(contractIds.get(0));

		if (ProjEmpDto.getClientEmpId() != null && ProjEmpDto.getClientEmpId() > 0) {

			if (ProjEmpDto.getProjectEmpId() != null && ProjEmpDto.getProjectEmpId() > 0) {

				ProjectEmployee projectEmployee = new ProjectEmployee();
				projectEmployee.setIsActive(1);
				projectEmployee.setClientEmployeeId(ProjEmpDto.getClientEmpId());
				projectEmployee.setProjectId(ProjEmpDto.getProjectId());
				projectEmployee.setContractId(ProjEmpDto.getContractId());
				projectEmployee.setContractUnionId(ProjEmpDto.getContractUnionId());
				projectEmployee.setContractUnionScheduleId(ProjEmpDto.getContractUnionScheduleId());
				projectEmployee.setSource(ApplicationConstants.AUTOMATION);
				projectEmployee.setUpdateDatetime(new Date());
				projectEmployee.setDeleted(0);
				projectEmployee.setUpdateDatetime(new Date());
				if (ProjEmpDto.getHireLocationId() == null || ProjEmpDto.getHireLocationId() == 0) {
					projectEmployee.setHireLocationId(null);
				}
				if (projectEmployee.getDepartmentId() == null || projectEmployee.getDepartmentId() == 0) {
					projectEmployee.setDepartmentId(null);
				}

				projectEmployee = hourTimecardDao.saveOrUpdateProjectEmployee(projectEmployee);

				final ProjectEmployeeOccupationDto detailProjectEmployeeOccupationDto = new ProjectEmployeeOccupationDto();
				BeanUtils.copyProperties(detailProjectEmployeeOccupationDto, crewTimecardDto);
				detailProjectEmployeeOccupationDto.setEffectiveDate(crewTimecardDto.getStartOfWeek());
				detailProjectEmployeeOccupationDto.setRateUnits(crewTimecardDto.getRateUnit());
				detailProjectEmployeeOccupationDto.setPayRate(crewTimecardDto.getNegotiationRate());
				detailProjectEmployeeOccupationDto.setDistantPayRate(crewTimecardDto.getDistantPayRate());
				// detailProjectEmployeeOccupationDto =
				// timecardIoService.saveOrUpdateProjectemployeeOccupation(detailProjectEmployeeOccupationDto);

			} else {
				final ProjectEmployeeOccupationDto detailProjectEmployeeOccupationDto = new ProjectEmployeeOccupationDto();
				final ProjectEmployeeOccupationDto projectEmployeeOccupationDto = new ProjectEmployeeOccupationDto();
				// projectEmployeeOccupationDto =
				// timecardDao.getOccupationDetail(projectEmployeeForTimecardDto.getProjectEmployeeId(),
				// crewTimecardDto.getContractUnionScheduleOccupationId());

				BeanUtils.copyProperties(detailProjectEmployeeOccupationDto, crewTimecardDto);
				detailProjectEmployeeOccupationDto.setEffectiveDate(crewTimecardDto.getStartOfWeek());
				detailProjectEmployeeOccupationDto.setPayRate(crewTimecardDto.getNegotiationRate());
				detailProjectEmployeeOccupationDto.setRateUnits(crewTimecardDto.getRateUnit());
				detailProjectEmployeeOccupationDto.setDistantPayRate(crewTimecardDto.getDistantPayRate());

				// Update prod fee details
				if (projectEmployeeOccupationDto != null
						&& projectEmployeeOccupationDto.getContractUnionScheduleOccupationId() != null
						&& projectEmployeeOccupationDto.getContractUnionScheduleOccupationId() > 0) {
					detailProjectEmployeeOccupationDto
							.setProductionFee(projectEmployeeOccupationDto.getProductionFee());
					detailProjectEmployeeOccupationDto
							.setProductionFeeCap(projectEmployeeOccupationDto.getProductionFeeCap());
					detailProjectEmployeeOccupationDto
							.setProductionFeeUnits(projectEmployeeOccupationDto.getProductionFeeUnits());
				}

				// detailProjectEmployeeOccupationDto =
				// saveOrUpdateProjectemployeeOccupation(detailProjectEmployeeOccupationDto);
			}

		} else {
			// Implementation when clientEmpId not available
		}

	}

	@Override
	public SendTcDetailsResponse sendBatchTimecardsToIpcp(AuthResponse auth, String jsonObjStr) throws Exception {
		logger.info("Automation Timecard Service Impl --> sendBatchTimecardsToIpcp - Entered");
		if (auth == null || auth.getAccessToken() == null) {
			auth = timecardService.authenticate();
		}
		final String url = environment.getProperty("IPCP_BASE_URL") + URLConstants.SEND_BATCH_TIMECARDS_TO_IPCP;
		SendTcDetailsResponse responseDetails = null;
		final String jsonStr = "";
		final ObjectMapper objectMapper = CommonUtil.mapper;
		try {
			final CloseableHttpClient client = HttpClients.createDefault();
			final HttpPost httpPost = new HttpPost(url);
			// headers.put("Abp.TenantId", environment.getProperty("IPCP_TENANT_ID") );
			httpPost.setHeader("Accept", "*/*");
			httpPost.setHeader("Content-type", "application/json");
			httpPost.addHeader("Authorization", "Bearer " + auth.getAccessToken());
			// jsonStr=objectMapper.writeValueAsString(inputDto);
			logger.info(
					"Automation Timecard Service Impl --> sendBatchTimecardsToIpcp - convert string object to json");
			final JSONObject jsonObj = new JSONObject(jsonObjStr);
			logger.info(
					"Automation Timecard Service Impl --> sendBatchTimecardsToIpcp - converting into json object is successful");
			httpPost.setEntity(new StringEntity(jsonObj.toString()));
			// System.out.println(jsonObj.toString());
			final CloseableHttpResponse response = client.execute(httpPost);
			logger.info("status - " + response.getStatusLine().getStatusCode());
			if (response.getStatusLine().getStatusCode() != 200) {
				throw new Exception(
						response.getStatusLine().getStatusCode() + "|" + response.getStatusLine().getReasonPhrase());
			}
			if (response.getEntity() != null) {
				objectMapper.disable(DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES);
				responseDetails = objectMapper.readValue(EntityUtils.toString(response.getEntity()),
						SendTcDetailsResponse.class);
			}
			return responseDetails;
		} catch (final Exception e) {
			logger.info("Error occurred in API : sendBatchTimecardsToIpcp\n" + e.getMessage());
			logger.error("Exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method : "
					+ e.getStackTrace()[1].getMethodName() + " : " + e.getMessage());
			throw e;
		}

	}

	public void sendEmail(String toEmail, String subject, String message) {
		final String toAddresses = toEmail;
		final String ccAddresses = EMPTY_STRING;
		final ResourceBundle resource = ResourceBundle.getBundle("buildInfo");
		final String serverEnvironment = resource.getString("serverEnvironment");
		String environmentName = "";
		if (!"PROD".equals(serverEnvironment)) {
			environmentName = " in " + serverEnvironment;
		}
		subject = subject + environmentName;
		emailService.sendEmail(toAddresses, ccAddresses, subject, message);
	}

	@Override
	public void sendToQueue(AutomationInput input, String id) {

		final String attributes = input.getProject() + "_" + input.getPackageTrackingId();
		try {
			gtnProducer.sendToQueue(id, ApplicationConstants.QUEUE_TYPE_TIMECARD, Priority.VERYHIGH, attributes);
		} catch (final Exception e) {
			logger.error("Exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method : "
					+ e.getStackTrace()[1].getMethodName() + " : " + e.getMessage());
		}
	}

	@Override
	public void updatedReviewLogByFileName(String fineName, String status, Long batchId, Integer updatedBy) {
		logger.info("AutomationTimercardService -> updatedReviewLogForBatchFiles" + batchId);
		batchDao.updatedReviewLogByFileName(fineName, status, batchId, updatedBy);
	}

	@Override
	public void updatedReviewLogForBatchFiles(Long batchId, String status, Integer userId) {
		logger.info("AutomationTimercardService -> updatedReviewLogForBatchFiles" + batchId);
		final List<Integer> fileInputIds = payrollInputDao.getFileInputIdsForBatch(batchId);
		for (final Integer id : fileInputIds) {
			batchDao.saveFileReviewLog(id, status, batchId, FileStatusEnum.Batch.getStatus(), userId);
		}
	}

	@Override
	public Long updateReviewedPayload(AutomationInput input) throws Exception {
		logger.info("AutomationTimercardService -> updateReviewedPayload");
		final ObjectMapper mapper = new ObjectMapper();
		PayrollInput payrollIp = null;
		Map<String, Map<Integer, String>> enumMap = this.getEnumMap();
		AutomationPayrollInputDto inputDto;
		Long batchId;
		if(StringUtils.isEmpty(input.getEmptyFileKey())) {
			inputDto = mapper.readValue(input.getPayrollInputStr(), AutomationPayrollInputDto.class);
			batchId=inputDto.getCapspayTimecards().get(0).getBatchId();
		}else {
			inputDto=new AutomationPayrollInputDto();
			inputDto.setFileKeys(new ArrayList<String>());
			inputDto.getFileKeys().add(input.getEmptyFileKey());
			JSONObject jsonObj = new JSONObject(input.getPayrollInputStr());
			inputDto.setCapspayTrackingId(jsonObj.getString("capspayTrackingId"));
			batchId=Long.parseLong(jsonObj.getString("capspayTrackingId"));
		}
		
		List<FileInputDto> fileInputIds=payrollInputDao.getFileInputIdsForRefIds(inputDto.getFileKeys());
		Integer clientId = Integer.parseInt(input.getProject().split("\\|")[1]);
		Integer projectId = Integer.parseInt(input.getProject().split("\\|")[2]);
		List<ClientCoordinatorDto> coordList=null;
		String subject="";
		StringBuilder msg = new StringBuilder();
		Integer res=0;
		
		try {
			payrollIp = payrollInputDao.getDetailsByTrackingId(input.getPackageTrackingId());

			if (payrollIp != null) {
				payrollIp.setPayrollInput(input.getPayrollInputStr());
				payrollIp.setPayrollInputSource(enumMap.get(sourceType).get(input.getSource()));
				payrollIp.setPayrollInputType(enumMap.get(inputType).get(input.getPayrollInputType()));
				payrollIp = payrollInputDao.saveOrUpdatePayrollInput(payrollIp, input.getIpcpUser());
				
				/*for(FileInputDto fileInputDto : fileInputIds) {
					batchDao.saveFileReviewLog(fileInputDto.getFileInputId(), FileStatusEnum.Received_from_IPCP.getStatus(), 
							batchId, FileStatusEnum.Batch.getStatus(), input.getIpcpUser());
				}*/

				// for (final FileInputDto fileInputDto : fileInputIds) {
				// 	batchDao.saveFileReviewLog(fileInputDto.getFileInputId(),
				// 			FileStatusEnum.Received_from_IPCP.getStatus(), batchId, FileStatusEnum.Batch.getStatus(),
				// 			input.getIpcpUser());
				// }

				res = payrollInputDao.processReviewTimecards(payrollIp.getPayrollInputId(), input.getIpcpUser());
				logger.info(batchId + " review response - " + res);

				if ((res == null) || (res <= 0)) {
					throw new Exception("Error while processing Json");
				}
				if (res == 2) {
					coordList = coordinatorDao.getClientCoordinatorListForClient(clientId);
					for (final ClientCoordinatorDto coord : coordList) {
						subject = "File review completed for batch - " + batchId;
						msg.append("Hi " + coord.getClientCoordinatorName() + ",\n\nReview of timecards for batch "
								+ batchId + " is completed.");
						msg.append("Please perform the needful updates").append("\n");
						msg.append("\n\nThanks\nCapsPay Team");
						sendEmail(coord.getEmail(), subject, msg.toString());
						msg.setLength(0);
					}
				} else if (res == 4) {
					logger.error(batchId + " - does not have status as 'In Progress-ING'");
					payrollIp = null;
				}

			} else {
				logger.error(batchId + " - Duplicate Invocation");
			}

		} catch (final Exception e) {
			// for (final FileInputDto fileInputDto : fileInputIds) {
			// 	batchDao.saveFileReviewLog(fileInputDto.getFileInputId(), FileStatusEnum.Errored.getStatus(), batchId,
			// 			FileStatusEnum.Batch.getStatus(), input.getIpcpUser());
			// }
			batchDao.updateBatchStatus(batchId, BatchStatus.ErrorING.getStatus(), input.getIpcpUser());
			payrollIp.setIsErrored(1);
			payrollInputDao.saveOrUpdatePayrollInput(payrollIp, input.getIpcpUser());
			logger.error(batchId + " - Exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method : "
					+ e.getStackTrace()[1].getMethodName() + " : " + e.getMessage());
			throw e;
		}

		return payrollIp == null ? 0 : payrollIp.getPayrollInputId();
	}

	@Override
	public void uploadBatchFilesToStudioPlus(BatchFileUploadDto batchFileUploadDto) throws Exception {
		logger.info("AutomationTimercardService -> uploadBatchFilesToStudioPlus" + batchFileUploadDto.getBatchId());
		FileDataVO fileDetailsVo = new FileDataVO();
		fileDetailsVo.setProjectId(batchFileUploadDto.getProjectId());
		fileDetailsVo.setProjectName(batchFileUploadDto.getProjectName());
		fileDetailsVo.setClientId(batchFileUploadDto.getClientId());
		fileDetailsVo.setClientName(batchFileUploadDto.getClientName());
		// fileDetailsVo.setType(preInvoiceAuditDto.getType());
		fileDetailsVo.setStudioPlusRequest(true);
		fileDetailsVo.setStudioPlusUserRequest(true);
		fileDetailsVo.setIsReviewFile(true);
		List<String> filesToUpload = null;
		String errorMsg = "";
		if ((environment.getProperty("STUDIO_CLIENT") == null) || environment.getProperty("STUDIO_CLIENT").isEmpty()) {
			logger.error("Studio Plus Properties are not configured");
			throw new Exception("Studio Plus Properties are not configured");
		}
		filesToUpload = batchDao.getFilesForBatch(batchFileUploadDto.getBatchId());

		for (final String fileName : filesToUpload) {
			// update file name
			fileDetailsVo.setFileName(fileName);
			try {
				if ((batchFileUploadDto.getIsStudioPlusClientFolderCreated() == null)
						|| (batchFileUploadDto.getIsStudioPlusClientFolderCreated() <= 0)) {
					errorMsg = errorMsg.isEmpty()
							? errorMsg
									+ "Client not onboarded on studio Plus. Files upload did not initiate for batch ID "
									+ batchFileUploadDto.getBatchId()
							: errorMsg;
					logger.error(errorMsg);
					throw new Exception(errorMsg);
				}
				logger.debug(batchFileUploadDto.getClientId() + " - > Client onboarded");
				if (batchFileUploadDto.getIsStudioPlusProjectFolderCreated() == null
						|| batchFileUploadDto.getIsStudioPlusProjectFolderCreated() == 0) {
					errorMsg = errorMsg.isEmpty() ? errorMsg
							+ "Project not onboarded on studio Plus. Files upload did not initiate for batch ID "
							+ batchFileUploadDto.getBatchId() : errorMsg;
					logger.error(errorMsg);
					throw new Exception(errorMsg);
				}

				fileDetailsVo.setDestinationSourceId(FileUploadDestinationEnum.STUDIO_PLUS.ordinal());
				final File resultFile = new File(environment.getProperty("FILESERVER_OUTPATH"), fileName + ".pdf");
				if (resultFile.exists()) {
					fileDetailsVo = prepareUploadMetaData(fileDetailsVo, batchFileUploadDto);
					final FileUploadFinishResponseDto response = studioPlusOrganizationService
							.uploadFileToStudioPlus(fileDetailsVo);
					System.out.println(response.toString());
					logger.info("file uoload status - " + response.getStatus());
					if ("ok".equalsIgnoreCase(response.getStatus())) {
						batchDao.updateFileRefId(fileName, response.getFileReferenceId(),
								batchFileUploadDto.getBatchId());
					}
				} else {
					errorMsg = "File : " + fileName + ".pdf, " + "Not avialable on location.";
					throw new Exception(errorMsg);
				}
			} catch (final Exception e) {
				logger.error("Exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method : "
						+ e.getStackTrace()[1].getMethodName() + " : " + e.getMessage());
				errorMsg = errorMsg.isEmpty()
						? "Error Processing file upload for batch id " + batchFileUploadDto.getBatchId() + "\n"
						: errorMsg;
			}
		}

		if (errorMsg.length() > 0) {
			throw new Exception(errorMsg);
		}
	}
}
