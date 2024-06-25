package com.capspay.quartz.schedule;

import com.capspay.dao.common.CommonDao;
import com.capspay.dao.eor.EorDao;
import com.capspay.dto.eor.ExperianExportRequestDto;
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

    String scheduleJob = "ADD_EXPERIAN_EXPORT_FILES";
    public void exportExperianGeneratedFiles() throws IOException {
        String methodName = new Throwable().getStackTrace()[0].getMethodName();
        commonDao.saveAPILog(methodName, scheduleJob, "Experiant Export process STARTED - " + 1, "");
        int isCheckIntervalEnabled = 1;
        String interval = new SimpleDateFormat("HH:mm").format(Calendar.getInstance().getTime());
        isCheckIntervalEnabled = eorDao.fetchScheduleJobIntervalDetails(interval,scheduleJob);
        if (isCheckIntervalEnabled == 0) {
            commonDao.saveAPILog(methodName, scheduleJob, "Job not triggered for the interval  - " + 1, "");
            return;
        }
        Integer expUserId = 37600; // export User Id
        if(isCheckIntervalEnabled == 1) {
            try {
                int[] eorType = {1, 3};
                for (int i = 0; i < eorType.length; i++) {
                    ExperianExportRequestDto experianExportRequestDto = new ExperianExportRequestDto();
                    experianExportRequestDto.setInvoiceGroupFrom(null);
                    experianExportRequestDto.setInvoiceGroupTo(null);
                    Date toDayDate = new Date();
                    SimpleDateFormat formatter = new SimpleDateFormat("yyyy-MM-dd");
                    String formattedDate = formatter.format(toDayDate);
                    Calendar calendar = Calendar.getInstance();
                    calendar.setTime(toDayDate);
                    calendar.add(Calendar.DAY_OF_YEAR, -6);
                    Date oneWeekBackDate = calendar.getTime();
                    String formattedOneWeekBackDate = formatter.format(oneWeekBackDate);
                    experianExportRequestDto.setInvoiceDateFrom(formattedOneWeekBackDate);
                    experianExportRequestDto.setInvoiceDateTo(formattedDate);
                    experianExportRequestDto.setReportFormat("TXT");
                    experianExportRequestDto.setUserId(expUserId);
                    experianExportRequestDto.setEorId(eorType[i]);
                    //experianExportRequestDto.setFileType(1);
                    String folderPath = environment.getProperty("MOUNT_PATH") + "experianExportFiles/";
                    String archiveFolderPath = environment.getProperty("MOUNT_PATH") + "experianExportFilesArchive/";
                    String eorTypePathNumber = "CAPS_00037128_17679_";
                    if (eorType[i] == 3) {
                        eorTypePathNumber = "PAI_00037128_17697_";
                    }
                    int[] expType = {1, 2, 3};
                    for (int j = 0; j < expType.length; j++) {
                        experianExportRequestDto.setFileType(expType[j]);
                        Connection con = null;
                        CallableStatement cs = null;
                        BufferedWriter bfw = null;

                        List<Map<String, Object>> expEmployeeTypeResponseDto = eorDao.exportExperianGeneratedFiles(experianExportRequestDto);
                        String filePath = "";
                        String archiveFilePath = "";
                        DateTimeFormatter dateFormatter = DateTimeFormatter.ofPattern("yyyyMMdd HHmmss");
                        String timestamp = LocalDateTime.now().format(dateFormatter);
                        String staticFilePath = folderPath + "CastandCrew_" + eorTypePathNumber;
                        String staticArchiveFilePath = archiveFolderPath + "CastandCrew_" + eorTypePathNumber;
                        if (expType[j] == 1) {
                            filePath = staticFilePath + timestamp + "_EMPLOYEEPAYROLL_EESV1" + ".txt";
                            archiveFilePath = staticArchiveFilePath + timestamp + "_EMPLOYEEPAYROLL_EESV1" + ".txt";
                        } else if (expType[j] == 2) {
                            filePath = staticFilePath + timestamp + "_LOCATION_EESV1" + ".txt";
                            archiveFilePath = staticArchiveFilePath + timestamp + "_LOCATION_EESV1" + ".txt";
                        } else if (expType[j] == 3) {
                            filePath = staticFilePath + timestamp + "_PAYCODE_EESV1" + ".txt";
                            archiveFilePath = staticArchiveFilePath + timestamp + "_PAYCODE_EESV1" + ".txt";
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

            } catch (FileNotFoundException fnfe) {
                commonDao.saveAPILog(methodName, scheduleJob, "Error Occurred For the Job is - " + fnfe.getMessage(), "");
                throw new RuntimeException(fnfe);
            } catch (IOException ioe) {
                commonDao.saveAPILog(methodName, scheduleJob, "Error Occurred For the Job is - " + ioe.getMessage(), "");
                throw new RuntimeException(ioe);
            } catch (Exception e) {
                commonDao.saveAPILog(methodName, scheduleJob, "Error Occurred For the Job is - " + e.getMessage(), "");
                throw new RuntimeException(e);
            }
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
}
