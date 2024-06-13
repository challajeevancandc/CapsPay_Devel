package com.capspay.quartz.schedule;

import com.capspay.dao.common.CommonDao;
import com.capspay.dao.eor.EorDao;
import com.capspay.dao.eor.InvoiceDao;
import com.capspay.dto.eor.InvoiceNumberSageExportDto;
import com.capspay.dto.eor.OriginalCheckFMSDto;
import com.capspay.model.system.ScheduleErrorLog;
import com.capspay.service.common.CommonService;
import com.capspay.utils.CommonUtil;
import com.capspay.utils.EmailService;
import org.apache.commons.io.FileUtils;
import org.apache.commons.lang.StringEscapeUtils;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.env.Environment;
import org.springframework.stereotype.Component;

import java.io.File;
import java.io.FileInputStream;
import java.io.FileOutputStream;
import java.text.SimpleDateFormat;
import java.util.Calendar;
import java.util.Date;
import java.util.List;

import static com.capspay.utils.ApplicationConstants.EMPTY_STRING;



@Component("automateUploadFileSagaIntacctService")
public class AutomateUploadFileSagaIntacctService {

    private static final Logger logger = LoggerFactory.getLogger(AutomateSendCODClientEmailService.class);

    @Autowired
    Environment environment;

    @Autowired
    InvoiceDao invoiceDao;

    @Autowired
    EmailService emailService;

    @Autowired
    CommonDao commonDao;

    @Autowired
    EorDao eorDao;

    @Autowired
    CommonService commonService;

    public void uploadFileSagaIntacct() {
        commonDao.saveScheduleJobLog(EMPTY_STRING, "SAGEINVUP", "Sage File Copying process STARTED");
        try {
            int isCheckIntervalEnabled = 0;
            String scheduleJob = ScheduleErrorLog.SAGE_INVOICE_UPLOAD_JOB;
            String interval = new SimpleDateFormat("HH:mm").format(Calendar.getInstance().getTime());
            isCheckIntervalEnabled = 1;
            if (CommonUtil.nullCheck(isCheckIntervalEnabled) == 0) {
                commonDao.saveScheduleJobLog("", "SAGEINVUP", "Job not triggered for the interval- " + interval);
            }
            if (CommonUtil.nullCheck(isCheckIntervalEnabled) == 1) {
                commonDao.saveScheduleJobLog("", "SAGEINVUP", "Job triggered for the interval- " + interval);
                List<InvoiceNumberSageExportDto> invoiceDetails = commonService.getInvoiceNumbersForSageExport();
                String originalPathForCaps = "";
                String originalPathForPAI = "";

                for (InvoiceNumberSageExportDto invcDtls : invoiceDetails) {
                    commonDao.saveScheduleJobLog(invcDtls.getInvoiceNum() + "", "SAGEINVUP", "Job triggered for - " + invcDtls.getInvoiceNum());
                    String orgnlPrntChkPath = "";
                    if (invcDtls.getEorId() == 1 && "".equals(originalPathForCaps)) {
                        originalPathForCaps = eorDao.getExportDirectoryForEor(invcDtls.getEorId());
                        originalPathForPAI = "";
                    } else if (invcDtls.getEorId() == 3 && "".equals(originalPathForPAI)) {
                        originalPathForPAI = eorDao.getExportDirectoryForEor(invcDtls.getEorId());
                        originalPathForCaps = "";
                    }
                    if(!"".equals(originalPathForCaps)) {
                        orgnlPrntChkPath = originalPathForCaps;
                    } else if(!"".equals(originalPathForPAI)) {
                        orgnlPrntChkPath = originalPathForPAI;
                    }
                    commonDao.saveScheduleJobLog(invcDtls.getInvoiceNum() + "", "SAGEINVUP", "Job EOR  - "+ invcDtls.getEorId());
                    //orgnlPrntChkPath = eorDao.getExportDirectoryForEor(invcDtls.getEorId());
                    String destinationPath = environment.getProperty("MOUNT_PATH") + "sageExportFiles/";
                    String destinationFileName = StringEscapeUtils.escapeHtml(invcDtls.getInvoiceNum() + "");
                    File sourceFolder = new File(orgnlPrntChkPath + "CLIENTDISK/");
                    if (sourceFolder.isDirectory()) {
                        File[] files = sourceFolder.listFiles();
                        if (files != null) {
                            for (File file : files) {
                                if (file.isFile()) {
                                    // Get the file name along with its extension
                                    String sourceFileName = file.getName();
                                    commonDao.saveScheduleJobLog("SourceFile Name is "+ sourceFileName, "SAGEINVUP", "Job EOR  - "+ invcDtls.getInvoiceNum() + invcDtls.getEorId());
                                    int dotIndex = sourceFileName.lastIndexOf('.');
                                    String destFileName = (dotIndex == -1) ? sourceFileName : sourceFileName.substring(0, dotIndex);
                                    if(destinationFileName.equals(destFileName)){
                                        commonDao.saveScheduleJobLog("File Found for Copy "+ destFileName, "SAGEINVUP", "Job EOR  - "+ invcDtls.getInvoiceNum() + invcDtls.getEorId());
                                        destinationFileName = sourceFileName;
                                        File destFile = new File(destinationPath, destinationFileName);
                                        if (destFile.exists()) {
                                            destFile.delete();
                                        }
                                        FileInputStream fis = new FileInputStream(file);
                                        FileOutputStream fos = new FileOutputStream(destinationPath + destinationFileName);
                                        byte[] buffer = new byte[1024];
                                        int length;
                                        while ((length = fis.read(buffer)) > 0) {
                                            fos.write(buffer, 0, length);
                                        }
                                        commonService.updateInvoiceNumberTImestamp(invcDtls.getInvoiceNum());
                                        fos.close();
                                    }
                                }
                            }
                        } else {
                            System.out.println("The folder is empty or an I/O error occurred.");
                        }
                    }
                }
            }
        } catch (Exception e) {
            logger.error("Error in AutomateUploadFileSagaIntacctService -> uploadFileSagaIntacct", e);
            commonDao.saveScheduleJobLog("", "SAGEINVUP", "Error in AutomateUploadFileSagaIntacctService -> uploadFileSagaIntacct - " + e.getMessage());
        }

    }
}


