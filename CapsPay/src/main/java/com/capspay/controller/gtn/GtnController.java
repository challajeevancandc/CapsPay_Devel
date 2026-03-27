package com.capspay.controller.gtn;

import com.capspay.dto.eor.InvoiceGroupStatusDto;
import com.capspay.model.gtn.InvoiceGroup;
import static com.capspay.utils.ApplicationConstants.EMPTY_STRING;
import static com.capspay.utils.ApplicationConstants.ERROR;
import static com.capspay.utils.GtnConstants.PENSION_BATCH;
import static com.capspay.utils.GtnConstants.PROCESSED;
import static com.capspay.utils.GtnConstants.RUNNING;

import java.awt.PrintJob;
import java.io.File;
import java.io.FileInputStream;
import java.io.FileNotFoundException;
import java.io.IOException;
import java.io.InputStream;
import java.io.UnsupportedEncodingException;
import java.text.DateFormat;
import java.text.SimpleDateFormat;
import java.time.LocalDate;
import java.time.ZoneId;
import java.util.*;
import java.util.regex.Matcher;
import java.util.regex.Pattern;
import java.util.stream.Collectors;
import java.util.zip.ZipEntry;
import java.util.zip.ZipOutputStream;

import javax.servlet.http.Cookie;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;


import com.capspay.dao.common.PayrollModificationsNotifierDao;
import com.capspay.model.gtn.InvoiceMessage;
import com.capspay.model.projects.PayrollInput;
import com.capspay.service.projects.BatchService;
import com.capspay.utils.*;
import org.apache.commons.collections4.CollectionUtils;
import org.apache.commons.lang3.StringUtils;
import org.apache.commons.lang3.exception.ExceptionUtils;
import org.apache.poi.util.IOUtils;
import org.jfree.util.Log;
import org.json.simple.JSONObject;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.env.Environment;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.context.annotation.Lazy;
import org.springframework.core.env.Environment;
import org.springframework.core.io.FileSystemResource;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import com.capspay.controller.ErrorHandlingController;
import com.capspay.dao.common.CommonDao;
import com.capspay.dao.eor.InvoiceDao;
import com.capspay.dao.eor.PreInvoiceAuditDao;
import com.capspay.dao.gtn.GtnCalculationDao;
import com.capspay.dao.security.UserDao;
import com.capspay.dto.batch.ApproveBatchDto;
import com.capspay.dto.eor.PreInvoiceAuditDto;
import com.capspay.dto.gtn.PrintJobDto;
import com.capspay.quartz.schedule.AutomateChecksPrintService;
import com.capspay.quartz.schedule.UploadAPIService;
import com.capspay.service.eor.InvoicePacketService;
import com.capspay.service.eor.InvoiceService;

import com.capspay.service.batch.TimecardService;

import com.capspay.model.security.User;
import com.capspay.quartz.schedule.vo.FMSDataVO;

import com.capspay.quartz.schedule.vo.StudioPlusFileUploadVO;

import com.capspay.queue.CommonProducer;
import com.capspay.queue.Priority;
import com.capspay.quartz.schedule.vo.FileDataVO;
import com.capspay.service.eor.InvoiceService;
import com.capspay.service.eor.PreInvoiceAuditService;
import com.capspay.service.eor.PreInvoicePacketService;
import com.capspay.service.gtn.GtnCalculationService;
import com.capspay.service.gtn.GtnCheckPrintService;
import com.capspay.service.gtn.GtnService;
import com.capspay.service.reports.SubmitReportService;
import com.capspay.utils.ApplicationConstants;
import com.capspay.utils.CommonUtil;
import com.capspay.utils.EmailService;
import com.capspay.utils.GtnConstants;
import com.capspay.utils.InvoiceGroupStatusEnum;
import com.capspay.utils.PrintType;
import com.capspay.utils.ProcessTypeEnum;
import com.capspay.utils.UploadTypeEnum;
import com.fasterxml.jackson.core.type.TypeReference;
import com.google.gson.annotations.JsonAdapter;
import com.capspay.model.gtn.InvoiceGroup;

import com.capspay.utils.DateUtil;
import com.capspay.utils.SecurityUtils;

@RestController
public class GtnController  extends ErrorHandlingController {

    private static final Logger logger = LoggerFactory.getLogger(GtnController.class);

    @Autowired
    PreInvoiceAuditService preInvoiceAuditService;

    @Autowired
    private SubmitReportService submitReportService;

    @Autowired
    private GtnCheckPrintService checkPrintService;

    @Autowired
    GtnService gtnService;

    @Autowired
    InvoiceService invoiceService;

    @Autowired
    UploadAPIService uploadAPIService;


    @Autowired
    InvoicePacketService invoicePacketService;


    @Autowired
    PreInvoicePacketService preInvoicePacketService;

    @Autowired
    InvoiceDao invoiceDao;


    @Autowired
    TimecardService timecardService;


    @Autowired
    GtnCalculationDao 	gtnCalculationDao;


    @Autowired
    @Lazy
    @Qualifier("snsSendMessage")
    CommonProducer gtnProducer;

    @Autowired
    EmailService emailService;

    @Autowired
    UserDao userDao;

    @Autowired
    Environment environment;

    @Autowired
    GtnCalculationService gtnCalculationService;


    @Autowired
    GtnCheckPrintService gtnCheckPrintService;

    @Autowired
    PreInvoiceAuditDao preInvoiceAuditDao;

    @Autowired
    AutomateChecksPrintService automateChecksPrintService;

    @Autowired
    CommonDao commonDao;

    @Autowired
    BatchService batchService;


    @RequestMapping(value = "/gtnController/rerunInvoiceGroup", method = RequestMethod.POST, headers = "Accept=application/json")
    @ResponseBody
    public PreInvoiceAuditDto rerunInvoiceGroup(@RequestBody PreInvoiceAuditDto invoiceGroupDto) throws Exception {
        invoiceGroupDto = encodeClass(PreInvoiceAuditDto.class, invoiceGroupDto);
        String queueStatus = environment.getProperty("QUEUE_ENABLED");
        //preInvoiceAuditDao.updateNetCalcError(invoiceGroupDto.getInvoiceGroupId(), 0);

        //Delete invoiceGroupDetails Total
        gtnCalculationDao.deleteInvoiceGroupDetails(invoiceGroupDto.getInvoiceGroupId(), invoiceGroupDto.getUpdateUser());

        List<PreInvoiceAuditDto> invoiceGroupList = new ArrayList<>();
        invoiceGroupList.add(invoiceGroupDto);
        List<InvoiceGroupStatusDto> invoiceStatuses = preInvoiceAuditService.checkForFinalizeAndApprovalStatus(invoiceGroupList);
        List<InvoiceGroupStatusDto> savedInvoiceGroups =
                invoiceStatuses.stream().
                        filter(invoiceStatus -> invoiceStatus.getIsFinalized() == 1)
                        .collect(Collectors.toList());
        if (!savedInvoiceGroups.isEmpty()) {
            throw new Exception("The Invoice GroupId "+ savedInvoiceGroups.get(0).getInvoiceGroupId() +" is Already Finalized. Please select another Invoice Group.");
        }

        if (queueStatus != null && queueStatus.equals("true")) {
            invoiceGroupDto.setStatus("QUEUE");

            submitReportService.updateInvoiceStatusAsQueue(invoiceGroupDto.getInvoiceGroupId(), false, invoiceGroupDto.getUpdateUser(), ProcessTypeEnum.RERUNGTN);
            logger.info("Before Send To Queue Invoice Group Id: " +invoiceGroupDto.getInvoiceGroupId());
            boolean status = gtnProducer.sendToQueue(CommonUtil.convertObjectToStr(invoiceGroupDto),ApplicationConstants.QUEUE_TYPE_RERUNGTN, Priority.HIGH, String.valueOf(invoiceGroupDto.getInvoiceGroupId()), "");
            logger.info("After Send To Queue Invoice Group Id: " +invoiceGroupDto.getInvoiceGroupId() +" Status :"+status);
            if (!status) {
                invoiceGroupDto = preInvoiceAuditService.performRerunGtnProcess(invoiceGroupDto.getClientId(), invoiceGroupDto.getInvoiceGroupId(), invoiceGroupDto.getEorId(), invoiceGroupDto.getUpdateUser(), invoiceGroupDto.getDate(), invoiceGroupDto.getBatchList(), invoiceGroupDto.getInvoiceList());
            }
        } else {
            invoiceGroupDto = preInvoiceAuditService.performRerunGtnProcess(invoiceGroupDto.getClientId(), invoiceGroupDto.getInvoiceGroupId(), invoiceGroupDto.getEorId(), invoiceGroupDto.getUpdateUser(), invoiceGroupDto.getDate(), invoiceGroupDto.getBatchList(), invoiceGroupDto.getInvoiceList());
        }
        return invoiceGroupDto;
    }

    @RequestMapping(value = "/gtnController/performPreInvoice", method = RequestMethod.POST, headers = "Accept=application/json")
    @ResponseBody
    public PreInvoiceAuditDto performPreInvoice(Long batchId, Integer updateUser) throws Exception {
        // preInvoiceAuditService.updateTimecardGrossDefaults(batchId);
        int isPensionAdjustment = 0;
        isPensionAdjustment = preInvoiceAuditService.getPositiveTimecardsByBatch(batchId);
        PreInvoiceAuditDto preInvoice = null;
        String batchType = timecardService.getBatchTypeByBatchId(batchId);
        String queueStatus = environment.getProperty("QUEUE_ENABLED");
        if (queueStatus != null && queueStatus.equals("true")) {
            try {
                if(batchType.equalsIgnoreCase(PENSION_BATCH)){
                    preInvoice = preInvoiceAuditService.ProcressPensionBatch(batchId, updateUser);
                    preInvoice.setUpdateUser(updateUser);
                    this.doInvoicingForPensionBatch(preInvoice);
                    return preInvoice;
                }
                preInvoice = preInvoiceAuditService.performGtnProcessToQueue(batchId, updateUser, isPensionAdjustment);
                if(isPensionAdjustment == 1) {
                    this.doPreInvoiceForAdjustments(preInvoice, updateUser, queueStatus);
                }
            } catch(Exception e) {
                preInvoice = this.preInvoice(batchId, updateUser, isPensionAdjustment, queueStatus);
            }
        } else {
            preInvoice = this.preInvoice(batchId, updateUser, isPensionAdjustment, queueStatus);
        }
        return preInvoice;

    }


