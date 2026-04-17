/**
 * 
 */
package com.capspay.quartz.schedule;

import static com.capspay.utils.ApplicationConstants.EMPTY_STRING;
import static org.apache.commons.lang.StringEscapeUtils.escapeHtml;

import java.io.File;
import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.Calendar;
import java.util.Date;
import java.util.HashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.ResourceBundle;

import com.capspay.utils.CommonUtil;
import org.json.simple.parser.ParseException;
import org.json.simple.parser.JSONParser;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.env.Environment;
import org.springframework.stereotype.Component;

import com.capspay.controller.common.CommonController;
import com.capspay.dao.common.CommonDao;
import com.capspay.dao.eor.EorDao;
import com.capspay.dto.eor.CheckstubFmsDto;
import com.capspay.model.system.ScheduleErrorLog;
import com.capspay.quartz.schedule.vo.AuthResponse;
import com.capspay.quartz.schedule.vo.FMSDataVO;
import com.capspay.quartz.schedule.vo.FileDataVO;
import com.capspay.service.eor.EorEmployeeService;
import com.capspay.service.reports.SubmitReportService;
import com.capspay.utils.ApplicationConstants;
import com.capspay.utils.DateUtil;
import com.capspay.utils.EmailService;

import net.sf.jasperreports.engine.JasperExportManager;

/**
 * @author vyella
 *
 */
@Component("automateCheckStubService")
public class AutomateCheckStubService {
	//private static final Logger logger = LoggerFactory.getLogger(AutomateCheckStubService.class);

	@Autowired
	EorEmployeeService eorEmployeeService;

	@Autowired
	EorDao eorDao; 

	@Autowired
	SubmitReportService submitReportService;

	@Autowired
	Environment environment;

	@Autowired
	UploadAPIService uploadAPIService;

	@Autowired
	EmailService emailService;
	
	@Autowired
	CreateOrgServiceV2 createOrgServiceV2;
	
	@Autowired
	CommonDao commonDao;	
	
	@Autowired
	CommonController commonController;

