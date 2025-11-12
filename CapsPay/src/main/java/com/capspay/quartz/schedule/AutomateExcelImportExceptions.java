package com.capspay.quartz.schedule;

import com.capspay.controller.reports.SubmitReportController;
import com.capspay.dao.common.CommonDao;
import com.capspay.dao.eor.EorDao;
import com.capspay.dao.reports.ReportGroupDetailDao;
import com.capspay.dto.gtn.FileAttachmentDto;
import com.capspay.dto.reports.ReportParamSubmitReport;
import com.capspay.service.reports.SubmitReportService;
import com.capspay.utils.ApplicationConstants;
import com.capspay.utils.EmailService;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.env.Environment;
import org.springframework.stereotype.Component;

import java.io.File;
import java.io.IOException;
import java.text.SimpleDateFormat;
import java.time.DayOfWeek;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.Calendar;
import java.util.List;
import java.util.Map;
import java.util.ResourceBundle;
import java.time.LocalDate;

@Component("automateExcelImportExceptions")
public class AutomateExcelImportExceptions {

    private static final Logger logger = LoggerFactory.getLogger(AutomateExcelImportExceptions.class);
    private final Environment environment;
    @Autowired
    public AutomateExcelImportExceptions(Environment environment) {
        this.environment = environment;
    }

    @Autowired
    private EorDao eorDao;
    @Autowired
    private CommonDao commonDao;
    @Autowired
    SubmitReportController submitReportController;
    @Autowired
    SubmitReportService submitReportService;
    @Autowired
    private EmailService emailService;
    @Autowired
    ReportGroupDetailDao reportGroupDetailDao;


    String scheduleJob = "Excel_Import_Exception_Report";

    public void generateExcelImportExceptions() throws Exception {
        String methodName = new Throwable().getStackTrace()[0].getMethodName();
        try {
            commonDao.saveAPILog(methodName, scheduleJob, "Generate Excel Import Exceptions Report process STARTED - " + 1, "");
            int isCheckIntervalEnabled = 1;
            String interval = new SimpleDateFormat("HH:mm").format(Calendar.getInstance().getTime());
            isCheckIntervalEnabled = eorDao.fetchScheduleJobIntervalDetails(interval, scheduleJob);
            if (isCheckIntervalEnabled == 0) {
                commonDao.saveAPILog(methodName, scheduleJob, "Job not triggered for the interval  - " + 1, "");
                return;
            }

            //Calling Excel Import Exceptions Report
            LocalDate toDate = LocalDate.now().minusDays(1);
            LocalDate fromDate = toDate.minusDays(6);
            /*if(toDate.getDayOfWeek() == DayOfWeek.MONDAY) {
                fromDate = toDate.minusDays(3); // If today is Monday, go back to Friday
            }*/

            ReportParamSubmitReport reportParams = new ReportParamSubmitReport();
            DateTimeFormatter dateFormatter = DateTimeFormatter.ofPattern("yyyy-MM-dd");
            DateTimeFormatter scheduleEmaildateFormatter = DateTimeFormatter.ofPattern("MM-dd-yyyy");

            reportParams = prepareExcelExceptionParams(reportParams, fromDate.format(dateFormatter), toDate.format(dateFormatter));

            ObjectMapper objectMapper = new ObjectMapper();
            commonDao.saveAPILog(methodName, scheduleJob, "Submit report found for Excel Import Exceptions ", "");
            String jsonString = objectMapper.writeValueAsString(reportParams);
            Map<String, String> reportDetaisl = submitReportController.submitReport(jsonString);
            boolean hasErrorKey = reportDetaisl.keySet().stream().anyMatch(key -> key.toLowerCase().contains("error"));
            if (hasErrorKey) {
                commonDao.saveAPILog(methodName, scheduleJob, "Excel Import Exceptions schedule report has an issue with the error " + reportDetaisl.get("ERROR"), "");
            } else {
                String folderPath = environment.getProperty("FILESERVER_OUTPATH");
                String fileName =reportDetaisl.get("fileName") + ".xls";
                commonDao.saveAPILog(methodName, scheduleJob, "Excel Import Exceptions schedule report successfully executed File Name is :  - " + fileName, "");

                // Extract the date part using regex
                String oldDatePart = fileName.replaceAll(".*?(\\d{4}-\\d{2}-\\d{2}).*", "$1");

                // Parse and format the date
                LocalDate date = LocalDate.parse(oldDatePart, dateFormatter);
                String newDatePart = date.format(scheduleEmaildateFormatter);

                // Replace the old date with the new formatted date
                String scheduleEmailFileName = fileName.replace(oldDatePart, newDatePart);

                FileAttachmentDto fileAttachDto = new FileAttachmentDto();
                fileAttachDto.setFileName("CAPS_"+scheduleEmailFileName);  //CPY-1394: used the new formatted date for the file name to be displayed in the email
                fileAttachDto.setFile(new File(folderPath+ File.separator +fileName));
                List<FileAttachmentDto> fileAttachList = new ArrayList<>();
                fileAttachList.add(fileAttachDto);
                if(fileAttachDto != null && fileAttachDto.getFile() != null && fileAttachDto.getFile().exists() && fileAttachDto.getFile().length() > 0)
                {
                    commonDao.saveAPILog(methodName, "File attached", "Excel Import Exceptions schedule report FIle Attachment Length :  - " + fileAttachDto.getFile().length(), "");
                }

                ResourceBundle resource = ResourceBundle.getBundle("buildInfo");
                String serverEnvironment = resource.getString("serverEnvironment");
                String environmentName = "";
                if (!"PROD".equals(serverEnvironment)) {
                    environmentName = " in " + serverEnvironment;
                }
                StringBuilder msg = new StringBuilder();
                String subject = "CAPS Import Excel Mapping Exception report - " + environmentName + ", From  " + fromDate.format(scheduleEmaildateFormatter) + " To " + toDate.format(scheduleEmaildateFormatter) + "";
                msg.append("Please find the attached report for the import excel mapping exceptions in the " + environmentName).append("environment from ").append(fromDate.format(scheduleEmaildateFormatter)).append(" to ").append(toDate.format(scheduleEmaildateFormatter)).append(".\n\n");
                msg.append("\nThanks\nCapsPay Team");
                emailService.sendEmailWithAttachments(environment.getProperty(ApplicationConstants.IMPORT_EXCEPTION_REPORT_EMAIL),environment.getProperty(ApplicationConstants.IMPORT_EXCEPTION_REPORT_EMAIL), subject, msg.toString(), fileAttachList);
                commonDao.saveAPILog(methodName, "Sending Email", "Excel_Import_Exception_Report Job Email sent successfully ", "");
            }

        } catch (Exception e) {
            commonDao.saveAPILog(methodName, "Exception", "Exception message : " +e.getStackTrace() , "");
            sendMail("Caps Import Excel Mapping Exceptions Report Job has been failed for below reason :"+ e.getMessage(), "CAPS Import Excel Mapping Exception report Generation Process Failed");
            logger.error("Exception in Class : Excel Import Exceptions Report Generation Process Failed");
            throw new Exception("Excel Import Exceptions Report Generation Process Failed");

        }

    }