    private PreInvoiceAuditDto doPreInvoiceForAdjustments(PreInvoiceAuditDto preInvoice, Integer updateUser, String queueStatus)throws Exception {
        gtnCalculationService.updateInvoiceProcesStatus(preInvoice.getInvoiceGroupId(), ProcessTypeEnum.getPrcessTypeStatusByType(ApplicationConstants.QUEUE_TYPE_RPT));
        preInvoice.setUserId(updateUser.toString());
        preInvoice.setInvoiceGroupStatus(RUNNING);
        preInvoice.setStatus(RUNNING);

        //Process Pension Adjustment Payments and Taxes
        gtnService.processPensionAdjustments(preInvoice.getInvoiceGroupId(), preInvoice.getPayDate(), updateUser);

        //update Invoice group Status as finalized
        gtnService.updateInvoiceGroupStatus(preInvoice.getInvoiceGroupId(), updateUser, preInvoice.getPayDate(), preInvoice.getStatus(), 1);
        if (queueStatus != null && queueStatus.equals("true")) {
            preInvoice.setAutomated(true);
            gtnCalculationService.updateInvoiceGroupStatus(preInvoice.getInvoiceGroupId(), GtnConstants.QUEUE);
            preInvoice.setProcessState(ProcessTypeEnum.getPrcessTypeStatusByType(ProcessTypeEnum.GTN.name()));
            boolean status = gtnProducer.sendToQueue(CommonUtil.convertObjectToStr(preInvoice), ApplicationConstants.QUEUE_TYPE_RPT, Priority.LOW, String.valueOf(preInvoice.getInvoiceGroupId()), "");
            if (!status) {
                // generate reports
                preInvoice = submitReportService.generateReports(preInvoice, false);
            }
        } else {
            // generate reports
            preInvoice = submitReportService.generateReports(preInvoice, false);
        }
        preInvoice.setStatus(PROCESSED);
        if (preInvoice.getStatus().equals(PROCESSED)) {
            gtnService.updateFirstPreInvoicedDateByInvoiceGroupId(preInvoice.getInvoiceGroupId());
        }
        preInvoice.setIsFinalized(1);
        return preInvoice;
    }

    private PreInvoiceAuditDto preInvoice(Long batchId, Integer updateUser ,
                                          int isPensionAdjustment, String queueStatus)throws Exception {
        if (isPensionAdjustment == 1) {
            PreInvoiceAuditDto preInvoice = new PreInvoiceAuditDto();

            //Create invoice details
            preInvoice = preInvoiceAuditService.performGtnProcess(batchId, updateUser, isPensionAdjustment);

            preInvoice.setUserId(updateUser.toString());
            preInvoice.setInvoiceGroupStatus(RUNNING);
            preInvoice.setStatus(RUNNING);

            //Process Pension Adjustment Payments and Taxes
            gtnService.processPensionAdjustments(preInvoice.getInvoiceGroupId(), preInvoice.getPayDate(), updateUser);

            //update Invoice group Status as finalized
            gtnService.updateInvoiceGroupStatus(preInvoice.getInvoiceGroupId(), updateUser, preInvoice.getPayDate(), preInvoice.getStatus(), 1);
            if (queueStatus != null && queueStatus.equals("true")) {
                preInvoice.setAutomated(true);
                gtnCalculationService.updateInvoiceGroupStatus(preInvoice.getInvoiceGroupId(), GtnConstants.QUEUE);
                boolean status = gtnProducer.sendToQueue(CommonUtil.convertObjectToStr(preInvoice), ApplicationConstants.QUEUE_TYPE_RPT, Priority.LOW, String.valueOf(preInvoice.getInvoiceGroupId()), "");
                if (!status) {
                    // generate reports
                    preInvoice = submitReportService.generateReports(preInvoice, false);
                }
            } else {
                // generate reports
                preInvoice = submitReportService.generateReports(preInvoice, false);
            }
            preInvoice.setStatus(PROCESSED);
            if (preInvoice.getStatus().equals(PROCESSED)) {
                gtnService.updateFirstPreInvoicedDateByInvoiceGroupId(preInvoice.getInvoiceGroupId());
            }
            preInvoice.setIsFinalized(1);
            return preInvoice;
        } else {
            return preInvoiceAuditService.performGtnProcess(batchId, updateUser, 0);
        }
    }

    @RequestMapping(value = "/gtnController/performConsolidateGtnProcess", method = RequestMethod.POST, headers = "Accept=application/json")
    public @ResponseBody
    PreInvoiceAuditDto performConsolidateGtnProcess(String batchIds, String invoiceDate, Integer isOneInvoicePerBatch, Integer updateUser) throws Exception {
        logger.info("GtnController -> performConsolidateGtnProcess");
        batchIds = escapeHtml(batchIds);
        invoiceDate = escapeHtml(invoiceDate);
        PreInvoiceAuditDto preInvoiceDto = new PreInvoiceAuditDto();
        preInvoiceDto = preInvoiceAuditService.performConsolidateGtnProcess(batchIds, invoiceDate, isOneInvoicePerBatch, updateUser);
        preInvoiceDto.setBatchList(batchIds);
        return preInvoiceDto;
    }

    @RequestMapping(value = "/gtnController/finalizeInvoiceGroup", method = RequestMethod.POST, headers = "Accept=application/json")
    public @ResponseBody
    PreInvoiceAuditDto finalizeInvoiceGroup(@RequestBody PreInvoiceAuditDto invoiceGroupDto) throws Exception {
        logger.info("GtnController -> finalizeInvoiceGroup");
        invoiceGroupDto = encodeClass(PreInvoiceAuditDto.class, invoiceGroupDto);
        String queueStatus = environment.getProperty("QUEUE_ENABLED");

        List<PreInvoiceAuditDto> invoiceGroupDtoList = new ArrayList<PreInvoiceAuditDto>();
        invoiceGroupDtoList.add(invoiceGroupDto);
        List<InvoiceGroupStatusDto> invoiceStatuses = preInvoiceAuditService.checkForFinalizeAndApprovalStatus(invoiceGroupDtoList);

        List<InvoiceGroupStatusDto> savedInvoiceGroups =
                invoiceStatuses.stream().
                        filter(invoiceStatus -> invoiceStatus.getIsFinalized() == 1)
                        .collect(Collectors.toList());

        if (savedInvoiceGroups.size() > 0) {
            throw new Exception("The Invoice GroupId "+ savedInvoiceGroups.get(0).getInvoiceGroupId() +" is already finalized. Please select another Invoice Group.");
        }
        if (queueStatus != null && queueStatus.equals("true")) {
            submitReportService.updateInvoiceStatusAsQueue(invoiceGroupDto.getInvoiceGroupId(), false, invoiceGroupDto.getUpdateUser(), ProcessTypeEnum.INVOICE);
        }
        invoiceGroupDto = preInvoiceAuditService.finalizeInvoiceGroup(invoiceGroupDto.getClientId(), invoiceGroupDto.getInvoiceGroupId(), invoiceGroupDto.getEorId(), invoiceGroupDto.getUpdateUser(), invoiceGroupDto.getDate());
        return invoiceGroupDto;
    }

    @RequestMapping(value = "/gtnController/generateReports", method = RequestMethod.POST, headers = "Accept=application/json")
    @ResponseBody
    public PreInvoiceAuditDto generateReports(@RequestBody PreInvoiceAuditDto preInvoiceAudit) throws Exception {
        logger.info("GtnController -> generateReports");
        preInvoiceAudit = encodeClass(PreInvoiceAuditDto.class, preInvoiceAudit);
        String queueStatus = environment.getProperty("QUEUE_ENABLED");

        //Delete invoiceGroupDetails Total
        gtnCalculationDao.deleteInvoiceGroupDetails(preInvoiceAudit.getInvoiceGroupId(), Integer.parseInt(preInvoiceAudit.getUserId()));
        if (queueStatus != null && queueStatus.equals("true")) {
            Integer userId = preInvoiceAudit.getUserId() != null?Integer.parseInt(preInvoiceAudit.getUserId()) : null;
            submitReportService.updateInvoiceStatusAsQueue(preInvoiceAudit.getInvoiceGroupId(), false, userId, ProcessTypeEnum.RPT);
            boolean status = gtnProducer.sendToQueue(CommonUtil.convertObjectToStr(preInvoiceAudit), ApplicationConstants.QUEUE_TYPE_RPT, Priority.LOW, String.valueOf(preInvoiceAudit.getInvoiceGroupId()), "");
            if (!status) {
                submitReportService.updateBatchInvoiceOffice(preInvoiceAudit.getInvoiceGroupId());
                preInvoiceAudit = submitReportService.generateReports(preInvoiceAudit, false);
            } else {
                preInvoiceAudit.setStatus(InvoiceGroupStatusEnum.Running.name());
                preInvoiceAudit.setInvoiceGroupStatus(InvoiceGroupStatusEnum.Running.name());
            }
        } else {
            submitReportService.updateBatchInvoiceOffice(preInvoiceAudit.getInvoiceGroupId());
            preInvoiceAudit = submitReportService.generateReports(preInvoiceAudit, false);
        }


        return preInvoiceAudit;
    }

    @RequestMapping(value = "/gtnController/getFMSFileRefId", method = RequestMethod.POST, headers = "Accept=application/json")
    @ResponseBody
    public Boolean getFMSFileRefId(@RequestBody String invoiceGroupIds) throws Exception {
        logger.info("gtnController -> getFMSFileRefId");
        Boolean IsFMSFileRefidExist = false;
        try {
            Boolean invoiceStatus = environment.getProperty("INVOICE_SEND_TO_FMS") == null ? false: Boolean.parseBoolean(environment.getProperty("INVOICE_SEND_TO_FMS"));
            String result = invoiceService.getFileRefIdByInvoiceGroupIds(invoiceGroupIds);
            if (invoiceStatus && result != null) {
                IsFMSFileRefidExist = true;
            }
        } catch (Exception e) {
            logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
            throw e;
        }
        return IsFMSFileRefidExist;
    }

