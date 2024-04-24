package com.capspay.quartz.schedule;

import com.capspay.dao.common.CommonDao;
import com.capspay.dao.eor.EorDao;
import com.capspay.dao.projects.BatchDao;
import com.capspay.dto.timecard.BatchFileUploadDto;
import com.capspay.model.system.ScheduleErrorLog;
import com.capspay.service.projects.BatchService;
import com.capspay.utils.BatchStatus;
import com.capspay.utils.FileStatusEnum;
import org.apache.commons.fileupload.DefaultFileItem;
import org.apache.commons.fileupload.FileItem;
import org.apache.commons.fileupload.FileItemHeaders;
import org.apache.commons.fileupload.disk.DiskFileItem;
import org.quartz.JobExecutionContext;
import org.quartz.JobExecutionException;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.env.Environment;
import org.springframework.scheduling.quartz.QuartzJobBean;
import org.springframework.stereotype.Component;
import org.springframework.web.multipart.MultipartFile;
import org.springframework.web.multipart.commons.CommonsMultipartFile;

import java.io.*;
import java.net.URLEncoder;
import java.text.SimpleDateFormat;
import java.util.Calendar;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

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
        final String queueStatus = environment.getProperty("QUEUE_ENABLED");
        int isFileUploadIntervalEnabled = 0;
        final String scheduleStatus = environment.getProperty("REVIEW_FILES_UPLOAD");
        final String interval = new SimpleDateFormat("HH:mm").format(Calendar.getInstance().getTime());
        final Integer updateUser = Integer.parseInt(environment.getProperty("CAPSPAY_SCHEDULER").trim());
        List<String> filesToUpload = null;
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
                batchFileUploadDto.setUpdateUser(updateUser);
                if (environment.getProperty("STUDIO_CLIENT") != null && !(environment.getProperty("STUDIO_CLIENT").isEmpty())) {
                    filesToUpload = batchDao.getFilesForBatch(batchFileUploadDto.getBatchId());
                }
                for (String file : filesToUpload) {
                    final File fileToUpload = new File(file);
                    if (fileToUpload.exists()) {
                        final String fileName = fileToUpload.getName();
                        FileItem fileItem = new DiskFileItem("file", "text/plain", false, fileName, (int) fileToUpload.length(), fileToUpload.getParentFile());
                        fileItem.write(fileToUpload);
                        batchFileUploadDto.setFile(MultipartFile.class.cast(new CommonsMultipartFile(fileItem)));
                        batchService.uploadFilesToFMSTemplate(batchFileUploadDto);
                    }
                }
            }
        }
    }

}