	public String processCheckstubGenerateAutomation() {
		commonDao.saveScheduleJobLog(null, "chkStub", ("Entry into processCheckstubGenerateAutomation , Process Started At : " + new Date().toString()));

		//logger.info("Entry into processCheckstubGenerateAutomation , Process Started At : " + new Date().toString());
		String paramId=ApplicationConstants.EMPTY_STRING;
		String jobType="chkStub";
		try {
			int isCheckIntervalEnabled = 0;
			String interval = new SimpleDateFormat("HH:mm").format(Calendar.getInstance().getTime());
			String scheduleStatus = environment.getProperty("CHECKSTUB_SCHEDULE_JOB");
			if (scheduleStatus != null && scheduleStatus.equals("true")) {
				String scheduleJob = ScheduleErrorLog.CHECKSTUB_REPORTS_CATEGORY_TYPE;
				isCheckIntervalEnabled = eorDao.fetchScheduleJobIntervalDetails(interval,scheduleJob);
			}
			ResourceBundle resource = ResourceBundle.getBundle("buildInfo");
			String environmentName = resource.getString("serverEnvironment");
			if (isCheckIntervalEnabled == 1) {
				this.processCheckstubUpload(interval);
			}else {
				return null;
			}
		} catch (Exception e) {
			commonDao.saveScheduleJobLog(paramId, jobType, "Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			//logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());

			SimpleDateFormat format = new SimpleDateFormat("yyyy-MM-dd hh:mm:ss aa");
			Date date = new Date();
			ResourceBundle resource = ResourceBundle.getBundle("buildInfo");
			String serverEnvironment = resource.getString("serverEnvironment");
			String environmentName = "";
			if (!"PROD".equals(serverEnvironment)) {
				environmentName = serverEnvironment;
			}
			System.out.println("environmentName : " + environmentName);
			String subject = "Errored: Upload Check Stub to FMS - " + environmentName + "" + format.format(date);
			emailService.sendEmail(environment.getProperty("FMS_UPLOAD_SCHEDULE_NOTIFICATION_EMAIL"), null, subject,
					"Schedule job failed due to Error : " + e.getLocalizedMessage());
		}
		return null;
	}

	

	private void createCheckStubOrg(CheckstubFmsDto checkstubFmsDto, FileDataVO fileDetailsVo, AuthResponse authResponse) throws Exception {
		    fileDetailsVo.setProjectOrganizationId(checkstubFmsDto.getProjectOrgId());
			fileDetailsVo.setClientId(checkstubFmsDto.getClientId().intValue());
			fileDetailsVo.setClientName(checkstubFmsDto.getClientName());
			fileDetailsVo.setClientOrganizationId(checkstubFmsDto.getClientOrgId());
			fileDetailsVo.setClientParentId(checkstubFmsDto.getParentClientId());
			fileDetailsVo.setClientParentOrgId(checkstubFmsDto.getParentClientOrgId());
			fileDetailsVo.setClientParentName(checkstubFmsDto.getParentClientName());
			fileDetailsVo.setProjectId(checkstubFmsDto.getProjectId().intValue());
			fileDetailsVo.setProjectName(checkstubFmsDto.getProjectTitle());
			fileDetailsVo = createOrgServiceV2.createOrg(fileDetailsVo,authResponse);
		
		
	}

	public String processCheckstubGenerateAutomation(String checkNumber, Integer eorEmployeeId)  {
		commonDao.saveScheduleJobLog(checkNumber, "chkStub", "Entry into processCheckstubGenerateAutomation , Process Started At : " + new Date().toString());
		
		//logger.info("Entry into processCheckstubGenerateAutomation , Process Started At : " + new Date().toString());
		try {
			Calendar cal = Calendar.getInstance(Locale.getDefault());

			//String scheduleStatus = environment.getProperty("DD_POS_SCHEDULE_JOB");
			List<CheckstubFmsDto>  checkstubList = null;
			//if(scheduleStatus != null && scheduleStatus.equals("true")) {
			checkstubList = eorDao.fetchCheckstubEmpDetails(checkNumber);
			for(CheckstubFmsDto checkstubFmsDto : checkstubList) {
				if(eorEmployeeId.intValue() != checkstubFmsDto.getEmployeeId().intValue()) {
					continue;
				}
				System.out.println(checkstubFmsDto.toString());
				Map<String, String> reportMap = this.checkStubReport( 1, "SCHEDULE_USER", checkstubFmsDto);
				if (reportMap.containsKey("ERROR")) {
					throw new Exception(reportMap.get("ERROR").toString());
				}
				if(reportMap.isEmpty()) {
					break;
				}
				File resultFile = new File(environment.getProperty("FILESERVER_OUTPATH"), checkstubFmsDto.getCheckNumber() + ".pdf");
				File jprintFile = new File(environment.getProperty("FILESERVER_TMPPATH"), checkstubFmsDto.getCheckNumber() + ".jprint" );
				JasperExportManager.exportReportToPdfFile(jprintFile.getAbsolutePath(), resultFile.getAbsolutePath());
				FileDataVO fileDetailsVo = new FileDataVO();
				fileDetailsVo.setFileName(checkstubFmsDto.getCheckNumber().toString());
				fileDetailsVo.setProjectOrganizationId(Integer.parseInt(environment.getProperty("ORGANIZATION_ID")));
				fileDetailsVo.setPaySheetId(checkstubFmsDto.getPaySheetId());
				fileDetailsVo.setIsInvoiceReport(false);
				fileDetailsVo.setStudioPlusRequest(false);
				Map<String, Object> map = prepareUploadEmployeeCheckMetaData(checkstubFmsDto);
				if(checkstubFmsDto.getIsSentToGL() != null && checkstubFmsDto.getIsSentToGL() == true) {
					String fileId = uploadAPIService.uploadCall(fileDetailsVo, map);
					if(resultFile.exists()) {
						resultFile.delete();
					}
					if(jprintFile.exists()) {
						jprintFile.delete();
					}
					return fileId;
				} else {
					return ApplicationConstants.CAPS_FILE + "#" + reportMap.get("reportAuditId");
				}

			}
			//}
		} catch (Exception e) {
			commonDao.saveScheduleJobLog(checkNumber, "chkStub", "Exception during processCheckstubGenerateAutomation  " + e.getMessage());
			//logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
		}
		return null;
	}

	private Map<String, String> checkStubReport(Integer isCheckStub, String userName, CheckstubFmsDto checkstubFmsDto) throws Exception {
		//logger.info("SubmitReportController -> generateReports");
		Integer reportId = 0;
		reportId = submitReportService.getCheckStubReportId(CommonUtil.nullCheck(checkstubFmsDto.getCheckNumber()));
		Map<String, String> params = new HashMap<String, String>();
		if(reportId == null) {
			return params;
		}
		params.put("pCheckNumber_from", checkstubFmsDto.getCheckNumber().toString());
		params.put("pCheckNumber_to", checkstubFmsDto.getCheckNumber().toString());
		params.put("pSSN_from", checkstubFmsDto.getSsn());
		params.put("pSSN_to", checkstubFmsDto.getSsn());
		params.put("pUserId", checkstubFmsDto.getUpdatedBy() + EMPTY_STRING);
		params.put("peor", checkstubFmsDto.getEorId() + EMPTY_STRING);
		params.put("pCheckStub", isCheckStub + EMPTY_STRING);
		params.put("reportId", reportId + EMPTY_STRING);
		params.put("exportDirectory", "/var/export_dir");
		params.put("isCrystal", "0");
		params.put("pdfOnly", "1");
		params.put("reportName", userName);
		params.put("reportSubmitType", "UserSubmitted");
		params.put("userViewable", "1");
		params.put("exportDirectory", "1");
		return submitReportService.executorWithTimeout(
				() -> submitReportService.buildReportForFMS(params), "buildReportForFMS"
		);
	}

	private Map<String, Object> prepareUploadEmployeeCheckMetaData(CheckstubFmsDto checkstubFmsDto) throws ParseException{
		Map<String, Object> map = new HashMap<>();
		SimpleDateFormat formatter = new SimpleDateFormat("yyyy-MM-dd"); 
		String uploadedDate = formatter.format(new Date()); 
		JSONParser parser = new JSONParser();
		org.json.simple.JSONArray json = (org.json.simple.JSONArray)parser.parse(environment.getProperty("EMPCHK_META_DATA"));
		for (int i = 0; i < json.size(); i++) {
			org.json.simple.JSONObject obj = (org.json.simple.JSONObject) json.get(i);
			if(obj.get("Batch") != null) {
				map.put(obj.get("Batch").toString(), checkstubFmsDto.getBatchId());
			}
			if(obj.get("CheckGross") != null) {
				map.put(obj.get("CheckGross").toString(), checkstubFmsDto.getCheckGross() == null ? 0 : checkstubFmsDto.getCheckGross());
			}
			if(obj.get("CheckName") != null) {
				map.put(obj.get("CheckName").toString(), checkstubFmsDto.getCheckName());
			}
			if(obj.get("CheckNumber") != null) {
				map.put(obj.get("CheckNumber").toString(), checkstubFmsDto.getCheckNumber());
			}
			
			if(obj.get("CheckStatus") != null) {
				map.put(obj.get("CheckStatus").toString(), checkstubFmsDto.getCheckStatus());
			}
			if(obj.get("ClearDate") != null) {
				map.put(obj.get("ClearDate").toString(), checkstubFmsDto.getClearDate() == null ? "" : checkstubFmsDto.getClearDate());
			}
			if(obj.get("ClientId") != null) {
				map.put(obj.get("ClientId").toString(), checkstubFmsDto.getClientId());
			}			
			if(obj.get("EmployeeId") != null) {
				map.put(obj.get("EmployeeId").toString(), checkstubFmsDto.getEmployeeId());
			}
			if(obj.get("EmployeeName") != null) {
				map.put(obj.get("EmployeeName").toString(),
			checkstubFmsDto.getEmployeeName()== null? checkstubFmsDto.getFirstName() + " , " + checkstubFmsDto.getLastName() == null ? "" : checkstubFmsDto.getLastName():checkstubFmsDto.getEmployeeName());
			}
			if(obj.get("EORId") != null) {
				map.put(obj.get("EORId").toString(), checkstubFmsDto.getEorId());
			}
			if(obj.get("FirstName") != null) {
				map.put(obj.get("FirstName").toString(), checkstubFmsDto.getFirstName() == null ? "" : checkstubFmsDto.getFirstName());
			}
			if(obj.get("LastName") != null) {
				map.put(obj.get("LastName").toString(), checkstubFmsDto.getLastName() == null ? "" : checkstubFmsDto.getLastName());
			}
			if(obj.get("NetAmount") != null) {
				map.put(obj.get("NetAmount").toString(), checkstubFmsDto.getCheckAmount());
			}
			if(obj.get("PayDate") != null) {
				map.put(obj.get("PayDate").toString(), checkstubFmsDto.getPayDate());
			}
			if(obj.get("ProdCoName") != null) {
				map.put(obj.get("ProdCoName").toString(), checkstubFmsDto.getProdcoName());
			}
			if(obj.get("ProjectId") != null) {
				map.put(obj.get("ProjectId").toString(), checkstubFmsDto.getProjectId());
			}
			if(obj.get("ProjectName") != null) {
				map.put(obj.get("ProjectName").toString(), checkstubFmsDto.getProjectTitle());
			}
			if(obj.get("SSNNumber") != null) {
				map.put(obj.get("SSNNumber").toString(), checkstubFmsDto.getSsn());
			}
			if(obj.get("TaxYear") != null) {
				map.put(obj.get("TaxYear").toString(), checkstubFmsDto.getTaxYear());
			}
			if(obj.get("UploadedDate") != null) {
				map.put(obj.get("UploadedDate").toString(), uploadedDate);
			}
			if(obj.get("WeekEndingDate") != null) {
				map.put(obj.get("WeekEndingDate").toString(), checkstubFmsDto.getWeekEndingDate() == null ? checkstubFmsDto.getWorkEndDate():checkstubFmsDto.getWeekEndingDate());
			}
			if(obj.get("WorkEndDate") != null) {
				map.put(obj.get("WorkEndDate").toString(), checkstubFmsDto.getWorkEndDate());
			}
			if(obj.get("WorkStartDate") != null) {
				map.put(obj.get("WorkStartDate").toString(), checkstubFmsDto.getWorkStartDate());
			}
			if(obj.get("PaymentStatus") != null) {
				map.put(obj.get("PaymentStatus").toString(), checkstubFmsDto.getIsVoided() == null?0: checkstubFmsDto.getIsVoided());
			}
		}
		return map;
	}
	public void processCheckstubUpload(String interval) throws Exception {
		StringBuilder errorMessagesList = new StringBuilder();
		String paramId = ApplicationConstants.EMPTY_STRING;
		String jobType = "chkStub";
		ArrayList<Integer> duplicateChecks = new ArrayList<Integer>();
		int iterationCount = 1;
		ResourceBundle resource = ResourceBundle.getBundle("buildInfo");
		String environmentName = resource.getString("serverEnvironment");
		List<CheckstubFmsDto> checkstubList = null;
		Map<String, FMSDataVO> responseMap = new HashMap<String, FMSDataVO>();
		// get list of files generated by date
		checkstubList = eorDao.fetchCheckstubEmpDetails(null);

		//Token timeout last for 24 hrs, hence generating single token per scheduled call
		AuthResponse authResponse = commonController.fmsAuthentication("chkStub");

		for (CheckstubFmsDto checkstubFmsDto : checkstubList) {
			paramId = checkstubFmsDto.getCheckNumber() + "";
			jobType = checkstubFmsDto.getCheckNumber() == null ? "invp" : "chkStub";
			try {
				if (checkstubFmsDto.getCheckNumber() != null) {
					if (duplicateChecks.contains(checkstubFmsDto.getCheckNumber().intValue())) {
						continue;
					} else {
						duplicateChecks.add(checkstubFmsDto.getCheckNumber().intValue());
					}
					iterationCount++;
				}
				File AdhocCheckFile = new File(environment.getProperty("MOUNT_PATH") + "/AdhocChecks/",
						checkstubFmsDto.getCheckNumber() + ".pdf");

				if (checkstubFmsDto.getIsOverride() && !AdhocCheckFile.exists()) {
					commonDao.saveScheduleJobLog(paramId, jobType, "Adhoc Check File not available");
					continue;
				}
				if (!AdhocCheckFile.exists()) {
					Map reportMap = this.checkStubReport(1, "SCHEDULE_USER", checkstubFmsDto);
					if (reportMap.containsKey("ERROR")) {
						commonDao.saveScheduleJobLog(paramId, jobType, "checkStub Report error " + reportMap.get("ERROR").toString());
						throw new Exception(reportMap.get("ERROR").toString());
					}
					if (reportMap.isEmpty()) {
						continue;
					}

					File resultFile = new File(environment.getProperty("FILESERVER_OUTPATH"),
							checkstubFmsDto.getCheckNumber() + ".pdf");
					File jprintFile = new File(environment.getProperty("FILESERVER_TMPPATH"),
							checkstubFmsDto.getCheckNumber() + ".jprint");
					JasperExportManager.exportReportToPdfFile(jprintFile.getAbsolutePath(),
							resultFile.getAbsolutePath());
				} else {
					commonDao.saveScheduleJobLog(paramId, jobType, "Adhoc Check File available");
				}
				FileDataVO fileDetailsVo = new FileDataVO();
				fileDetailsVo.setFileName(checkstubFmsDto.getCheckNumber().toString());
				fileDetailsVo.setProjectOrganizationId(
						Integer.parseInt(environment.getProperty("ORGANIZATION_ID")));
				fileDetailsVo.setPaySheetId(checkstubFmsDto.getPaySheetId());
				if (checkstubFmsDto.getIsOverride() == true && checkstubFmsDto.getFileRefId() != null) {
					fileDetailsVo.setFileRefId(checkstubFmsDto.getFileRefId());
				}
				fileDetailsVo.setIsOverride(checkstubFmsDto.getIsOverride());
				fileDetailsVo.setCheckNumber(checkstubFmsDto.getCheckNumber().toString());

				//this.createCheckStubOrg(checkstubFmsDto, fileDetailsVo);
				fileDetailsVo.setProjectOrganizationId(checkstubFmsDto.getProjectOrgId());
				fileDetailsVo.setClientId(checkstubFmsDto.getClientId().intValue());
				fileDetailsVo.setClientName(checkstubFmsDto.getClientName());
				fileDetailsVo.setClientOrganizationId(checkstubFmsDto.getClientOrgId());
				fileDetailsVo.setClientParentId(checkstubFmsDto.getParentClientId());
				fileDetailsVo.setClientParentOrgId(checkstubFmsDto.getParentClientOrgId());
				fileDetailsVo.setClientParentName(checkstubFmsDto.getParentClientName());
				fileDetailsVo.setProjectId(checkstubFmsDto.getProjectId().intValue());
				fileDetailsVo.setProjectName(checkstubFmsDto.getProjectTitle());

				Map<String, Object> map = null;

				map = prepareUploadEmployeeCheckMetaData(checkstubFmsDto);

				paramId = fileDetailsVo.getCheckNumber() == null ? escapeHtml(checkstubFmsDto.getCheckNumber().toString()) : escapeHtml(fileDetailsVo.getCheckNumber());

				commonDao.saveScheduleJobLog(paramId, jobType, "Upload Call Started, Interval " + interval + "Iteration :" + iterationCount);
				responseMap = uploadAPIService.uploadCall(fileDetailsVo, map, responseMap, authResponse);
				commonDao.saveScheduleJobLog(paramId, jobType, "Upload Call Completed, Interval " + interval + "Iteration :" + iterationCount);

				if (responseMap.get("FMS-DATA").isUploadedtoFMS()) {
					if (!AdhocCheckFile.exists()) {
						File resultFile = new File(environment.getProperty("FILESERVER_OUTPATH"),
								checkstubFmsDto.getCheckNumber() + ".pdf");
						if (resultFile.exists()) {
							resultFile.delete();
						}
						File jprintFile = new File(environment.getProperty("FILESERVER_OUTPATH"),
								checkstubFmsDto.getCheckNumber() + ".jprint");
						if (jprintFile.exists()) {
							jprintFile.delete();
						}
					} else {
						AdhocCheckFile.delete();
					}
				} else {
					commonDao.saveScheduleJobLog(paramId, jobType, "fail to to upload");
				}
			} catch (Exception e) {

				commonDao.saveScheduleJobLog(paramId, jobType, "Exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method : " + e.getStackTrace()[1].getMethodName() + " : " + e.getMessage() + "-" + interval + "Iteration :" + iterationCount);
				//logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());

				if (e.getMessage() != null && !e.getMessage().isEmpty()) {
					errorMessagesList.append(e.getMessage()).append(" \n");
					ScheduleErrorLog fmsErrorLog = new ScheduleErrorLog();
					if (checkstubFmsDto.getCheckNumber() != null) {
						fmsErrorLog.setKeyValue(String.valueOf(checkstubFmsDto.getCheckNumber()));
					}
					fmsErrorLog.setErrorMessage(e.getMessage());
					fmsErrorLog.setDeleted(0);
					fmsErrorLog.setUpdateDatetime(new Date());
					submitReportService.saveErrorLogData(fmsErrorLog, ScheduleErrorLog.CHECKSTUB_REPORTS_CATEGORY_TYPE);
				}
			}
		}
		if (!checkstubList.isEmpty()) {
			commonDao.saveScheduleJobLog(null, "chkStub", "FMS Checkstub Schedule Ended  at " + new Date() + " interval: " + interval);
			//System.out.println("FMS Checkstub Schedule Ended  at "+new Date()+" interval: "+interval);
		}
		if (errorMessagesList.length() > 0) {
			environmentName = resource.getString("serverEnvironment");
			SimpleDateFormat format = new SimpleDateFormat("yyyy-MM-dd hh:mm:ss aa");
			Date date = new Date();
			System.out.println("environmentName : " + environmentName);
			String subject = "Errored: Upload Check Stub to FMS - " + environmentName + " "
					+ format.format(date);
			emailService.sendEmail(environment.getProperty("FMS_UPLOAD_SCHEDULE_NOTIFICATION_EMAIL"), null,
					subject, "Schedule job failed due to Error : " + errorMessagesList.toString());
		}

	}
}