    public void sendMail(String msg, String subject){
        ResourceBundle resource = ResourceBundle.getBundle("buildInfo");
        String serverEnvironment = resource.getString("serverEnvironment");
        String environmentName = "";
        if (!"PROD".equals(serverEnvironment)) {
            environmentName = serverEnvironment;
        }
        emailService.sendEmail(environment.getProperty(ApplicationConstants.IMPORT_EXCEPTION_REPORT_EMAIL), null, subject +" - "+environmentName, msg);

    }

    private ReportParamSubmitReport prepareExcelExceptionParams(ReportParamSubmitReport reportParams, String fromDate, String toDate) {
        Integer reportID = reportGroupDetailDao.getReportIdByName("Import Excel Mapping Exception Report");
        reportParams.setPOffice(null);
        reportParams.setPClient_from(null);
        reportParams.setPProject_from(null);
        reportParams.setPInvoiceGroup_from(null);
        reportParams.setPInvoiceGroup_to(null);
        reportParams.setPInvoice_from(null);
        reportParams.setPInvoice_to(null);
        reportParams.setPCPJob_from(null);
        reportParams.setPBatch_from(null);
        reportParams.setPBatch_to(null);
        reportParams.setPWorkState_from(null);
        reportParams.setPResState(null);
        reportParams.setPInvoiceDate_from(null);
        reportParams.setPInvoiceDate_to(null);
        reportParams.setPWorkDate_from(null);
        reportParams.setPWorkDate_to(null);
        reportParams.setPAggregateBy(null);
        reportParams.setPPrintParams("true");
        reportParams.setPRptFmt("xlsx");
        reportParams.setPCreatedDate_from(fromDate);
        reportParams.setPCreatedDate_to(toDate);
        reportParams.setReportId(reportID);
        reportParams.setIsCrystal(0);
        reportParams.setPdfOnly(0);
        reportParams.setUserViewable(1);
        reportParams.setPUserId(54592);
        reportParams.setPeor(1);
        reportParams.setReportSubmitType("ScheduleJob");
        return reportParams;
    }

}