    @RequestMapping(value = "/gtnController/generateInvoiceReports", method = RequestMethod.POST, headers = "Accept=application/json")
    @ResponseBody
    public String generateInvoiceReports(@RequestBody List<PreInvoiceAuditDto> preInvoiceAuditList,String selectedId) throws Exception {

        logger.info("gtnController -> generateInvoiceReports");
        selectedId = escapeHtml(selectedId);
        preInvoiceAuditList = encodeClassList(new TypeReference<List<PreInvoiceAuditDto>>(){}, preInvoiceAuditList);
        String queueStatus = environment.getProperty("QUEUE_ENABLED");
        try {
            if (queueStatus != null && queueStatus.equals("true")) {
                for (final PreInvoiceAuditDto preInvoiceAuditDto : preInvoiceAuditList) {
                    gtnCalculationService.updateInvoiceProcesStatus(preInvoiceAuditDto.getInvoiceGroupId(), ProcessTypeEnum.getPrcessTypeStatusByType(ApplicationConstants.QUEUE_TYPE_RPT));
                }
            }
            for (final PreInvoiceAuditDto preInvoiceAuditDto : preInvoiceAuditList) {
                if (queueStatus != null && queueStatus.equals("true")) {
                    Integer userId = preInvoiceAuditDto.getUserId() != null?Integer.parseInt(preInvoiceAuditDto.getUserId()) : null;
                    submitReportService.updateInvoiceStatusAsQueue(preInvoiceAuditDto.getInvoiceGroupId(), false,
                            userId, ProcessTypeEnum.RPT);
                    boolean status = gtnProducer.sendToQueue(CommonUtil.convertObjectToStr(preInvoiceAuditDto),
                            ApplicationConstants.QUEUE_TYPE_RPT, Priority.LOW, String.valueOf(preInvoiceAuditDto.getInvoiceGroupId()), "");
                    if (!status) {
                        submitReportService.updateBatchInvoiceOffice(preInvoiceAuditDto.getInvoiceGroupId());
                        submitReportService.generateReports(preInvoiceAuditDto, false);
                    }
                } else {
                    submitReportService.updateBatchInvoiceOffice(preInvoiceAuditDto.getInvoiceGroupId());
                    submitReportService.generateReports(preInvoiceAuditDto, false);
                }
            }
            invoiceService.updateFileRefIdByInvoiceGroupID(selectedId);
        } catch (Exception e) {
            logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
            throw e;
        }
        return selectedId;
    }


    @RequestMapping(produces = "application/pdf", value = "/gtnController/displayReport", method = RequestMethod.GET)
    @ResponseBody
    public FileSystemResource displayReport(Integer userId, String reportName, HttpServletResponse response) throws Exception {
        logger.info("GtnController -> displayReport RECEIVED: userId={}, reportName={}", userId, reportName);

        reportName = escapeHtml(reportName);
        reportName = unescapeHtml(reportName);
        logger.debug("After HTML escape/unescape: reportName={}", reportName);

        if(reportName != null && !reportName.isEmpty()) {
            try {
                String originalReportName = reportName;
                reportName = SecurityUtils.sanitizeFileName(reportName);
                logger.info("SecurityUtils.sanitizeFileName() PASSED. Original: '{}', Sanitized: '{}'", originalReportName, reportName);
            } catch (SecurityException e) {
                logger.error("SecurityUtils.sanitizeFileName() FAILED: {}", e.getMessage());
                throw new Exception("Invalid report name");
            }
        }
        File report = null;
        if(reportName != null && !reportName.isEmpty()) {
            logger.info("Calling submitReportService.displayReportNew with reportName: '{}'", reportName);
            report = submitReportService.displayReportNew(null, userId, reportName, response);
            logger.info("submitReportService.displayReportNew returned: {}", report != null ? report.getAbsolutePath() : "null");
        } else {
            logger.info("reportName is empty, calling default displayReport");
            PrintJobDto printJobDto = new PrintJobDto();
            report = submitReportService.displayReport(null, userId,null,null,null, response, EMPTY_STRING, printJobDto, false);
        }

        if(report != null && report.getName().contains("InvalidFile")) {
            logger.error("Report file contains 'InvalidFile'. File path: {}", report.getAbsolutePath());
            throw new Exception("Invalid Report Name");
        }
        logger.info("Returning FileSystemResource for: {}", report != null ? report.getAbsolutePath() : "null");
        return new FileSystemResource(report);
    }

    @RequestMapping(value = "/gtnController/printChecks", method = RequestMethod.POST, headers = "Accept=application/json")
    @ResponseBody
    public List<PrintJobDto> printChecks(@RequestBody List<PrintJobDto> printJobs) throws Exception {
        String methodName = new Throwable().getStackTrace()[0].getMethodName();
        String step="manually";
        commonDao.saveAPILog(methodName, step, "",null);
        logger.info("gtnController -> printChecks");
        printJobs = encodeClassList(new TypeReference<List<PrintJobDto>>(){}, printJobs);
        String queueStatus = environment.getProperty("QUEUE_ENABLED");
        List<Long> invoiceGroupIds = new ArrayList<Long>();
        List<Long> excludedinvoiceGrpIds = new ArrayList<Long>();
        List<PrintJobDto> printJobs2=new ArrayList<PrintJobDto>();
        List<Integer> checksPrintedInvoiceGroupList = new ArrayList<>();
        boolean checkNetCalc = false;
        try {
            for(PrintJobDto prntJbdto:printJobs) {
                if(CommonUtil.nullCheck(prntJbdto.getIsReprintChecks()) != 1) {
                    invoiceGroupIds.add(prntJbdto.getInvoiceGroupId());
                }
                checkNetCalc = gtnService.checkForNetCalError(prntJbdto.getInvoiceGroupId(), prntJbdto.getEorId(), prntJbdto.getUserId());
            }
            if (checkNetCalc) {
                return null;
            }
            commonDao.saveAPILog(methodName, step, "Entered in to Check print with invoiceGroups " + StringUtils.join(invoiceGroupIds, ','), printJobs.get(0).getUserId() + "");
            try {
                if (!invoiceGroupIds.isEmpty()) {
                    excludedinvoiceGrpIds = submitReportService.getInvoiceGroupIdsByProcessStatus(invoiceGroupIds);
                    for (PrintJobDto prntJbdto : printJobs) {
                        if (CommonUtil.nullCheck(prntJbdto.getIsReprintChecks()) == 1) {
                            excludedinvoiceGrpIds.add(prntJbdto.getInvoiceGroupId());
                        }
                    }
                    for (Long grpIds : excludedinvoiceGrpIds) {
                        for (PrintJobDto prntJbs : printJobs) {
                            if (grpIds == prntJbs.getInvoiceGroupId()) {
                                printJobs2.add(prntJbs);
                            }
                        }
                    }
                } else {
                    printJobs2.addAll(printJobs);
                    for (PrintJobDto prntJb : printJobs2) {
                        excludedinvoiceGrpIds.add(prntJb.getInvoiceGroupId());
                    }
                }

            } catch (Exception e) {
                commonDao.saveAPILog(methodName, step, "Exception  " + e.getMessage(), printJobs.get(0).getUserId() + "");
                logger.info("Exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method : " + e.getStackTrace()[1].getMethodName() + " : " + e.getMessage());
                //throw e;
            }
            if (queueStatus != null && queueStatus.equals("true") && !(excludedinvoiceGrpIds.isEmpty())) {
                if (printJobs2.isEmpty() || printJobs2 == null || printJobs2.size() == 0) {
                    return printJobs2;
                } else {
                    for (PrintJobDto prtnJob : printJobs2) {
                        commonDao.saveAPILog(methodName, step, "Updating Invoice status for invoicegroup " + prtnJob.getInvoiceGroupId() + " as CHKPRINT", prtnJob.getUserId() + "");
                        gtnCalculationService.updateInvoiceProcesStatus(prtnJob.getInvoiceGroupId(), ProcessTypeEnum.getPrcessTypeStatusByType(ApplicationConstants.QUEUE_TYPE_CHKPRINT));

                    }
                }
                commonDao.saveAPILog(methodName, step, "Updating Invoice status for invoicegroups " + StringUtils.join(excludedinvoiceGrpIds, ',') + " as running", null);
                submitReportService.updateInvoiceStatusAsQueue(excludedinvoiceGrpIds, false, printJobs.get(0).getUserId(), ProcessTypeEnum.CHKPRINT);
                //	logger.info("The Updated Invoice Status For Invoice Group Id : " + invoiceGroupIds);
                for (PrintJobDto PrintJobDto : printJobs2) {
                    List<PrintJobDto> updatedPrintJobs = Arrays.asList(PrintJobDto);
                    commonDao.saveAPILog(methodName, step, "Sending to Queue for InvoiceGroup " + PrintJobDto.getInvoiceGroupId() + " for check Print", PrintJobDto.getUserId() + "");
                    boolean status = gtnProducer.sendToQueue(CommonUtil.convertObjectToStr(updatedPrintJobs), ApplicationConstants.QUEUE_TYPE_CHKPRINT, Priority.VERYHIGH, PrintJobDto.getInvoiceGroupId() + "", "");
                    commonDao.saveAPILog(methodName, step, "Status from Queue for InvoiceGroup " + PrintJobDto.getInvoiceGroupId() + " is " + status, PrintJobDto.getUserId() + "");

                    logger.info("The Message Send Status : " + status);

                    if (!status) {
                        commonDao.saveAPILog(methodName, step, "Sending for print check when queue fail for InvoiceGroup " + PrintJobDto.getInvoiceGroupId() + " is " + status, PrintJobDto.getUserId() + "");
                        return this.printChecksWhenQueueFail(updatedPrintJobs, queueStatus);
                    }
                }

            } else {
                if (printJobs2.isEmpty() || printJobs2 == null || printJobs2.size() == 0) {
                    return printJobs2;
                } else {
                    return this.printChecksWhenQueueFail(printJobs2, queueStatus);
                }
            }
        }catch (Exception e) {
            commonDao.saveAPILog(methodName, step, "Exception  " + ExceptionUtils.getStackTrace(e), printJobs.get(0).getUserId() + "");
            logger.info("Exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method : " + e.getStackTrace()[1].getMethodName() + " : " + e.getMessage());
            throw e;
        }
        return printJobs2;
    }



