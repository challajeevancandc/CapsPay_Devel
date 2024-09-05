package com.capspay.quartz.schedule;

import com.capspay.dao.common.CommonDao;
import com.capspay.dao.eor.EorDao;
import com.capspay.dto.eor.ExperianExportRequestDto;
import com.capspay.utils.EmailService;
import java.util.ResourceBundle;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.env.Environment;
import org.springframework.stereotype.Component;

import java.io.*;
import java.sql.CallableStatement;
import java.sql.Clob;
import java.sql.Connection;
import java.sql.SQLException;
import java.text.SimpleDateFormat;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.Calendar;
import java.util.Date;
import java.util.List;
import java.util.Map;

@Component("automateUploadExperianExportFileService")
public class AutomateUploadExperianExportFileService {

    private static final Logger logger = LoggerFactory.getLogger(AutomateUploadExperianExportFileService.class);

    @Autowired
    private Environment environment;

    @Autowired
    private EorDao eorDao;

    @Autowired
    private CommonDao commonDao;


    @Autowired
    private EmailService emailService;

    String scheduleJob = "Experian_Export";
    public void exportExperianGeneratedFiles() throws IOException {
        String methodName = new Throwable().getStackTrace()[0].getMethodName();
        commonDao.saveAPILog(methodName, scheduleJob, "Experiant Export process STARTED - " + 1, "");
        int isCheckIntervalEnabled = 1;
        String interval = new SimpleDateFormat("HH:mm").format(Calendar.getInstance().getTime());
        isCheckIntervalEnabled = eorDao.fetchScheduleJobIntervalDetails(interval, scheduleJob);
        if (isCheckIntervalEnabled == 0) {
            commonDao.saveAPILog(methodName, scheduleJob, "Job not triggered for the interval  - " + 1, "");
            return;
        }
        Integer expUserId = 37600; // export User Id
        if (isCheckIntervalEnabled == 1) {
             experianJobProcess();
        }
    }
        public void experianJobProcess(){
            String methodName = new Throwable().getStackTrace()[0].getMethodName();
            Integer expUserId = 37600; // export User Id
            String fileName = "";
            try {
                int[] eorType = {1, 3};
                for (int i = 0; i < eorType.length; i++) {
                    ExperianExportRequestDto experianExportRequestDto = new ExperianExportRequestDto();
                    experianExportRequestDto.setInvoiceGroupFrom(null);
                    experianExportRequestDto.setInvoiceGroupTo(null);
                    experianExportRequestDto.setInvoiceDateFrom(null);
                    experianExportRequestDto.setInvoiceDateTo(null);
                    experianExportRequestDto.setReportFormat("TXT");
                    experianExportRequestDto.setUserId(expUserId);
                    experianExportRequestDto.setEorId(eorType[i]);
                    String folderPath = environment.getProperty("EXPERIAN_PATH");
                    String archiveFolderPath = environment.getProperty("EXPERIAN_PATH") + "archive/";
                    String eorTypePathNumber = "CAPS_00037128_17679_";
                    if (eorType[i] == 3) {
                        eorTypePathNumber = "PAI_00037128_17697_";
                    }
                    int[] expType = {1, 2, 3};
                    for (int j = 0; j < expType.length; j++) {
                        experianExportRequestDto.setFileType(expType[j]);
                        List<Map<String, Object>> expEmployeeTypeResponseDto = eorDao.exportExperianGeneratedFiles(experianExportRequestDto);
                        String filePath = "";
                        String archiveFilePath = "";
                        DateTimeFormatter dateFormatter = DateTimeFormatter.ofPattern("yyyyMMdd HHmmss");
                        String timestamp = LocalDateTime.now().format(dateFormatter);
                        String staticFilePath = folderPath + "CastandCrew_" + eorTypePathNumber;
                        timestamp = timestamp.replaceAll(" ", "_");
                        String staticArchiveFilePath = archiveFolderPath + "CastandCrew_" + eorTypePathNumber;
                        if (expType[j] == 1) {
                            filePath = staticFilePath + timestamp + "_EMPLOYEEPAYROLL_EESV1" + ".txt";
                            archiveFilePath = staticArchiveFilePath + timestamp + "_EMPLOYEEPAYROLL_EESV1" + ".txt";
                            fileName = fileName + "  CastandCrew_" + eorTypePathNumber  + timestamp + "_EMPLOYEEPAYROLL_EESV1" + ".txt" +"\n";
                        } else if (expType[j] == 2) {
                            filePath = staticFilePath + timestamp + "_LOCATION_EESV1" + ".txt";
                            archiveFilePath = staticArchiveFilePath + timestamp + "_LOCATION_EESV1" + ".txt";
                            fileName = fileName + "  CastandCrew_" + eorTypePathNumber  + timestamp + "_LOCATION_EESV1" + ".txt"+"\n";
                        } else if (expType[j] == 3) {
                            filePath = staticFilePath + timestamp + "_PAYCODE_EESV1" + ".txt";
                            archiveFilePath = staticArchiveFilePath + timestamp + "_PAYCODE_EESV1" + ".txt";
                            fileName = fileName + "  CastandCrew_" + eorTypePathNumber  + timestamp + "_PAYCODE_EESV1" + ".txt"+"\n";
                        }
                        commonDao.saveAPILog(methodName, scheduleJob, "File Path Name for  EXPERIANEXPORT JOb is  - " + filePath.replaceAll(" ", "_"), "");
                        BufferedWriter writer1 = new BufferedWriter(new FileWriter(filePath.replaceAll(" ", "_")));
                        BufferedWriter writer2 = new BufferedWriter(new FileWriter(archiveFilePath.replaceAll(" ", "_")));

                        for (Map<String, Object> row : expEmployeeTypeResponseDto) {
                            StringBuilder rowString = new StringBuilder();
                            for (Map.Entry<String, Object> entry : row.entrySet()) {
                                if (entry.getValue() instanceof Clob) {
                                    rowString.append(clobToString((Clob) entry.getValue()));
                                } else {
                                    rowString.append(entry.getValue());
                                }
                                rowString.append(" ");
                            }
                            if (rowString.length() > 1) {
                                rowString.setLength(rowString.length() - 1);
                            }
                            writer1.write(rowString.toString());
                            writer1.newLine();
                            writer2.write(rowString.toString());
                            writer2.newLine();
                        }
                        commonDao.saveAPILog(methodName, scheduleJob, "List has been written to " + filePath, "");
                        writer1.close();
                        writer2.close();
                    }
                }
                sendMail("Experian Job has been successfully completed with File names "+ "\n" + fileName, "Experian Export Process Completed Successfully");
            } catch (FileNotFoundException fnfe) {
                commonDao.saveAPILog(methodName, scheduleJob, "Error Occurred For the Job is - " + fnfe.getMessage(), "");
                sendMail("Experian Job has been failed for below reason :"+ fnfe.getMessage(), "Experian Export Process Failed ");
                throw new RuntimeException(fnfe);
            } catch (IOException ioe) {
                commonDao.saveAPILog(methodName, scheduleJob, "Error Occurred For the Job is - " + ioe.getMessage(), "");
                sendMail("Experian Job has been failed for below reason :"+ ioe.getMessage(), "Experian Export Process Failed");
                throw new RuntimeException(ioe);
            } catch (Exception e) {
                commonDao.saveAPILog(methodName, scheduleJob, "Error Occurred For the Job is - " + e.getMessage(), "");
                sendMail("Experian Job has been failed for below reason :"+ e.getMessage(), "Experian Export Process Failed");
                throw new RuntimeException(e);
            }
        }

    private String clobToString(Clob clob) throws SQLException, IOException {
        StringBuilder sb = new StringBuilder();
        try (Reader reader = clob.getCharacterStream();
             BufferedReader br = new BufferedReader(reader)) {
            String line;
            while ((line = br.readLine()) != null) {
                sb.append(line);
            }
        }
        return sb.toString();
    }

    public void sendMail(String msg, String subject){
        ResourceBundle resource = ResourceBundle.getBundle("buildInfo");
        String serverEnvironment = resource.getString("serverEnvironment");
        String environmentName = "";
        if (!"PROD".equals(serverEnvironment)) {
            environmentName = serverEnvironment;
        }
        emailService.sendEmail(environment.getProperty("CAPSPAY_DEV_EMAIL"), null, subject +" - "+environmentName, msg);

    }
}
