package com.capspay.service.timecard.impl;

import com.capspay.Kafka.service.ActionType;
import com.capspay.Kafka.service.BatchEventProducerFPSProxy;
import com.capspay.dao.batch.TimecardDao;
import com.capspay.dao.client.ClientCoordinatorDao;
import com.capspay.dao.client.ProjectDao;
import com.capspay.dao.common.CommonDao;
import com.capspay.dao.projects.BatchDao;
import com.capspay.dao.projects.PayrollInputDao;
import com.capspay.dao.timecard.CrewTimecardDao;
import com.capspay.dao.timecard.HourTimecardDao;
import com.capspay.dao.timecard.HtgCalculationDao;
import com.capspay.dto.batch.BatchEventDto;
import com.capspay.dto.client.ClientCoordinatorDto;
import com.capspay.dto.combo.ArrivalMethodDto;
import com.capspay.dto.projects.BatchDto;
import com.capspay.dto.projects.ProjectEmployeeOccupationDto;
import com.capspay.dto.timecard.*;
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
import com.capspay.upload.studioplus.ConnectionFailureException;
import com.capspay.upload.studioplus.StudioPlusOrganizationService;
import com.capspay.upload.studioplus.StudioPlusUserService;
import com.capspay.upload.studioplus.vo.FileUploadFinishResponseDto;
import com.capspay.utils.*;
import com.fasterxml.jackson.databind.DeserializationFeature;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.apache.commons.beanutils.BeanUtils;
import org.apache.commons.lang3.exception.ExceptionUtils;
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
import org.springframework.transaction.annotation.Transactional;
import org.springframework.util.StringUtils;

import java.io.File;
import java.text.DateFormat;
import java.text.SimpleDateFormat;
import java.util.*;

import static com.capspay.utils.ApplicationConstants.EMPTY_STRING;

@Service(value = "automationTimecardService")
public class AutomationTimecardServiceImpl implements AutomationTimecardService{
	private static final Logger logger = LoggerFactory.getLogger(AutomationTimecardServiceImpl.class);
	
	@Autowired
	PayrollInputDao payrollInputDao;
	
	@Autowired
	@Lazy
	@Qualifier("snsSendMessage")
	CommonProducer gtnProducer;
	
	@Autowired
	private CrewTimecardDao crewTimecardDao;

	@Autowired
	HtgCalculationDao htgCalculationDao;
	
	@Autowired
	HourTimecardService hourTimecardService;
	
	@Autowired
	TimecardDao timecardDao;
	
	@Autowired
	Environment environment;
	
	@Autowired
	EmailService emailService;
	
	@Autowired
	HourTimecardDao hourTimecardDao;
	
	@Autowired
	BatchDao batchDao;
	
	@Autowired
	BatchService batchService;
	
	@Autowired
	TimecardService timecardService;
	
	@Autowired
	StudioPlusOrganizationService studioPlusOrganizationService;
	
	@Autowired
	StudioPlusUserService studioPlusUserService;
	
	@Autowired
	ProjectDao projectDao;
	
	@Autowired
	ClientService clientService;
	
	@Autowired
	PreInvoicePacketService PreInvoicePacketService;
	
	@Autowired
	ClientCoordinatorDao coordinatorDao;
	
	@Autowired
	CommonDao commonDao;

	@Autowired
	BatchEventProducerFPSProxy batchEventProducerFPSProxy;
	
	final String inputType="payrollInputType";
	final String sourceType="source";
	
	public AutomationTimecardServiceImpl() {}
	
	public AutomationTimecardServiceImpl(Environment environment) {
		super();
		this.environment = environment;
	}