    @RequestMapping(value = "/gtnController/autoPrintChecks", method = RequestMethod.POST, headers = "Accept=application/json")
    @ResponseBody
    public List<PrintJobDto> autoPrintChecks(@RequestBody List<PrintJobDto> printJobs) throws Exception {
        logger.info("gtnController -> autoPrintChecks");
        //	logger.info("autoPrintChecks has started " + printJobs.get(0).getInvoiceGroupId());

        String methodName = new Throwable().getStackTrace()[0].getMethodName();
        String step = "AutoCheck";
        printJobs = encodeClassList(new TypeReference<List<PrintJobDto>>(){}, printJobs);
        List<PrintJobDto> printJobs2=new ArrayList<PrintJobDto>();
        logger.info("Invoice Group Id is :" + printJobs.get(0).getInvoiceGroupId());
        List<Long> invoiceGroupIds = new ArrayList<Long>();
        List<Integer> checksPrintedInvoiceGroupList =new ArrayList<>();
        boolean checkNetCalc = false;
        try {
            for (PrintJobDto printJobDto : printJobs) {
                invoiceGroupIds.add(printJobDto.getInvoiceGroupId());
                // for Auto checkpring
                checkNetCalc = gtnService.checkForNetCalError(printJobDto.getInvoiceGroupId(), printJobDto.getEorId(), printJobDto.getUserId());
            }
            if (checkNetCalc) {
                return null;
            }
            commonDao.saveAPILog(methodName, step, "Auto check Print Started with  InvoiceGroups " + StringUtils.join(invoiceGroupIds, ','), printJobs.get(0).getUserId() + "");
            try {
                invoiceGroupIds = submitReportService.getInvoiceGroupIdsByProcessStatus(invoiceGroupIds);
                for (Long grpIds : invoiceGroupIds) {
                    for (PrintJobDto prntJbs : printJobs) {
                        if (grpIds == prntJbs.getInvoiceGroupId()) {
                            printJobs2.add(prntJbs);
                        }
                    }
                }

            } catch (Exception e) {
                commonDao.saveAPILog(methodName, step, "Exception  " + e.getMessage(), printJobs.get(0).getUserId() + "");
                logger.error("Exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method : " + e.getStackTrace()[1].getMethodName() + " : " + e.getMessage());
                //throw e;
            }
            if (!"Y".equalsIgnoreCase(environment.getProperty("SKIP_CHECK_PRINT")) && !"NULLPRINTER".equalsIgnoreCase(printJobs.get(0).getPrinter().getPrinterName().toString())) {
                //	logger.info("Entered Into If Condition" + printJobs.get(0).getInvoiceGroupId());
                commonDao.saveAPILog(methodName, step, "Entered to print checks for filtered printJobs2 invoices", printJobs.get(0).getUserId() + "");

                try {
                    //	logger.info("Entered Into try block");
                    for (PrintJobDto printJob : printJobs2) {
                        commonDao.saveAPILog(methodName, step, "Started for invoice group " + printJob.getInvoiceGroupId(), printJob.getUserId() + "");
                        //	logger.info("Entered Into For Each Loop" + printJob.getInvoiceGroupId());
                        if (gtnCheckPrintService.isBankMappingValid(printJob.getInvoiceGroupId())) {
                            String batchType = timecardService.getBatchTypeByInvoiceGroupId(printJob.getInvoiceGroupId());
                            if (batchType.equalsIgnoreCase(PENSION_BATCH)) {
                                gtnCalculationService.setAutoChecksPrinted(printJob.getInvoiceGroupId());
                                InvoiceGroup invoiceGroupData = null;
                                invoiceGroupData = commonDao.getEntityById(InvoiceGroup.class, printJob.getInvoiceGroupId());
                                if(invoiceGroupData != null) {
                                    LocalDate localDate = LocalDate.now();
                                    Date currentDate = Date.from(localDate.atStartOfDay(ZoneId.systemDefault()).toInstant());
                                    invoiceGroupData.setPayDate(DateUtil.getCurrentDate());
                                    invoiceGroupData.setUpdateUser(printJobs.get(0).getUserId());
                                    invoiceGroupData.setUpdatedOn(new Date());
                                    invoiceGroupData.setCheckPrintDate(currentDate);
                                    preInvoiceAuditService.saveOrUpdateInvoiceGroup(invoiceGroupData);
                                    commonDao.saveAPILog(methodName, "Save Paydate", "PayDate updated Completed",null);
                                }
                                continue;
                            }
                            commonDao.saveAPILog(methodName, step, "IsBankMappingValid Condition is True for invoice group " + printJob.getInvoiceGroupId(), printJob.getUserId() + "");
                            //logger.info("IsBankMappingValid Condition is True");
                            printJob.setPrintType(PrintType.CHECK);
                            //logger.info("Entering Into ptintAutochecks" + printJob.getInvoiceGroupId());
                            commonDao.saveAPILog(methodName, step, "Entering Into ptintAutochecks for invoice group " + printJob.getInvoiceGroupId(), printJob.getUserId() + "");

                            printJob = gtnCheckPrintService.printAutochecks(printJob);
                            commonDao.saveAPILog(methodName, step, "Entering Into automate chekcs print service with invoice group " + printJob.getInvoiceGroupId(), printJob.getUserId() + "");
                            automateChecksPrintService.processAutoChecksPrint(printJob.getInvoiceGroupId());
                        } else {
                            commonDao.saveAPILog(methodName, step, "Bank Account Mapping is incorrectly done for invoice group - " + printJob.getInvoiceGroupId(), printJob.getUserId() + "");
                            logger.error("Bank Account Mapping is incorrectly done for record - " + printJob.getInvoiceGroupId());
                        }

                    }
                } catch (Exception e) {
                    //	logger.info("Entered Into catch block");
                    commonDao.saveAPILog(methodName, step, "exception " + e.getMessage(), null);
                    throw new Exception(e.getMessage().contains(":") ? e.getMessage().split(":")[1] : e.getMessage());
                }

            } else {

                logger.info("Entered Into else Condition");
                for (Long invcGrpIds : invoiceGroupIds) {
                    logger.info("updatingInvoiceProcessStatus as 'QUEUE_TYPE_CHKPRINT'" + invcGrpIds);
                    commonDao.saveAPILog(methodName, step, "updatingInvoiceProcessStatus as 'QUEUE_TYPE_CHKPRINT' for invoice group " + invcGrpIds, null);
                    gtnCalculationService.updateInvoiceProcesStatus(invcGrpIds, ProcessTypeEnum.getPrcessTypeStatusByType(ApplicationConstants.QUEUE_TYPE_CHKPRINT));
                    logger.info("Entered into updatetFlagsForSkipAutoChecksPrint" + invcGrpIds);
                    commonDao.saveAPILog(methodName, step, "Entered into updatetFlagsForSkipAutoChecksPrint" + invcGrpIds, null);
                    gtnCalculationService.updatetFlagsForSkipAutoChecksPrint(invcGrpIds);
                }
            }
        }catch (Exception e) {
            commonDao.saveAPILog(methodName, step, "Exception  " + ExceptionUtils.getStackTrace(e), printJobs.get(0).getUserId() + "");
            logger.error("Exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method : " + e.getStackTrace()[1].getMethodName() + " : " + e.getMessage());
            throw e;
        }
        //	logger.info("returning printjobs " + printJobs);
        return printJobs;
    }

    private List<PrintJobDto> printChecksWhenQueueFail(List<PrintJobDto> printJobs, String queueStatus) throws Exception{
        List<Long> invoiceGroupIds = new ArrayList<Long>();
        StringBuilder duplicateCheckNumberErrorMessage = new StringBuilder();
        List<Long> invoiceGroups = new ArrayList<Long>();
        for (PrintJobDto printJobDto : printJobs) {
            printJobDto.setPrintType(PrintType.CHECK);
            invoiceGroupIds.add(printJobDto.getInvoiceGroupId());
        }
        checkPrintService.updateChecksPrintedDate(invoiceGroupIds);
        printJobs = checkPrintService.printChecks(printJobs);
        //	logger.info("Re-generating Reports after checks printed");
        if (queueStatus != null && queueStatus.equals("true")) {
            submitReportService.updateInvoiceStatusAsQueue(invoiceGroupIds, false, printJobs.get(0).getUserId(), ProcessTypeEnum.RPT);
        }
        for (PrintJobDto job : printJobs) {
//			if(job.getErrorMessage() == null) {
//				msg += "Check Print has been submitted for " + job.getCountOfChecks()
//				+ " Check(s): " + job.getFirstCheckNumber() + " through "
//				+ job.getLastCheckNumber() + " for Invoice Group #"
//				+ job.getInvoiceGroupId() + " \n";
//				count = job.getCountOfChecks();
//				copies = job.getCopies();
//			}
            if (job.getIsReprintChecks() != 1 && StringUtils.isBlank(job.getErrorMessage())) {
                PreInvoiceAuditDto invoiceData = new PreInvoiceAuditDto();
                invoiceData.setInvoiceGroupId(job.getInvoiceGroupId());
                invoiceData.setReportGroupId((int) job.getReportGroupId());
                invoiceData.setProjectId(job.getProjectId());
                invoiceData.setIsCheckReissue(job.getCheckReissue());
                invoiceData.setUserId(job.getUserId() + EMPTY_STRING);
                invoiceData.setEorId((int) job.getEorId());
                invoiceGroups.add(job.getInvoiceGroupId());
                try {
                    if (queueStatus != null && queueStatus.equals("true")) {
                        boolean status=	gtnProducer.sendToQueue(CommonUtil.convertObjectToStr(invoiceData), ApplicationConstants.QUEUE_TYPE_RPT, Priority.LOW, String.valueOf(invoiceData.getInvoiceGroupId()), "");
                        if (!status)  {
                            submitReportService.generateReports(invoiceData, false);
                        }
                    } else {
                        submitReportService.generateReports(invoiceData, false);
                    }
                } catch (Exception e) {
                    logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
                }
            }
            else {
                if (job.getErrorMessage() != null && job.getErrorMessage().contains(GtnConstants.DUPLICATE)) {
                    if (duplicateCheckNumberErrorMessage.length() > 0) {
                        duplicateCheckNumberErrorMessage.append(job.getErrorMessage()).append(" , ");
                    } else {
                        duplicateCheckNumberErrorMessage.append(job.getErrorMessage());
                    }
                }
            }
        }
        if(!invoiceGroups.isEmpty()) {
            submitReportService.updateBatchInvoiceOfficeDDEffectiveDate(invoiceGroups);
        }
        if(duplicateCheckNumberErrorMessage.length() > 0) {
            throw new Exception(duplicateCheckNumberErrorMessage.toString());
        }
        return printJobs;
    }


