package com.capspay.quartz.schedule;

import com.capspay.dao.common.CommonDao;
import com.capspay.dao.eor.EorDao;
import com.capspay.dao.projects.BatchDao;
import com.capspay.dto.timecard.BatchFileUploadDto;
import com.capspay.model.system.ScheduleErrorLog;
import com.capspay.service.projects.BatchService;
import org.apache.commons.fileupload.disk.DiskFileItem;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.env.Environment;
import org.springframework.stereotype.Component;
import org.springframework.web.multipart.MultipartFile;
import org.springframework.web.multipart.commons.CommonsMultipartFile;

import java.io.File;
import java.text.SimpleDateFormat;
import java.util.Calendar;
import java.util.List;

@Component
public class AutomationFMSFilesUploadService {

    private static final Logger logger = LoggerFactory.getLogger(AutomationFMSFilesUploadService.class);
    @Autowired
    private BatchService batchService;

    @Autowired
    private Environment environment;

    @Autowired
    private CommonDao commonDao;

    @Autowired
    private EorDao eorDao;

    @Autowired
    private BatchDao batchDao;

    private static final String step = "BatchRF";

    public void uploadFilesToFMS() throws Exception {
        String methodName = new Throwable().getStackTrace()[0].getMethodName();
        final String queueStatus = environment.getProperty("QUEUE_ENABLED");
        int isFileUploadIntervalEnabled = 0;
        final String scheduleStatus = environment.getProperty("REVIEW_FILES_UPLOAD");
        final String interval = new SimpleDateFormat("HH:mm").format(Calendar.getInstance().getTime());
        final Integer updateUser = Integer.parseInt(environment.getProperty("CAPSPAY_SCHEDULER").trim());
        if (scheduleStatus != null && scheduleStatus.equals("true")) {
            final String scheduleJob = ScheduleErrorLog.REVIEW_FILES_UPLOAD_JOB;
            isFileUploadIntervalEnabled = eorDao.fetchScheduleJobIntervalDetails(interval, scheduleJob);
            if (isFileUploadIntervalEnabled == 0) {
                commonDao.saveAPILog("uploadFilesToFMS", step, "Review file upload Job Schedule is not enabled for the Interval : " + interval, updateUser.toString());
            }
        }
        if (isFileUploadIntervalEnabled == 1) {
            final List<BatchFileUploadDto> uploadBatchLst = batchDao.getFileUploadBatchDetails();
			commonDao.saveAPILog("uploadFilesToFMS", step, "uploadBatchLst : " + uploadBatchLst.size(), updateUser.toString());
            for (final BatchFileUploadDto batchFileUploadDto : uploadBatchLst) {
                try {
                    if (environment.getProperty("STUDIO_CLIENT") != null && !(environment.getProperty("STUDIO_CLIENT").isEmpty())) {
                        List<String> fileList = batchDao.getFilesForBatch(batchFileUploadDto.getBatchId());
                        commonDao.saveAPILog(methodName, step, "Files for Batch " + batchFileUploadDto.getBatchId() + "|" + fileList.size() + "|" + fileList, updateUser + "");
                        for (String file : fileList) {
                            commonDao.saveAPILog(methodName, step, "File uploaded to Studio+ for Batch " + batchFileUploadDto.getBatchId() + "|" + file, updateUser + "");
                            File resultFile = new File(environment.getProperty("FILESERVER_OUTPATH"), file + ".pdf");
                            final String fileName = resultFile.getName();
                            DiskFileItem fileItem = new DiskFileItem("file", "text/plain", true, fileName, 100000000, resultFile.getParentFile());
                            fileItem.getOutputStream();
                            fileItem.write(resultFile);
                            batchFileUploadDto.setFile(MultipartFile.class.cast(new CommonsMultipartFile(fileItem)));
                            batchFileUploadDto.setFileName(fileName);
                            batchFileUploadDto.setCreatedBy(updateUser);
                            commonDao.saveAPILog(methodName, step, "Entered into uploadFilesToFMSTemplate" + batchFileUploadDto.getBatchId() + "|" + batchFileUploadDto.getFile() + " | " + batchFileUploadDto.getFileName() + " | " + batchFileUploadDto.getCreatedBy(), updateUser + "");
                            //batchService.uploadToFMSPayrollBackupTemplate(batchFileUploadDto);
                        }
                    }
                } catch (final Exception e) {
                    logger.error("Exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method : " + e.getStackTrace()[1].getMethodName() + " : " + e.getMessage());
                    commonDao.saveAPILog("uploadFilesToFMSTemplate", step, "File uploaded failed to FMS for Batch " + batchFileUploadDto.getBatchId() + "Reason -" + e.getMessage(), updateUser + "");
                }
            }
        }
    }

}