	@Override
	public Long saveAutomationPayload(AutomationInput input, Integer isErrored, Long payrollInputId) throws Exception {
		logger.info("AutomationTimercardService -> saveIpcpPayload");
		ObjectMapper mapper = new ObjectMapper();
		PayrollInput payrollIp = null;
		PayrollInputDto payrollInput = null;
		Map<String, Map<Integer, String>> enumMap = this.getEnumMap();
		AutomationPayrollInputDto automationPayrollInputDto=null;
		
		try {
			payrollIp = new PayrollInput();
			if(payrollInputId != null) {
				payrollIp = commonDao.getEntityById(PayrollInput.class, payrollInputId);
			}
			if(isErrored==0) {
				//mapper.disable(DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES);
				if(input.getSource()==1) {
					payrollInput = mapper.readValue(input.getPayrollInputStr(), PayrollInputDto.class);
				}				
			}
			if(input.getSource()==1) {
				payrollIp.setPayrollInput(isErrored==0 ? mapper.writeValueAsString(payrollInput) : input.getPayrollInputStr());
			}else {
				payrollIp.setPayrollInputSent(input.getPayrollInputStr());
			}
			
			payrollIp.setPackageTrackingId(input.getPackageTrackingId());
			payrollIp.setPayrollInputSource(enumMap.get(sourceType).get(input.getSource()));
			payrollIp.setPayrollInputType(enumMap.get(inputType).get(input.getPayrollInputType()));
			payrollIp.setIsErrored(isErrored);
			payrollIp.setIsProcessed(0);
			
			payrollIp = payrollInputDao.saveOrUpdatePayrollInput(payrollIp, input.getIpcpUser());
		
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
		
		return payrollIp.getPayrollInputId();
	}
	
	
	@Override
	public void createDefaultBatch(AutomationInput input, Long payrollInputId) throws Exception {
		logger.info("AutomationTimercardService -> createDefaultBatch");
		String packageTrackingId = input.getPackageTrackingId();
		String project = input.getProject();
		Date date = Calendar.getInstance().getTime();  
		DateFormat dateFormat = new SimpleDateFormat("yyyy-MM-dd HH:mm");  
		String strDate = dateFormat.format(date).toString();
		String url = "";
		String subject = "";
		StringBuilder msg = new StringBuilder();

		try {
			
			if(payrollInputId==0) {
				payrollInputId = saveAutomationPayload(input, 1, null);
				
			}else if (payrollInputId>0) {
				crewTimecardDao.updatePayrollInputErrored(payrollInputId, 1);
				

				logger.info("Creating default batch for Json on payroll id - "+payrollInputId);

				BatchDto batchDto = batchDao.getProjectLocationForBatch(Integer.parseInt(project.split("\\|")[2]));
				batchDto.setProjectId(Integer.parseInt(project.split("\\|")[2]));
				batchDto.setWorkStartDate(strDate.substring(0,11));
				batchDto.setArrivalDate(strDate.substring(0, 11));
				batchDto.setArrivalTime(strDate.substring(11));
				batchDto.setOfficeId(1);
				batchDto.setBatchType("CREW");
				batchDto.setIsAllowWalkingMeals(0);
				batchDto.setIsInternalUse(1);
				batchDto.setPayrollSourceId(10);
				List<ArrivalMethodDto> arrivalMethodDtoList = batchService.getArrivalMethodComboList();
				if (arrivalMethodDtoList != null && !arrivalMethodDtoList.isEmpty()) {
					Integer arrivalMethodId = arrivalMethodDtoList.stream()
							.filter(arrivalMethodDto -> arrivalMethodDto.getArrivalMethod().equalsIgnoreCase("AUTOMATION INGESTION"))
							.map(ArrivalMethodDto::getArrivalMethodId).findFirst().orElse(null);
					batchDto.setArrivalMethodId(arrivalMethodId);
				}
				batchDto.setPayrollInputId(payrollInputId);
				batchDto.setLiveChecksOnly(0);
				batchDto.setBatchStatus(ApplicationConstants.STATUS_OPEN);
				batchDto.setErrorMessage("");
				batchDto.setBatchDescription("Batch Created by Automation process with default values.");
				batchDto=batchService.saveOrUpdateBatch(batchDto);
				batchEventProducerFPSProxy.sendEvent(new BatchEventDto(batchDto.getBatchId()), ActionType.CREATE);
				
				if(batchDto.getBatchId()!=null) {
					url = timecardService.getPreSignedURLByFileID(packageTrackingId);	
	        		subject = "Batch Id:"+batchDto.getBatchId()+" - Payroll file failed to create timecards in Capspay application";
	        		msg.append("Hi,\n\nPayroll file failed to create timecards in capspay application for the file mentioned within the below link. " ).append("\n\n" );
	        		msg.append(url);
	        		msg.append("\n\nThanks\nCapsPay Team");
	        		sendEmail(environment.getProperty("AUTOMATION_INGESTION_EMAIL"), subject, msg.toString());
				}
			}
			
		}catch (Exception e) {
				logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
				throw e;
			}
	}
	
	@Override
	public void sendEmail(String toEmail, String subject, String message) {
		String toAddresses = toEmail;
		String ccAddresses = EMPTY_STRING;
		ResourceBundle resource = ResourceBundle.getBundle("buildInfo");
		String serverEnvironment = resource.getString("serverEnvironment");
		String environmentName = "";
		if (!"PROD".equals(serverEnvironment)) {
			environmentName = " in "+serverEnvironment;
		}
		subject = subject+environmentName;
		emailService.sendEmail(toAddresses, ccAddresses, subject, message);
	}
	
	
	@Override
	public void sendToQueue(AutomationInput input, String id) {
		
		String attributes = input.getProject()+"_"+input.getPackageTrackingId();
		try {
			gtnProducer.sendToQueue(id, ApplicationConstants.QUEUE_TYPE_TIMECARD, Priority.VERYHIGH, attributes, "");
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
		}
	}
	
	
	@Override
	public void saveProjectEmployee(Long payrollInputId, Integer UserId) throws Exception {
		
		String jsonStr = crewTimecardDao.getPayrollInput(payrollInputId);
		JSONObject payrollInput = new JSONObject(jsonStr);
		JSONObject packageHeader = payrollInput.getJSONObject("PackageHeader");
		JSONObject timecards = payrollInput.getJSONObject("Timecards"); 
		JSONObject employee = timecards.getJSONObject("Employee");
		JSONArray timecardDetails = timecards.getJSONArray("TimecardDetails");
		AutomationProjectEmployeeDto ProjEmpDto = new AutomationProjectEmployeeDto();
		
		ProjEmpDto.setSsn(employee.getString("Code"));
		ProjEmpDto.getSsn().replaceAll("-", "").replaceAll("\\s", "");
		String [] name = employee.getString("Name").split(" ");
		ProjEmpDto.setLastName(name[name.length-1].trim());
		List<String> names = Arrays.asList(name);
		names.remove(names.size()-1);
		//names.stream().forEach(str -> ProjEmpDto.setFirstName(ProjEmpDto.getFirstName()+str.trim()));
		
		String [] projectArr = packageHeader.getString("Project").split("\\|");
		ProjEmpDto.setClientId(Integer.parseInt(projectArr[1].trim()));
		ProjEmpDto.setProjectId(Integer.parseInt(projectArr[2].trim()));
		ProjEmpDto.setUnion(timecards.getString("Union").trim());
		ProjEmpDto.setOccCode(timecards.getJSONObject("Occupation").getString("Code").trim());
		
		ProjEmpDto.setZip(timecardDetails.getJSONObject(0).getString("Location"));
		//Check for proj emp.
		
		//ProjEmpDto = crewTimecardDao.getAutomationProjectEmpDetails(ProjEmpDto);
		
		Contract contract = new Contract();
		CrewTimecardHeaderDto crewTimecardDto = new CrewTimecardHeaderDto();
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("projectId", ProjEmpDto.getProjectId());
		params.put("clientId", ProjEmpDto.getClientId());
		params.put("locationId", ProjEmpDto.getLocationId());
		params.put("unionLocalId", crewTimecardDto.getUnionLocalId());
		params.put("scheduleOccCode", ProjEmpDto.getOccCode());
		params.put("contractType", crewTimecardDto.getContractType());
		//params.put("hireLocationId", crewTimecardDto.getHireLocationId());
		params.put("unionId", ProjEmpDto.getContractUnionId());
		
		
		List<Integer> contractIds = null;
		if (crewTimecardDto.getHireLocationId() != null && crewTimecardDto.getHireLocationId() != 0) {
			contractIds = htgCalculationDao.getUniqueContractIdByHireLocations(params);
		} else {
			contractIds = htgCalculationDao.getUniqueContractId(params);
		}
		
		if (contractIds == null || contractIds.isEmpty()) {
			// No Contract Found
			//tch.setIsSucces(0);
			//tch.getMessageList().add(new MessageDto(0, "Error - No Active Contract Found, check the Work / Hire Location / Union Id / Job combination or contact System Support - Compute cancelled."));
		} else if (contractIds.size() > 1) {
			//	More than one contract found; check for hire location
			crewTimecardDto.setIsRequiredHireLocation(1);
			params.put("hireLocationId", crewTimecardDto.getHireLocationId());
			contractIds = htgCalculationDao.getUniqueContractIdByHireLocations(params);
			
			if (contractIds == null || contractIds.isEmpty()) {
				// No Contract Found with hire location
				//tch.getMessageList().add(new MessageDto(0, "Error - More than 1 Contract found for selected Union/Job, contact System Support - Compute cancelled."));
				
			} else if (contractIds.size() > 1) {
				// More than one contract found for same hire location
				//contract = getEntityById(Contract.class, contractIds.get(0));
			}
		}
		
		ProjEmpDto.setContractId(contractIds.get(0));
		
		if(ProjEmpDto.getClientEmpId()!=null && ProjEmpDto.getClientEmpId()>0) {
			
			if(ProjEmpDto.getProjectEmpId()!=null && ProjEmpDto.getProjectEmpId()>0) {
				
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
				
				ProjectEmployeeOccupationDto detailProjectEmployeeOccupationDto = new ProjectEmployeeOccupationDto();
				BeanUtils.copyProperties(detailProjectEmployeeOccupationDto, crewTimecardDto);
				detailProjectEmployeeOccupationDto.setEffectiveDate(crewTimecardDto.getStartOfWeek());
				detailProjectEmployeeOccupationDto.setRateUnits(crewTimecardDto.getRateUnit());
				detailProjectEmployeeOccupationDto.setPayRate(crewTimecardDto.getNegotiationRate());
				detailProjectEmployeeOccupationDto.setDistantPayRate(crewTimecardDto.getDistantPayRate());
				//detailProjectEmployeeOccupationDto = timecardIoService.saveOrUpdateProjectemployeeOccupation(detailProjectEmployeeOccupationDto);
				
			}else {
				ProjectEmployeeOccupationDto detailProjectEmployeeOccupationDto = new ProjectEmployeeOccupationDto();
				ProjectEmployeeOccupationDto projectEmployeeOccupationDto = new ProjectEmployeeOccupationDto();
				//projectEmployeeOccupationDto = timecardDao.getOccupationDetail(projectEmployeeForTimecardDto.getProjectEmployeeId(), crewTimecardDto.getContractUnionScheduleOccupationId());
				
				BeanUtils.copyProperties(detailProjectEmployeeOccupationDto, crewTimecardDto);
				detailProjectEmployeeOccupationDto.setEffectiveDate(crewTimecardDto.getStartOfWeek());
				detailProjectEmployeeOccupationDto.setPayRate(crewTimecardDto.getNegotiationRate());
				detailProjectEmployeeOccupationDto.setRateUnits(crewTimecardDto.getRateUnit());
				detailProjectEmployeeOccupationDto.setDistantPayRate(crewTimecardDto.getDistantPayRate());
				
				// Update prod fee details
				if (projectEmployeeOccupationDto != null && projectEmployeeOccupationDto.getContractUnionScheduleOccupationId() != null && projectEmployeeOccupationDto.getContractUnionScheduleOccupationId() > 0) {
					detailProjectEmployeeOccupationDto.setProductionFee(projectEmployeeOccupationDto.getProductionFee());
					detailProjectEmployeeOccupationDto.setProductionFeeCap(projectEmployeeOccupationDto.getProductionFeeCap());
					detailProjectEmployeeOccupationDto.setProductionFeeUnits(projectEmployeeOccupationDto.getProductionFeeUnits());
				}
				
				//detailProjectEmployeeOccupationDto = saveOrUpdateProjectemployeeOccupation(detailProjectEmployeeOccupationDto);
			}
			
		}else {
			//Implementation when clientEmpId not available
		}
		
	}
	
	@Override
	public Map<String, Map<Integer, String>>  getEnumMap(){
		String enumSrt="";
		Map<String, Map<Integer, String>> enumMap = new HashMap<String, Map<Integer,String>>();
		Map<Integer, String> inputTypeMap = new HashMap<Integer, String>();
		Map<Integer, String> sourceMap = new HashMap<Integer, String>();
		
		for(ReviewFileUploadUtilEnum en : ReviewFileUploadUtilEnum.values()) {
			enumSrt=en.toString();
			if(enumSrt.contains(inputType)) {
				inputTypeMap.put(Integer.parseInt(enumSrt.substring(inputType.length())), en.getStatus());
			}
			else if (enumSrt.contains(sourceType)) {
				sourceMap.put(Integer.parseInt(enumSrt.substring(sourceType.length())), en.getStatus());
			}
		 }
		enumMap.put(inputType, inputTypeMap);
		enumMap.put(sourceType, sourceMap);
		return enumMap;
	}
	
	@Override
	//@Retryable(value = Exception.class, maxAttempts = 3, backoff = @Backoff(delay = 500))
	public void uploadBatchFilesToStudioPlus(BatchFileUploadDto batchFileUploadDto) throws Exception{
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		commonDao.saveAPILog(methodName, "BatchRF","uploadBatchFilesToStudioPlus started for batchId | " + batchFileUploadDto.getBatchId(), null);
		FileDataVO fileDetailsVo = new FileDataVO();
		fileDetailsVo.setProjectId(batchFileUploadDto.getProjectId());
		fileDetailsVo.setProjectName(batchFileUploadDto.getProjectName());
		fileDetailsVo.setClientId(batchFileUploadDto.getClientId());
		fileDetailsVo.setClientName(batchFileUploadDto.getClientName());
		//fileDetailsVo.setType(preInvoiceAuditDto.getType());
		fileDetailsVo.setStudioPlusRequest(true);
		fileDetailsVo.setStudioPlusUserRequest(true);
		fileDetailsVo.setIsReviewFile(true);
		List<String> filesToUpload=null;
		String errorMsg="";
		int retryCount=3;
		
		if(environment.getProperty("STUDIO_CLIENT")!= null && !(environment.getProperty("STUDIO_CLIENT").isEmpty())) {
			filesToUpload = batchDao.getFilesForBatch(batchFileUploadDto.getBatchId());
		}else {
			commonDao.saveAPILog(methodName, "BatchRF","Studio Plus Properties are not configured for batch ID "+ batchFileUploadDto.getBatchId(), null);
			logger.error("Studio Plus Properties are not configured");
			throw new Exception("Studio Plus Properties are not configured");
		}
		
		for(String fileName : filesToUpload){
			//update file name
			fileDetailsVo.setFileName(fileName);
			commonDao.saveAPILog(methodName, "BatchRF","File name to be uploaded in BatchRF:  " +CommonUtil.emptyIfNullOrLiteralNull(fileDetailsVo.getFileName()), null);
			try {
				if(batchFileUploadDto.getIsEnabledForAutomation() != null && batchFileUploadDto.getIsEnabledForAutomation() > 0) {
					if(batchFileUploadDto.getIsStudioPlusProjectFolderCreated() == null || batchFileUploadDto.getIsStudioPlusProjectFolderCreated() == 0) {
						errorMsg = errorMsg.isEmpty() ? errorMsg+"Project not onboarded on studio Plus. Files upload did not initiate for batch ID "+ batchFileUploadDto.getBatchId(): errorMsg;
						commonDao.saveAPILog(methodName, "BatchRF",errorMsg, null);
						throw new Exception(errorMsg);
					}
					
					fileDetailsVo.setDestinationSourceId(FileUploadDestinationEnum.STUDIO_PLUS.ordinal()); 
					File resultFile = new File(environment.getProperty("FILESERVER_OUTPATH"), fileName + ".pdf");
					commonDao.saveAPILog(methodName, "BatchRF","File Initiated with the result file name in BatchRF:  " +resultFile, null);
					if (resultFile.exists()) {
						fileDetailsVo = prepareUploadMetaData(fileDetailsVo, batchFileUploadDto);
						fileDetailsVo.setBatchId(batchFileUploadDto.getBatchId().intValue());
						FileUploadFinishResponseDto response=uploadToStudioPlus(fileDetailsVo, batchFileUploadDto, retryCount);
						if(response != null && response.getStatus() != null && response.getStatus().equalsIgnoreCase("ok")){
							commonDao.saveAPILog(methodName, "BatchRF","file upload status for batch "+ batchFileUploadDto.getBatchId()+" is " +response.getStatus(), null);
							batchDao.updateFileRefId(fileName, response.getFileReferenceId(), batchFileUploadDto.getBatchId());
						}else {
							errorMsg = batchFileUploadDto.getBatchId()+" | Received Null response while uploading this File to Studio+ : "+fileName+".pdf";
							commonDao.saveAPILog(methodName, "BatchRF",errorMsg, null);
							throw new Exception(errorMsg);
						}
					}else {
						errorMsg=batchFileUploadDto.getBatchId()+"| File : "+fileName+".pdf, "+"Not available on location.";
						commonDao.saveAPILog(methodName, "BatchRF",errorMsg, null);
						throw new Exception(errorMsg);
					}		
				}else {
					errorMsg = errorMsg.isEmpty() ? errorMsg+"Client not onboarded on studio Plus. Files upload did not initiate for batch ID "+ batchFileUploadDto.getBatchId(): errorMsg;
					commonDao.saveAPILog(methodName, "BatchRF",errorMsg, null);
					throw new Exception(errorMsg);
				}
			}catch (Exception e) {
				logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
				errorMsg = errorMsg.isEmpty() ? "Error Processing file upload for batch id " + batchFileUploadDto.getBatchId() +"\n" : errorMsg;
				errorMsg = errorMsg+"\n"+"Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage();
				commonDao.saveAPILog(methodName, "BatchRF",errorMsg, null);
			}
		}
				
		if(errorMsg.length()>0) {
			commonDao.saveAPILog(methodName, "BatchRF", "Error message length "+errorMsg.length()+" throwing for batchId : "+batchFileUploadDto.getBatchId(), null);
			throw new Exception(errorMsg);
		}
	}
	
	FileDataVO prepareUploadMetaData(FileDataVO fileDataVO, BatchFileUploadDto batchFileUploadDto){
		logger.info("AutomationTimercardService -> prepareUploadMetaData" + batchFileUploadDto.getBatchId());
		Calendar cal = Calendar.getInstance();
		SimpleDateFormat ft = new SimpleDateFormat("yyyy-MM-dd");
		String day = null;
		String month = null;
		String year = null;
		String metaAttributes = "{\"batchId\" : \"" + Long.toString(batchFileUploadDto.getBatchId()) + "\"}";
		Map<String, String> studioPlusMap = new HashMap<>();
		String[]filename=fileDataVO.getFileName().split("_");
		StringBuffer name = new StringBuffer();
		for(int i=0; i<filename.length-2; i++) {
			name.append(i==0 ? filename[i] : "_"+filename[i]);
		}
		fileDataVO.setUploadFileName(name.toString());
		try {
			cal.setTime(ft.parse(batchFileUploadDto.getWorkStartDate()));
			cal.add(Calendar.DATE, cal.get(Calendar.DAY_OF_WEEK) != Calendar.SATURDAY  ?  Calendar.FRIDAY - cal.get(Calendar.DAY_OF_WEEK) : 6 );
			//extracting day & Month of date, Month starts from 0
			day = cal.get(Calendar.DAY_OF_MONTH) < 10 ? "0"+cal.get(Calendar.DAY_OF_MONTH) : cal.get(Calendar.DAY_OF_MONTH)+"";
			month = (cal.get(Calendar.MONTH)+1 < 10 ? "0"+(cal.get(Calendar.MONTH)+1) : (cal.get(Calendar.MONTH)+1)+"");
			year= cal.get(Calendar.YEAR)+"";
		} catch (java.text.ParseException e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
		}
		studioPlusMap.put("CategoryName", ApplicationConstants.STUDIO_PLUS_CATEGORY_REVIEW);
		studioPlusMap.put("InvoiceType", ApplicationConstants.STUDIO_PLUS_INVOICE_TYPE_CLIENT_UPLOAD);
		studioPlusMap.put("WeekEnding", month+"/"+day+"/"+year);
		studioPlusMap.put("MetaAttributes", metaAttributes);
		fileDataVO.setStudioPlusMetadataMap(studioPlusMap);
		return fileDataVO;
	}
	
	@Override
	public Long updateReviewedPayload(AutomationInput input ) throws Exception{
		logger.info("AutomationTimercardService -> updateReviewedPayload");
		String methodName = new Throwable().getStackTrace()[0].getMethodName();        
		ObjectMapper mapper = new ObjectMapper();
		PayrollInput payrollIp = null;
		Map<String, Map<Integer, String>> enumMap = this.getEnumMap();
		AutomationPayrollInputDto inputDto;
		Long batchId, payrollInputId = 0L;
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
			for(String fileRefId : inputDto.getFileKeys()) {
				payrollInputDao.updateIsEmptyInput(batchId, fileRefId, 1);
			}
		}
		
		List<FileInputDto> fileInputIds=payrollInputDao.getFileInputIdsForRefIds(inputDto.getFileKeys());
		Integer clientId = Integer.parseInt(input.getProject().split("\\|")[1]);
		Integer projectId = Integer.parseInt(input.getProject().split("\\|")[2]);
		String comments = CommonUtil.emptyIfNullOrLiteralNull(input.getComments());

		List<ClientCoordinatorDto> coordList=null;
		String subject="";
		StringBuilder msg = new StringBuilder();
		Integer res=0;
		
		try {
			payrollIp = payrollInputDao.getDetailsByTrackingId(input.getPackageTrackingId());
			if(payrollIp!=null) {
				payrollIp.setPayrollInput(input.getPayrollInputStr());
				payrollIp.setPayrollInputSource(enumMap.get(sourceType).get(input.getSource()));
				payrollIp.setPayrollInputType(enumMap.get(inputType).get(input.getPayrollInputType()));
				payrollIp = payrollInputDao.saveOrUpdatePayrollInput(payrollIp, input.getIpcpUser());
				//Updating file review log
				for(FileInputDto fileInputDto : fileInputIds) {
					batchDao.saveFileReviewLog(fileInputDto.getFileInputId(), FileStatusEnum.Received_from_IPCP.getStatus(),
							String.valueOf(batchId), FileStatusEnum.Batch.getStatus(), input.getIpcpUser());
					if(!comments.isEmpty()){
						batchDao.saveFileReviewLog(fileInputDto.getFileInputId(), "Comments Received from IPCP : "+ comments, String.valueOf(batchId), FileStatusEnum.Batch.getStatus(), input.getIpcpUser());
					}
				}
				res=payrollInputDao.processReviewTimecards(payrollIp.getPayrollInputId(), input.getIpcpUser(), comments);
				commonDao.saveAPILog(methodName,"processReviewTimecards : "+batchId, "process review timecard response - " +res, input.getIpcpUser().toString());
				if(CommonUtil.nullCheck(res)>0) {
					if (res==4) {
						commonDao.saveAPILog(methodName,"processReviewTimecards : "+batchId, "Batch does not have status as 'In Progress-ING'", input.getIpcpUser().toString());
						payrollIp=null;
					}
				}else {
					throw new Exception("Error while processing Json");
				}
			}else {
				commonDao.saveAPILog(methodName,"updateReviewedPayload : "+batchId, "Duplicate Invocation : PayrollInput information is empty", input.getIpcpUser().toString());
			}
		} catch (Exception e) {
			commonDao.saveAPILog(methodName,"updateReviewedPayload : "+batchId, "Exception in Class : "+ ExceptionUtils.getStackTrace(e), null);
			for(FileInputDto fileInputDto : fileInputIds) {
				batchDao.saveFileReviewLog(fileInputDto.getFileInputId(), FileStatusEnum.Errored.getStatus(),
						String.valueOf(batchId), FileStatusEnum.Batch.getStatus(), input.getIpcpUser());
			}
			timecardDao.reOpenCancelledBatch(batchId, input.getIpcpUser());
			batchDao.updateBatchStatus(batchId, BatchStatus.ErrorING.getStatus(), input.getIpcpUser());
			payrollIp.setIsErrored(1);
			payrollInputDao.saveOrUpdatePayrollInput(payrollIp, input.getIpcpUser());
			//logger.error(batchId+" - Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
		payrollInputId = payrollIp == null ? 0 : payrollIp.getPayrollInputId();
		commonDao.saveAPILog(methodName,"updateReviewedPayload : "+batchId, "PayrollInputId is " + payrollInputId, input.getIpcpUser().toString());
		return payrollInputId;
	}
	
	
	@Override
	public void updatedReviewLogForBatchFiles(Long batchId, String status, Integer userId) {
		logger.info("AutomationTimercardService -> updatedReviewLogForBatchFiles" + batchId);
		List<Integer> fileInputIds=payrollInputDao.getFileInputIdsForBatch(batchId);
		for(Integer id : fileInputIds) {
			batchDao.saveFileReviewLog(id, status, String.valueOf(batchId), FileStatusEnum.Batch.getStatus(), userId);
		}	
	}
	
	@Override
	@Transactional
	public void updatedReviewLogByFileName(String fineName, String status, Long batchId, Integer updatedBy) {
		logger.info("AutomationTimercardService -> updatedReviewLogByFileName" + batchId);
		batchDao.updatedReviewLogByFileName(fineName, status, batchId, updatedBy);
	}
	
	@Override
	public SendTcDetailsResponse sendBatchTimecardsToIpcp(AuthResponse auth, String jsonObjStr, int retryCount, long batchId, int updateUser, Long payrollInputId) throws Exception {
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		commonDao.saveAPILog(methodName, "BatchRF","Sending Batch Timecards To Ipcp for batch "+batchId+" with retryCount : "+retryCount, null);
		String url = environment.getProperty("IPCP_BASE_URL")+URLConstants.SEND_BATCH_TIMECARDS_TO_IPCP; 
		SendTcDetailsResponse responseDetails=null;
		String jsonStr="";
		ObjectMapper objectMapper=CommonUtil.mapper;
		try {
			if(retryCount>0) {
				if(auth == null || auth.getAccessToken() == null) {
					try {
						auth = timecardService.authenticate("sendBatchTimecardsToIpcp");
					} catch (Exception e) {
						throw new ConnectionFailureException(e.getMessage());
					}
				}
				CloseableHttpClient client = HttpClients.createDefault();
				HttpPost httpPost = new HttpPost(url);
				//headers.put("Abp.TenantId", environment.getProperty("IPCP_TENANT_ID") );
				httpPost.setHeader("Accept", "*/*");
	            httpPost.setHeader("Content-type", "application/json");
	            httpPost.addHeader("Authorization", "Bearer " + auth.getAccessToken());
				//jsonStr=objectMapper.writeValueAsString(inputDto)
				JSONObject jsonObj = new JSONObject(jsonObjStr);
	            httpPost.setEntity(new StringEntity(jsonObj.toString()));
				//System.out.println(jsonObj.toString());
	            CloseableHttpResponse response = client.execute(httpPost);
	            commonDao.saveAPILog(methodName, "BatchRF","Response Status for batch "+batchId+" is : "+response.getStatusLine().getStatusCode(), null);
				if(response.getStatusLine().getStatusCode() == 200) {
					if(response.getEntity()!=null) {
						objectMapper.disable(DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES);
						responseDetails=objectMapper.readValue(EntityUtils.toString(response.getEntity()), SendTcDetailsResponse.class);
						commonDao.saveAPILog(methodName, "BatchRF","Response result for batch "+batchId+" is : "+responseDetails.getResult(), null);
						return responseDetails;
					}		
				}else {
					commonDao.saveAPILog(methodName,"BatchRF","Response for BatchId : | "+batchId+" | "+response.getStatusLine().getStatusCode()+"|"+response.getStatusLine().getReasonPhrase(), null);
					throw new ConnectionFailureException(response.getStatusLine().getStatusCode()+"|"+response.getStatusLine().getReasonPhrase());
				}
				/*
				 * if(4-retryCount<3) { throw new
				 * ConnectionFailureException("retry send bach to IPCP -"+ (4-retryCount)); }
				 */
			}
		}catch (ConnectionFailureException e) {
			int cnt = (retryCount==3 ? 1 :(retryCount==2 ? 2 : 3));
			updatedReviewLogForBatchFiles(batchId, "Retrying call to upload file to IPCP, for attempt - "+cnt, updateUser);
			retryCount-=1;
			Thread.sleep(10000);
			if(retryCount==0) {
				PayrollInput payrollInput = new PayrollInput();
				payrollInput = commonDao.getEntityById(PayrollInput.class, payrollInputId);
				payrollInput.setException("Error occurred in API : sendBatchTimecardsToIpcp:  " + e.getStackTrace()[1].getClassName() + " and Method : "+ e.getStackTrace()[1].getMethodName() + " : " + e.getMessage());
				payrollInputDao.saveOrUpdatePayrollInput(payrollInput, updateUser);
				commonDao.saveAPILog(methodName,"BatchRF","Exception thrown for batch "+batchId+ " after retry count - "+retryCount, null);				
				commonDao.saveAPILog(methodName,"BatchRF","Error occurred in API : sendBatchTimecardsToIpcp:  " + e.getStackTrace()[1].getClassName() + " and Method : "
						+ e.getStackTrace()[1].getMethodName() + " : " + e.getMessage()+ " | "+batchId, null);
				throw e;
			}
			// Calling the same method again while retrying
			sendBatchTimecardsToIpcp(auth, jsonObjStr, retryCount, batchId, updateUser, payrollInputId);
			
		}catch (Exception ex) {
			commonDao.saveAPILog(methodName,"BatchRF","Exception in Class : " + ex.getStackTrace()[1].getClassName() + " and Method : "
					+ ex.getStackTrace()[1].getMethodName() + " : " + ex.getMessage() + " | "+batchId, null);
			throw ex;
		}
		return responseDetails;
	}
	
	
	//@Retryable(value = Exception.class, maxAttempts = 3, backoff = @Backoff(delay = 2000))
	public FileUploadFinishResponseDto uploadToStudioPlus(FileDataVO fileDetailsVo, BatchFileUploadDto batchFileUploadDto, int retryCount) throws Exception{
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		commonDao.saveAPILog(methodName, "BatchRF","uploadToStudioPlus started with retryCount "+ retryCount +" for batchId "+batchFileUploadDto.getBatchId(), null);
		logger.info("AutomationTimecardServiceImpl -> uploadToStudioPlus - retryCount : "+retryCount);
		FileUploadFinishResponseDto response=null;
		try {
			if(retryCount>0) {
				response = studioPlusOrganizationService.uploadFileToStudioPlus(fileDetailsVo);
				return response;
			}
		}catch (Exception e) {
			int cnt = (retryCount==3 ? 1 :(retryCount==2 ? 2 : 3));
			int fileInputId=payrollInputDao.getReviewLogIdForFile(batchFileUploadDto.getBatchId(), fileDetailsVo.getFileName());
			batchDao.saveFileReviewLog(fileInputId, "Retrying call to upload file to Studio+, for attempt - "+cnt
					, String.valueOf(batchFileUploadDto.getBatchId()), FileStatusEnum.Batch.getStatus(), batchFileUploadDto.getUpdateUser());
			retryCount-=1;
			Thread.sleep(10000);
			if(retryCount==0) {
				payrollInputDao.updateStatusForFile(fileInputId, batchFileUploadDto.getUpdateUser());
				commonDao.saveAPILog(methodName, "BatchRF","Exception thrown after all the retries for batch " + batchFileUploadDto.getBatchId(), null);
				throw e;
			}
			uploadToStudioPlus(fileDetailsVo, batchFileUploadDto, retryCount);
		}
		
		return response;
	}
}