    @RequestMapping(value = "/gtnController/exportToDirectory", method = RequestMethod.POST, headers = "Accept=application/json")
    @ResponseBody
    public String exportToDirectory(@RequestBody List<PrintJobDto> printJobs, HttpServletResponse response, HttpServletRequest request) throws Exception {
        logger.info("gtnController -> exportToDirectory");
        printJobs = encodeClassList(new TypeReference<List<PrintJobDto>>(){}, printJobs);
        String isPreInvoiceStr = request.getHeader("isPreInvoice");
        Boolean isPreinvoice = false ;
        if(isPreInvoiceStr != null && !isPreInvoiceStr.isEmpty()) {
            isPreinvoice = Boolean.parseBoolean(isPreInvoiceStr);
        }
        submitReportService.exportReportToClientDisk(printJobs, response, isPreinvoice);
        return "success";
    }


    @RequestMapping(value = "/gtnController/exportToEmail", method = RequestMethod.POST, headers = "Accept=application/json")
    @ResponseBody
    public String exportToEmail(@RequestBody List<PrintJobDto> printJobs, HttpServletResponse response, HttpServletRequest request) throws Exception {
        printJobs = encodeClassList(new TypeReference<List<PrintJobDto>>(){}, printJobs);
        String isPreInvoiceStr = request.getHeader("isPreInvoice");
        Boolean isPreInvoice = false;
        if(isPreInvoiceStr != null && !isPreInvoiceStr.isEmpty()) {
            isPreInvoice = Boolean.parseBoolean(isPreInvoiceStr);
        }
        String inputEmail = printJobs.get(0).getUserName();
        String existEmail = null;
        if(Integer.valueOf(printJobs.get(0).getUserId()) != null) {
            existEmail = userDao.loadUserById(printJobs.get(0).getUserId()).getEmail();
        }
        if(inputEmail != null && existEmail != null && inputEmail.equalsIgnoreCase(existEmail)) {
            submitReportService.exportReportToEmail(printJobs, response, isPreInvoice);
        }
        return "success";
    }


    @RequestMapping(value = "/gtnController/printReports", method = RequestMethod.POST, headers = "Accept=application/json")
    @ResponseBody
    public String printReports(@RequestBody List<PrintJobDto> printJobs, HttpServletResponse response) throws Exception {
        logger.info("GtnController -> printReports");
        //	logger.info("Re-generating Reports after checks printed");
        printJobs = encodeClassList(new TypeReference<List<PrintJobDto>>(){}, printJobs);
        for (PrintJobDto job : printJobs) {
            // Get report Id
            job.setPrintType(PrintType.REPORT);

            Map<String, Object> map = submitReportService.getReportAuditIdByFuzzyNameForInvoice(job.getInvoiceList(), job.getBatchList(), (int)job.getInvoiceGroupId(),job.getInvoiceRptName());
            PrintJobDto printJobDto = new PrintJobDto();
            File reportFile = submitReportService.displayReport(map.get("REPORT_NAME").toString(), job.getUserId(),null,null,null, response, EMPTY_STRING, printJobDto, false);
            logger.info("Report file name :::::::::::   " + reportFile.getName());

            if (reportFile != null && reportFile.canRead()) {
                checkPrintService.printInvoiceReports(job, reportFile);
            }
        }
        return "success";
    }


    @RequestMapping(value = "/gtnController/getReportAuditIdByFuzzyName", method = RequestMethod.GET,headers = "Accept=application/json")
    @ResponseBody
    public Map<String, Object> getReportAuditIdByFuzzyName(Integer invoiceGroupId, String invoiceNumber, String batchNumber, Integer isFinalized, String reportName ) throws Exception {
        logger.info("GtnController -> getReportAuditIdByFuzzyName");
        String methodName = new Throwable().getStackTrace()[0].getMethodName();
        commonDao.saveAPILog(methodName, "fetchReport", "getReportAuditIdByFuzzyName for invgrp: "+invoiceGroupId,null);
        invoiceNumber = escapeHtml(invoiceNumber);
        batchNumber = escapeHtml(batchNumber);
        reportName = escapeHtml(reportName);

        if(invoiceGroupId != null) {
            try {
                String invoiceGroupIdTemp = SecurityUtils.sanitizeFileName(invoiceGroupId.toString());
                invoiceGroupId = Integer.parseInt(invoiceGroupIdTemp);
            } catch (SecurityException e) {
                logger.error("Security violation in invoiceGroupId: " + e.getMessage());
                throw new Exception("Invalid invoice group ID");
            }
        }

        if(reportName != null && !reportName.isEmpty()) {
            try {
                reportName = SecurityUtils.sanitizeFileName(reportName);
            } catch (SecurityException e) {
                logger.error("Security violation in reportName: " + e.getMessage());
                throw new Exception("Invalid report name");
            }
        }

        boolean invoiceStatus = environment.getProperty("INVOICE_SEND_TO_FMS") == null ? false: Boolean.parseBoolean(environment.getProperty("INVOICE_SEND_TO_FMS"));
        Integer isSent = invoiceDao.checkSentToGLOrNot(invoiceGroupId.longValue());
        Map<String, Object> result = null;

        if(invoiceStatus && isSent.intValue() == 1) {
            commonDao.saveAPILog(methodName, "checkReportFileExistOrNot", "before checkReportFileExistOrNot for invgrp: "+invoiceGroupId,null);
            result = submitReportService.checkReportFileExistOrNot(invoiceNumber, batchNumber, invoiceGroupId, reportName);
            commonDao.saveAPILog(methodName, "checkReportFileExistOrNot", "after checkReportFileExistOrNot for invgrp:"+invoiceGroupId+" result: "+result,null);
            if(result == null) {
                commonDao.saveAPILog(methodName, "getFMSUploadURL", "before getFMSUploadURL for invgrp: "+invoiceGroupId,null);
                result = getFMSUploadURL(invoiceGroupId);
                commonDao.saveAPILog(methodName, "getFMSUploadURL", "after getFMSUploadURL for invgrp: "+invoiceGroupId,null);
            }
        }

        if (invoiceStatus && isSent != null && isSent == 1 && result != null) {
            return result;
        } else {
            boolean isConsolidatedAdjustment = submitReportService.IsAdjustmentsConsolidatedInvoiceData(invoiceGroupId);
            if(isConsolidatedAdjustment) {
                Map<String, Object> map = new HashMap<String, Object>();
                if(reportName.equalsIgnoreCase("Pre Invoice Audit") || reportName.equalsIgnoreCase("Invoice Report")){
                    return submitReportService.prepareReportNameForConsolidate(invoiceGroupId);
                }else {
                    map.put("REPORT_NAME", reportName);
                    return map;
                }
            }
            if (isFinalized == 0) {
                return submitReportService.getReportAuditIdByFuzzyNameForPreinvoice(invoiceNumber, batchNumber,
                        invoiceGroupId,reportName);
            } else {
                return submitReportService.getReportAuditIdByFuzzyNameForInvoice(invoiceNumber, batchNumber,
                        invoiceGroupId,reportName);
            }
        }
    }

    private Map<String, Object> getFMSUploadURL(Integer invoiceGroupId) {
        String methodName = new Throwable().getStackTrace()[0].getMethodName();
        commonDao.saveAPILog(methodName, "getPresignedURL", "before fetch preSignedURL for invoiceGroupId: "+invoiceGroupId,null);
        try {
            String fileRefId = invoiceService.getFileRefIdByInvoiceGroupID(invoiceGroupId);
            commonDao.saveAPILog(methodName, "getPresignedURL", "fileRefId for invgrpid: "+invoiceGroupId+" is "+fileRefId,null);
            if (fileRefId != null) {
                String url = uploadAPIService.getPreSignedURLByReferenceID(fileRefId);
                Map<String, Object> result = new HashMap<String, Object>();
                result.put("url", url);
                if(url == null || url.isEmpty()) {
                    return null;
                }
                commonDao.saveAPILog(methodName, "getPresignedURL", "after fetch preSignedURL for invoiceGroupId: "+invoiceGroupId,null);
                return result;
            } else {
                commonDao.saveAPILog(methodName, "getPresignedURL", "fileRefId is null for invoiceGroupId: "+invoiceGroupId,null);
                List<PreInvoiceAuditDto> preInvoiceAuditDtos = invoiceService.getInvoiceList(null,
                        invoiceGroupId.longValue(), null, null, null, null, null, null, null, 0, 0, null, null, null, 0,
                        400, 1);
                if (preInvoiceAuditDtos != null && !preInvoiceAuditDtos.isEmpty()) {
                    invoicePacketService.processInvoicePacket(preInvoiceAuditDtos.get(0), null, null);
                    String fileReferId = invoiceService.getFileRefIdByInvoiceGroupID(invoiceGroupId);
                    if (fileReferId != null) {
                        String url = uploadAPIService.getPreSignedURLByReferenceID(fileReferId);
                        Map<String, Object> result = new HashMap<String, Object>();
                        result.put("url", url);
                        return result;
                    } else {
                        return null;
                    }
                }
            }
            return null;
        } catch (Exception e) {
            commonDao.saveAPILog(methodName, "exception", "Exception in Class :"+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage(),null);
            return null;
        }
    }

    @RequestMapping(value = "/gtnController/getBatchEntryAuditIdByFuzzyName", method = RequestMethod.GET,headers = "Accept=application/json")
    @ResponseBody
    public Map<String, Object> getBatchEntryAuditIdByFuzzyName(Long invoiceGroupId, String reportName) throws Exception {
        logger.info("GtnController -> getBatchEntryAuditIdByFuzzyName");

        reportName = escapeHtml(reportName);
        reportName = unescapeHtml(reportName);

        try {
            if(reportName != null && !reportName.isEmpty()) {
                reportName = SecurityUtils.sanitizeFileName(reportName);
            }

            if(invoiceGroupId != null) {
                String invGroupId = SecurityUtils.sanitizeFileName(invoiceGroupId.toString());
                invoiceGroupId = Long.parseLong(invGroupId);
            }
        } catch (SecurityException e) {
            logger.error("Security violation in getBatchEntryAuditIdByFuzzyName: " + e.getMessage());
            throw new Exception("Invalid input parameters");
        }

        boolean isConsolidatedAdjustment = submitReportService.IsAdjustmentsConsolidatedInvoiceData(invoiceGroupId.intValue());
        if(isConsolidatedAdjustment) {
            Map<String, Object> map = new HashMap<String, Object>();
            if(reportName.equalsIgnoreCase("Batch Entry Audit") || reportName.equalsIgnoreCase("Client Batch Entry Audit")){
                return submitReportService.prepareReportNameForConsolidate(invoiceGroupId.intValue());
            }else {
                map.put("REPORT_NAME", reportName);
                return map;
            }
        } else {
            Map<String, Object> batchEntryAuditIdMap = submitReportService.getBatchEntryAuditIdByFuzzyNameNew(invoiceGroupId, reportName);
            return batchEntryAuditIdMap;
        }
    }

    @RequestMapping(value = "/gtnController/approveOrPreinvoice", method = RequestMethod.GET,headers = "Accept=application/json")
    @ResponseBody
    public PreInvoiceAuditDto approveOrPreinvoiceBatchTimecards(Long batchId, String action, Integer userId) throws Exception {
        logger.info("GtnController -> approveOrPreinvoiceBatchTimecards");
        String batchStatus = timecardService.getBatchStatus(batchId); // batchdto
        List<ApproveBatchDto> errorList = new ArrayList<ApproveBatchDto>();
        List<String> returnErrorList = new ArrayList<String>();

        String batchType = timecardService.getBatchTypeByBatchId(batchId);

        if(batchStatus!=null && batchStatus.equals("Approved")) {
            //	logger.info("Batch already approved skipping approve process");
        }else {
            errorList = timecardService.approveBatch(batchId, userId);
        }
        PreInvoiceAuditDto preInvoice = null;
        Integer errorCount =0;
        String errorMessage;
        preInvoice = new PreInvoiceAuditDto();

        for(ApproveBatchDto errors : errorList) {
            if(errors != null && (errors.getIsWarning()== null || errors.getIsWarning()==0)) {
                errorCount =1;
            }
            errorMessage = errors.getError_message();
            returnErrorList.add(errorMessage);
        }

        if(errorList == null || errorList.isEmpty() || errorCount == 0) {
            if(!BatchStatus.Approved.getStatus().equals(batchStatus)){
                BatchEventSentContext.setBatchEventSent(batchId);
            }
            int isPensionAdjustment = 0;
            isPensionAdjustment = preInvoiceAuditService.getPositiveTimecardsByBatch(batchId); // list for flag

            String queueStatus = environment.getProperty("QUEUE_ENABLED");
            if (queueStatus != null && queueStatus.equals("true")) {
                try {
                    if(batchType.equalsIgnoreCase(PENSION_BATCH)){
                        preInvoice = preInvoiceAuditService.ProcressPensionBatch(batchId, userId);
                        preInvoice.setErrorList(returnErrorList);
                        preInvoice.setBatchId(batchId);
                        preInvoice.setUpdateUser(userId);
                        gtnService.deleteInvoiceMessage(preInvoice.getInvoiceGroupId());
                        this.doInvoicingForPensionBatch(preInvoice);
                        return preInvoice;
                    }
                    preInvoice = preInvoiceAuditService.performGtnProcessToQueue(batchId, userId, isPensionAdjustment);
                    preInvoice.setErrorList(returnErrorList);
                    if(isPensionAdjustment == 1) {
                        preInvoice.setPensionAdjustment(true);
                        this.doPreInvoiceForAdjustments(preInvoice, userId, queueStatus);
                    }
                } catch(Exception e) {
                    preInvoice = this.preInvoice(batchId, userId, isPensionAdjustment, queueStatus);
                }
            } else {
                preInvoice = this.preInvoice(batchId, userId, isPensionAdjustment, queueStatus);
            }
        } else {
            //preInvoice = new PreInvoiceAuditDto();
            preInvoice.setErrorList(returnErrorList);
        }

        return preInvoice;

    }

    @RequestMapping(value = "/gtnController/uploadFile", method = RequestMethod.POST, headers = "Accept=application/json")
    @ResponseBody
    public String uploadFile(@RequestParam List<String> invoiceGroupList,@RequestParam Integer eorId,@RequestParam String type,@RequestParam Integer showActive) throws Exception {
        logger.info("GtnController -> uploadFile");
        Integer invoiceGroupId;
        JSONObject result = new JSONObject();
        StudioPlusFileUploadVO uploadVO;
        String[] strArr;
        result.put("status", "Status for File Upload");
        result.put("msg", "");

        if(type == null) {
            throw new Exception("Invalid request");
        }

        for(String str : invoiceGroupList) {
            strArr = str.split("\\~");
            uploadVO = new StudioPlusFileUploadVO();
            uploadVO.setInvoiceGroupId(Integer.parseInt(strArr[0].trim()));
            uploadVO.setBatches(strArr[1]);
            uploadVO.setReportName(strArr[2]);

            logger.info("upload start - "+uploadVO.getInvoiceGroupId());

            if(StringUtils.isBlank(strArr[0].trim())) {
                throw new Exception("Invalid request");
            }else {
                JSONObject res=uploadFile(uploadVO, eorId, type, showActive);
                result.put("msg", result.get("msg")+"</br>"+res.get("msg")+"");//System.lineSeparator()
            }
        }

        return result.toJSONString();
    }

    JSONObject uploadFile(StudioPlusFileUploadVO uploadVO,Integer eorId,String type, Integer showActive) throws Exception {
        JSONObject jsonVo = new JSONObject();
        Map<String, FMSDataVO> responseMap = null;
        int count=0;
        try {

            List<PreInvoiceAuditDto> preInvoiceAuditDtos = null;

            if(type.equalsIgnoreCase(UploadTypeEnum.INVOICE.name())) {
                preInvoiceAuditDtos = invoiceService.getInvoiceList(eorId, uploadVO.getInvoiceGroupId().longValue(),
                        null, null,null, null, null, null, null, showActive, 0, null, null, null, 0, 400, 1);

            } else {
                preInvoiceAuditDtos = preInvoiceAuditService.getPreInvoiceAuditList(eorId, uploadVO.getInvoiceGroupId().longValue(),
                        null, null, null,0, null, null, null, null, null, 0, 200, "", "");
            }
            if(preInvoiceAuditDtos != null && !preInvoiceAuditDtos.isEmpty()) {
                preInvoiceAuditDtos.get(0).setType(UploadTypeEnum.valueOf(type));
                responseMap = preInvoicePacketService.processInvoicePacket(preInvoiceAuditDtos.get(0), null, null, uploadVO);
            }

            jsonVo.put("status", "Success" );
            jsonVo.put("msg", "Reports uploaded successfully for Invoice group "+uploadVO.getInvoiceGroupId());

        } catch (Exception e) {
            jsonVo.put("status", "Error Uploading File for "+uploadVO.getInvoiceGroupId());
            jsonVo.put("msg", e.getMessage());
            throw new Exception("Error while uploading file for "+uploadVO.getInvoiceGroupId()+"\n"+e.getMessage());
        }
        finally {
            return jsonVo;
        }
    }

    @RequestMapping(value = "/gtnController/exportReportsToDrive", method = RequestMethod.POST, headers = "Accept=application/json")
    public @ResponseBody
    String generateFiles(@RequestBody List<PrintJobDto> printJobs, HttpServletResponse response, HttpServletRequest request) throws Exception {
        //	logger.info("Inside  downloadFileInDisk ");
        String isPreInvoiceStr = request.getHeader("isPreInvoice");
        String userId = request.getHeader("userId");
        userId = escapeHtml(userId);
        Boolean isPreinvoice = false;
        if(isPreInvoiceStr != null && !isPreInvoiceStr.isEmpty()) {
            isPreinvoice = Boolean.parseBoolean(isPreInvoiceStr);
        }
        if(printJobs == null || printJobs.isEmpty()) {
            throw new Exception("Invalid request");
        }
        String fileName = EMPTY_STRING;
        try {
            List<String> files = submitReportService.getFilesByInvoiceIds(printJobs);
            String errorMsg=files.stream().filter(data->data.contains("The report for the following invoices is not available in the ClientDisk folder Please regenerate")).findFirst().orElse(null);
            if(errorMsg!=null) {
                files=files.stream().filter(data->!data.contains(errorMsg)).collect(Collectors.toList());
            }

            if (files.size() == 1 && (files.get(0) != null && !files.get(0).isEmpty())) {
                fileName = files.get(0);
            } else if (files.size() > 1) {
                String zipFileName = submitReportService.zipAllReportFiles(isPreinvoice, userId, files,printJobs.get(0).getRequestFrom(),printJobs.get(0).getEorId());
                fileName = zipFileName;
            }
            return escapeHtml(fileName)+","+errorMsg;
        } catch (RuntimeException e) {
            commonDao.saveAPILog("generateFiles", "Exception", "Exception in Class : " + ExceptionUtils.getStackTrace(e), userId);
            throw new Exception(e.getMessage());
        } catch (Exception e) {
            logger.error("Exception in Class : " +ExceptionUtils.getStackTrace(e));
            throw new Exception("Error while uploading file");
        }
    }

    @RequestMapping(value = "/gtnController/downloadReportToDrive", method = RequestMethod.GET, headers = "Accept=application/json")
    public @ResponseBody
    void downloadFileInDisk(String fileName, String requestFrom, Long eorId, HttpServletResponse response) throws Exception {
        logger.info("Inside downloadFileInDrive");

        if(fileName == null || fileName.isEmpty()) {
            throw new Exception("Invalid request: filename is required");
        }

        String regex = ".*\\d+.*";
        if (!fileName.matches(regex)) {
            throw new Exception("Invalid File: must contain at least one digit");
        }

        InputStream inputStream = null;
        File file = null;

        try {
            String basePath;

            if(fileName.endsWith(".csv") || "btnExportPayrollUploads".equalsIgnoreCase(requestFrom)) {
                basePath = environment.getProperty("MOUNT_PATH") +
                        (eorId != null && eorId.compareTo(1l) == 0 ? "caps" : "pai") +
                        "/CLIENTDISK";
            } else {
                basePath = environment.getProperty("FILESERVER_OUTPATH");
            }

            // Use SecurityUtils for complete validation
            file = SecurityUtils.validateAndAccessFile(basePath, fileName);

            inputStream = new FileInputStream(file);

            if (fileName.contains(".zip")) {
                response.setContentType("application/zip");
            } else if (fileName.contains(".csv")) {
                response.setContentType("text/csv");
            } else {
                response.setContentType("application/pdf");
            }

            String safeFileName = SecurityUtils.sanitizeFileNameForHeader(fileName);
            response.setHeader("Content-Disposition", "attachment; filename=\"" + safeFileName + "\"");

            IOUtils.copy(inputStream, response.getOutputStream());
            response.flushBuffer();

            if (fileName.contains(".zip")) {
                boolean deleted = file.delete();
                if (!deleted) {
                    logger.warn("Could not delete temporary ZIP file: " + fileName);
                }
            }

            logger.info("File downloaded successfully: " + fileName);

        } catch (SecurityException e) {
            logger.error("Security violation in downloadFileInDisk: " + e.getMessage());
            throw new Exception("Access denied: " + e.getMessage());
        } catch (FileNotFoundException e) {
            logger.error("File not found: " + fileName, e);
            throw new Exception("Error: File not found");
        } catch (IOException e) {
            logger.error("IO error downloading file: " + fileName, e);
            throw new Exception("Error while downloading file");
        } finally {
            if(inputStream != null) {
                try {
                    inputStream.close();
                } catch (IOException e) {
                    logger.error("Error closing input stream", e);
                }
            }
        }
    }

    @RequestMapping(value = "/gtnController/logout", method = RequestMethod.GET, headers = "Accept=application/json")
    @ResponseBody
    public void logout(HttpServletResponse response, HttpServletRequest request) throws Exception {
        logger.info("GtnController -> logout");
        HttpSession session= request.getSession(false);

        //logger.info("Session from logout : " + session);

        if(session != null) {
            session.invalidate();
        }
        request.getSession().removeAttribute(ApplicationConstants.SECURED_TOKEN);
        request.getSession().removeAttribute(ApplicationConstants.TOKEN_TIME);
        this.eraseCookie(request, response);

    }
    public  void eraseCookie(HttpServletRequest req, HttpServletResponse resp) throws UnsupportedEncodingException {
        Cookie[] cookies = req.getCookies();
        if (cookies != null)
            for (Cookie cookie : cookies) {
                cookie.setValue("");
                cookie.setPath("/");
                cookie.setMaxAge(0);
                resp.addCookie(cookie);
            }
    }

    public static void addToZipFile(String fileName, File file, ZipOutputStream zos) throws FileNotFoundException, IOException {
        FileInputStream fis = new FileInputStream(file);
        ZipEntry zipEntry = new ZipEntry(fileName);
        zos.putNextEntry(zipEntry);

        byte[] bytes = new byte[1024];
        int length;
        while ((length = fis.read(bytes)) >= 0) {
            zos.write(bytes, 0, length);
        }

        zos.closeEntry();
        fis.close();
    }

    @RequestMapping(value = "/gtnController/saveInvoiceAutoFields", method = RequestMethod.POST, headers = "Accept=application/json")
    public @ResponseBody
    String saveInvoiceAutoFields(@RequestBody List<PreInvoiceAuditDto> invoiceGroupList) throws Exception {
        logger.info("gtnController -> saveInvoiceAutoFields");
        String checkPrintDate = invoiceGroupList.get(0).getCheckPrintDate();
        String approvalStatus = invoiceGroupList.get(0).getApprovalStatus();
        String autoMode = invoiceGroupList.get(0).getIsAutoMode();

        /* Date date = new
         * Date(); date = formatter.parse(formatter.format(date));
         */
        DateFormat formatter = new SimpleDateFormat("yyyy-MM-dd");
        LocalDate date = LocalDate.now();

        if ( checkPrintDate == null && approvalStatus == null && "Y".equalsIgnoreCase(autoMode)) {
            throw new Exception("Invoice group or Check Print Date or approval Status is required");
        }

        Date chkPrintDate = null;
        if(checkPrintDate != null && !checkPrintDate.isEmpty()) {
            chkPrintDate = formatter.parse(checkPrintDate);
            this.validateDate(chkPrintDate);
        }

        List<InvoiceGroupStatusDto> invoiceStatuses = preInvoiceAuditService.checkForFinalizeAndApprovalStatus(invoiceGroupList);

        boolean isSentToAccountingInvGrps =
                invoiceStatuses.stream().
                        anyMatch(invoiceStatus -> invoiceStatus.getIsSentToAccounting() == 1);

        boolean isCheckPrintedInvGrps =
                invoiceStatuses.stream().
                        anyMatch(invoiceStatus -> invoiceStatus.getIsCheckPrinted() == 1);

        boolean isReadyToPrintInvGrps =
                invoiceStatuses.stream().
                        anyMatch(invoiceStatus -> invoiceStatus.getIsReadyToPrint() == 1);

        if (isSentToAccountingInvGrps) {
            throw new Exception("The Invoice GroupId "+ invoiceGroupList.get(0).getInvoiceGroupId() +" is Already Processed to Sent to GL. Please select another Invoice Group.");
        }
        if (isCheckPrintedInvGrps) {
            throw new Exception("The Invoice GroupId "+ invoiceGroupList.get(0).getInvoiceGroupId() +" is Already Processed to check print. Please select another Invoice Group.");
        }
        if (isReadyToPrintInvGrps) {
            throw new Exception("The Invoice GroupId "+ invoiceGroupList.get(0).getInvoiceGroupId() +" is Already Processed to Ready to print. Please select another Invoice Group.");
        }
        // CHecking Net Calc Error
        Iterator<PreInvoiceAuditDto> itr = invoiceGroupList.iterator();
        while (itr.hasNext()) {
            PreInvoiceAuditDto dto = itr.next();
            boolean checkNetCalc = gtnService.checkForNetCalError(dto.getInvoiceGroupId(), Long.valueOf(dto.getEorId()),dto.getUpdateUser());
            if (checkNetCalc) {
                // Remove from list
                itr.remove();
            }
        }

        preInvoiceAuditService.updateInvoiceGroupAutoSave(invoiceGroupList);
        List<Long> batchIds = batchService.getBatchIdsByInvoiceGroupId(invoiceGroupList.get(0).getInvoiceGroupId());
        batchService.updateCheckPrintDate(batchIds, checkPrintDate, 0);
        //Inserting into checks print queue
        for(PreInvoiceAuditDto preInvoiceAuditDto : invoiceGroupList) {
            // Auto checkprint in invoicing screen
            if(StringUtils.isNotEmpty(preInvoiceAuditDto.getStatus()) && preInvoiceAuditDto.getStatus().equalsIgnoreCase(PROCESSED)
                    //&& result.getIsFinalized()==1
                    && !StringUtils.isBlank(approvalStatus)
                    && (approvalStatus.equalsIgnoreCase("1") || approvalStatus.equalsIgnoreCase("2"))
                    && autoMode.equalsIgnoreCase("Y")) {

                //	logger.info("gtnController -> setting up dto obj for chk print queue");
                logger.info(preInvoiceAuditDto.getInvoiceGroupId()+" | gtnController -> setting up dto obj for chk print queue");
                PrintJobDto printJobDto = new PrintJobDto();
                List<PrintJobDto> printJobLst = new ArrayList<PrintJobDto>();
                Integer bankId = preInvoiceAuditDao.getBankIdForOfficeLoc(preInvoiceAuditDto.getOfficeId(), preInvoiceAuditDto.getEorId(), preInvoiceAuditDto.getInvoiceGroupId());
                logger.info("bank Id - "+ bankId+"retivred and set for Inv grp Id -> "+preInvoiceAuditDto.getInvoiceGroupId());
                printJobDto.setInvoiceGroupId(preInvoiceAuditDto.getInvoiceGroupId());
                printJobDto.setClientId(preInvoiceAuditDto.getClientId());
                printJobDto.setEorId(preInvoiceAuditDto.getEorId());
                printJobDto.setPayDate(preInvoiceAuditDto.getPayDate());
                printJobDto.setIsAutoMode(preInvoiceAuditDto.getIsAutoMode());
                printJobDto.setApprovalStatus(preInvoiceAuditDto.getApprovalStatus());
                printJobDto.setCheckPrintDate(preInvoiceAuditDto.getCheckPrintDate());
                if(bankId == null) {
                    throw new Exception(printJobDto.getInvoiceGroupId()+" - Bank is not mapped to selected reacord's office location");
                }
                else {
                    printJobDto.setBankId(bankId);
                }
                printJobDto.setUserId(preInvoiceAuditDto.getUpdateUser());
                printJobLst.add(printJobDto);
//					System.out.println("bank id is "+bankId);
                System.out.println("date is "+ date);
                if (date.toString().equals(preInvoiceAuditDto.getCheckPrintDate())) {
                    //	logger.info("gtnController -> inserting into queue");
                    gtnCalculationService.updateInvoiceGroupStatus(preInvoiceAuditDto.getInvoiceGroupId(), GtnConstants.QUEUE);
                    gtnProducer.sendToQueue(CommonUtil.convertObjectToStr(printJobLst), ApplicationConstants.QUEUE_TYPE_CHKPRINT, Priority.VERYHIGH, preInvoiceAuditDto.getInvoiceGroupId()+"", "");
                    logger.info("gtnController -> after setting msg in the loop");
                }
            }
        }
        return "Success";
    }

    @RequestMapping(value = "/gtnController/savePreinvoiceAutoFields", method = RequestMethod.POST, headers = "Accept=application/json")
    public @ResponseBody
    String savePreinvoiceAutoFields(@RequestBody List<PreInvoiceAuditDto> invoiceGroupList) throws Exception {
        logger.info("gtnController -> savePreinvoiceAutoFields");
        invoiceGroupList = encodeClassList(new TypeReference<List<PreInvoiceAuditDto>>() {
        }, invoiceGroupList);
        List<Long> invGroupIds = new ArrayList<Long>();
        DateFormat formatter = new SimpleDateFormat("yyyy-MM-dd");
        LocalDate date = LocalDate.now();
        String invGroups = "";
        for (PreInvoiceAuditDto invoiceGroupDto : invoiceGroupList) {
            invGroups += invoiceGroupDto.getInvoiceGroupId() + ",";
        }

        invoiceGroupList.get(0).setInvoiceGroups(invGroups.replaceAll(",$", ""));

        List<InvoiceGroupStatusDto> invoiceStatuses = preInvoiceAuditService.checkForFinalizeAndApprovalStatus(invoiceGroupList);

        List<InvoiceGroupStatusDto> savedInvoiceGroups =
                invoiceStatuses.stream().
                        filter(invoiceStatus -> invoiceStatus.getIsFinalized() == 1)
                        .collect(Collectors.toList());
        if (!savedInvoiceGroups.isEmpty()) {
            throw new Exception("The Invoice GroupId "+ savedInvoiceGroups.get(0).getInvoiceGroupId() +" is Already Finalized. Please select another Invoice Group.");
        }

        if (!invoiceGroupList.isEmpty()) {
            preInvoiceAuditService.updateInvoiceGroupAutoSave(invoiceGroupList);

            for (PreInvoiceAuditDto preInvoiceAuditDto : invoiceGroupList) {
                if (preInvoiceAuditDto.getIsAutoMode().equalsIgnoreCase("Y")) {

                    if (preInvoiceAuditDto.getInvoiceGroupId() == null && preInvoiceAuditDto.getCheckPrintDate() == null && preInvoiceAuditDto.getApprovalStatus() == null) {
                        throw new Exception("Invoice group or Check Print Date or approval Status is required");
                    } else if (preInvoiceAuditDto.getCheckPrintDate() != null && !preInvoiceAuditDto.getCheckPrintDate().isEmpty()) {
                        Date chkPrintDate = null;
                        chkPrintDate = formatter.parse(invoiceGroupList.get(0).getCheckPrintDate());
                        this.validateDate(chkPrintDate);
                    } else if (StringUtils.isNotEmpty(preInvoiceAuditDto.getApprovalStatus())
                            && (preInvoiceAuditDto.getApprovalStatus().equals("1") || preInvoiceAuditDto.getApprovalStatus().equals("2"))
                            && preInvoiceAuditDto.getCheckPrintDate() == null) {
                        throw new Exception(preInvoiceAuditDto.getInvoiceGroupId() + " - Check Print Date is required for selected Approval Status");
                    } else {
                        Integer bankId = preInvoiceAuditDao.getBankIdForOfficeLoc(preInvoiceAuditDto.getOfficeId(), preInvoiceAuditDto.getEorId(), preInvoiceAuditDto.getInvoiceGroupId());
                        if (bankId == null) {
                            throw new Exception(preInvoiceAuditDto.getInvoiceGroupId() + " - Bank is not mapped to selected reacord's office location");
                        }
                    }


                    /*
                     * - Credit term is required
                     * - Approval status = 3
                     *   - check print date is current date or no date required
                     * - Approval Status = 1 or 2
                     *   - if credit terms COD CK or COD EFT, funds received(getIsAchDebitApproved) is required.
                     *   - if credit terms COD ACH, funds received is not required.
                     *   - check print date is todsay's date.
                     */
                    List<Long> batchIds = batchService.getBatchIdsByInvoiceGroupId(invoiceGroupList.get(0).getInvoiceGroupId());
                    batchService.updateCheckPrintDate(batchIds, preInvoiceAuditDto.getCheckPrintDate(), 0);
                    if (!StringUtils.isEmpty(preInvoiceAuditDto.getCreditTerms())
                            && ((date.toString().equals(preInvoiceAuditDto.getCheckPrintDate())
                            || (StringUtils.isEmpty(preInvoiceAuditDto.getCheckPrintDate()) && preInvoiceAuditDto.getApprovalStatus().equals("3")))
                            || (!(((preInvoiceAuditDto.getCreditTerms().equalsIgnoreCase("COD CK") || preInvoiceAuditDto.getCreditTerms().equalsIgnoreCase("COD EFT"))
                            && preInvoiceAuditDto.getIsAchDebitApproved() == 0)
                            || (preInvoiceAuditDto.getCreditTerms().equalsIgnoreCase("COD ACH") && preInvoiceAuditDto.getIsAchDebit() == 0))
                            && (preInvoiceAuditDto.getApprovalStatus().equals("1") || preInvoiceAuditDto.getApprovalStatus().equals("2"))
                            && (date.toString().equals(preInvoiceAuditDto.getCheckPrintDate())))
                    )) {
                        logger.info("gtnController -> inside queue loop before updating status to QUEUE");
                        invGroupIds.add(preInvoiceAuditDto.getInvoiceGroupId());
                        submitReportService.updateInvoiceStatusAsQueue(invGroupIds, false, invoiceGroupList.get(0).getUpdateUser(), ProcessTypeEnum.INVOICE);
                        invGroupIds.clear();
                        gtnProducer.sendToQueue(CommonUtil.convertObjectToStr(preInvoiceAuditDto), ApplicationConstants.QUEUE_TYPE_INVOICE, Priority.NORMAL, preInvoiceAuditDto.getInvoiceGroupId() + "", "");
                        logger.info("gtnController -> after setting msg in the loop");
                    }
                }
            }
        }
        return "Success";
    }
    private void validateDate(Date date) throws Exception {
        Date currentDate = new Date();
        currentDate = removeTime(currentDate);
        if(date.getTime() < currentDate.getTime()) {
            throw new Exception("Selected date could not be less than current date");
        }
    }
    public static Date removeTime(Date date) {
        Calendar cal = Calendar.getInstance();
        cal.setTime(date);
        cal.set(Calendar.HOUR_OF_DAY, 0);
        cal.set(Calendar.MINUTE, 0);
        cal.set(Calendar.SECOND, 0);
        cal.set(Calendar.MILLISECOND, 0);
        return cal.getTime();
    }
    @RequestMapping(value = "/gtnController/achDebitApprove", method = RequestMethod.POST, headers = "Accept=application/json")
    public @ResponseBody
    String achDebitApprove(@RequestParam Long invoiceGroupId, @RequestParam Integer updateUser, @RequestParam Integer eorId, @RequestParam Integer isFinalized) throws Exception {
        logger.info("GTNController -> achDebitApprove");

        invoiceService.achDebitApprove(invoiceGroupId, updateUser);
        //	logger.info("GTNController -> sendFundRecEmailtoCoordinator");
        invoiceService.sendFundRecMail(invoiceGroupId);
        invoiceService.sendInvoiceToQueue(invoiceGroupId, eorId, isFinalized, updateUser);
        return "Success";
    }
    private PreInvoiceAuditDto doInvoicingForPensionBatch(PreInvoiceAuditDto invoiceGroupDto)throws Exception {
        invoiceGroupDto = encodeClass(PreInvoiceAuditDto.class, invoiceGroupDto);
        String queueStatus = environment.getProperty("QUEUE_ENABLED");
        if (queueStatus != null && queueStatus.equals("true")) {
            submitReportService.updateInvoiceStatusAsQueue(invoiceGroupDto.getInvoiceGroupId(), false, invoiceGroupDto.getUpdateUser(), ProcessTypeEnum.INVOICE);
        }
        invoiceGroupDto = preInvoiceAuditService.finalizeInvoiceGroup(invoiceGroupDto.getClientId(), invoiceGroupDto.getInvoiceGroupId(), invoiceGroupDto.getEorId(), invoiceGroupDto.getUpdateUser(), invoiceGroupDto.getDate());
        return invoiceGroupDto;
    }

    @RequestMapping(value = "/gtnController/checkPrintCheckStatus", method = RequestMethod.POST, headers = "Accept=application/json")
    private @ResponseBody List<String> checkPrintCheckStatus(@RequestBody List<PrintJobDto> printJobs) throws Exception {
        List<Long> invoiceGroupIds = new ArrayList<Long>();
        List<String> invoiceGroupIdsChk = new ArrayList<String>();
        List<String> erroredinvGroupNums = new ArrayList<String>();
        try {
            for (PrintJobDto prntJbdto : printJobs) {
                if (CommonUtil.nullCheck(prntJbdto.getIsReprintChecks()) != 1)
                    invoiceGroupIds.add(prntJbdto.getInvoiceGroupId());
                invoiceGroupIdsChk.add(String.valueOf(prntJbdto.getInvoiceGroupId()));
            }
            String invoiceGroups = String.join(",", invoiceGroupIdsChk);
            List<InvoiceGroupStatusDto> invoiceStatuses = preInvoiceAuditService.checkForPrintCheckStatus(invoiceGroups);

            List<InvoiceGroupStatusDto> savedInvoiceGroups =
                    invoiceStatuses.stream().
                            filter(invoiceStatus -> invoiceStatus.getIsCheckPrinted() == 1 || invoiceStatus.getIsFinalized() != 1)
                            .collect(Collectors.toList());


            if (savedInvoiceGroups.size() > 0) {
                erroredinvGroupNums = savedInvoiceGroups.stream().map(savedInvoiceGroup -> savedInvoiceGroup.getInvoiceGroupId().toString()).collect(Collectors.toList());
                return erroredinvGroupNums;
            } else {
                return erroredinvGroupNums;
            }
        } catch (Exception e) {
            commonDao.saveAPILog("checkPrintCheckStatus", "GtnController -> checkPrintCheckStatus", "Exception  " + ExceptionUtils.getStackTrace(e), printJobs.get(0).getUserId() + "");
            throw e;
        }
    }
}