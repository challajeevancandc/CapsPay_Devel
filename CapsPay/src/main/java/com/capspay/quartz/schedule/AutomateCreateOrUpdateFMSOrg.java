package com.capspay.quartz.schedule;

import com.capspay.controller.common.CommonController;
import com.capspay.dao.common.CommonDao;
import com.capspay.dao.eor.EorDao;
import com.capspay.model.system.ScheduleErrorLog;
import com.capspay.quartz.schedule.vo.AuthResponse;
import com.capspay.quartz.schedule.vo.FileDataVO;
import com.capspay.utils.CommonUtil;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Component;

import java.text.SimpleDateFormat;
import java.util.Calendar;
import java.util.List;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
@Component("automateCreateOrUpdateFMSOrg")
public class AutomateCreateOrUpdateFMSOrg {

    private static final Logger logger = LoggerFactory.getLogger(AutomateCreateOrUpdateFMSOrg.class);

    @Autowired
    CreateOrgServiceV2 createOrgServiceV2;

    @Autowired
    CommonDao commonDao;

    @Autowired
    CommonController commonController;

    @Autowired
    EorDao eorDao;

    public void createOrUpdateMissingFMSOrg() {
        {
            String scheduleJob = ScheduleErrorLog.CREATE_OR_UPDATE_CLIENT_PROJECT_MISSING_FMS_ORG;
            String methodName = new Throwable().getStackTrace()[0].getMethodName();
            try {
                int isCheckIntervalEnabled = 0;
                String interval = new SimpleDateFormat("HH:mm").format(Calendar.getInstance().getTime());
                AuthResponse ar = commonController.fmsAuthentication(scheduleJob);
                isCheckIntervalEnabled = eorDao.fetchScheduleJobIntervalDetails(interval, scheduleJob);
                if (CommonUtil.nullCheck(isCheckIntervalEnabled) == 0) {
                    commonDao.saveAPILog(methodName, scheduleJob, "Job not triggered for the interval- " + interval, "");
                    //logger.debug("Upload Printed Checks FMS Job Schedule is not enabled for the Interval : " + interval);
                }
                if (CommonUtil.nullCheck(isCheckIntervalEnabled) == 1) {
                    commonDao.saveAPILog(methodName, scheduleJob, "Job triggered for the interval- " + interval, "");
                    List<FileDataVO> clientFileDataVOS = commonDao.getClientMissingFMSOrgDetails();
                    commonDao.saveAPILog(methodName, scheduleJob, "createOrUpdateClientFMSOrg Size: "+clientFileDataVOS.size()+" at interval :"+interval , "");
                    for (FileDataVO fileDataVO : clientFileDataVOS) {
                        try {
                            fileDataVO.setIsClientRequest(true);
                            fileDataVO.setJobType("scheduleClient");
                            createOrgServiceV2.createOrg(fileDataVO, ar);
                        } catch (Exception e) {
                            logger.error("Exception in createOrUpdateClientFMSOrg : " + e.getMessage());
                            commonDao.saveAPILog(methodName, scheduleJob, "Exception in createOrUpdateClientFMSOrg : " + e.getMessage(), fileDataVO.getCreatedBy()+"");
                        }
                    }
                    List<FileDataVO> projectFileDataVOS = commonDao.getProjectMissingFMSOrgDetails();
                    commonDao.saveAPILog(methodName, scheduleJob, "createOrUpdateProjectFMSOrg Size : "+ projectFileDataVOS.size()+" at interval :"+interval, "");
                    for (FileDataVO fileDataVO : projectFileDataVOS) {
                        try {
                            fileDataVO.setIsProjectRequest(true);
                            fileDataVO.setJobType("scheduleProject");
                            createOrgServiceV2.createOrg(fileDataVO, ar);
                        } catch (Exception e) {
                            logger.error("Exception in createOrUpdateProjectFMSOrg : " + e.getMessage());
                            commonDao.saveAPILog(methodName, scheduleJob, "Exception in createOrUpdateProjectFMSOrg : " + e.getMessage(), fileDataVO.getCreatedBy()+"");
                        }
                    }
                   List<FileDataVO> projectFileDataVOS2 = commonDao.getDeleteFMSOrgDetails(false);
                    commonDao.saveAPILog(methodName, scheduleJob, "deleteProjectFMSOrg Size : "+ projectFileDataVOS2.size()+" at interval :"+interval, "");
                    for (FileDataVO fileDataVO : projectFileDataVOS2) {
                        try {
                            Integer projId=fileDataVO.getProjectId();
                            fileDataVO.setIsProjectRequest(true);
                            fileDataVO.setJobType("scheduleDeleteProject");
                            commonDao.saveAPILog(methodName, scheduleJob, "deleteProjectFMSOrg projId: "+projId , "");
                            if(CommonUtil.nullCheck(fileDataVO.getProjectOrganizationId()) > 0) {
                            createOrgServiceV2.deleteOrganizationsByNameOrgId(fileDataVO.getProjectName(),fileDataVO.getProjectOrganizationId(),ar.getAccessToken(),projId+"",fileDataVO.getJobType(),"");
                            }
                        }catch (Exception e) {
                            logger.error("Exception in createOrUpdateProjectFMSOrg : " + e.getMessage());
                            commonDao.saveAPILog(methodName, scheduleJob, "Exception in deleteProjectFMSOrg : " + e.getMessage(), fileDataVO.getCreatedBy()+"");
                        }
                    }

                    List<FileDataVO> clientFileDataVOS2 = commonDao.getDeleteFMSOrgDetails(true);
                    commonDao.saveAPILog(methodName, scheduleJob, "deleteClientFMSOrg Size : "+ clientFileDataVOS2.size()+" at interval :"+interval, "");
                    for (FileDataVO fileDataVO : clientFileDataVOS2) {
                        try {
                            Integer clientId=fileDataVO.getClientId();
                            fileDataVO.setIsClientRequest(true);
                            fileDataVO.setJobType("scheduleDeleteClient");commonDao.saveAPILog("deleteClient", "deleteClient", "deleteClientFMSOrg clientId: "+clientId +" and clientOrgId "+fileDataVO.getClientOrganizationId(), "");
                            if(CommonUtil.nullCheck(fileDataVO.getClientOrganizationId()) > 0) {
                                createOrgServiceV2.deleteOrganizationsByNameOrgId(fileDataVO.getClientName(),fileDataVO.getClientOrganizationId(),ar.getAccessToken(),clientId+"",fileDataVO.getJobType(),"");
                            }
                        }catch (Exception e) {
                            logger.error("Exception in createOrUpdateProjectFMSOrg : " + e.getMessage());
                            commonDao.saveAPILog(methodName, scheduleJob, "Exception in deleteClientFMSOrg : " + e.getMessage(), fileDataVO.getCreatedBy()+"");
                        }
                   }
                }
            } catch (Exception e) {
                logger.error("Exception in createOrUpdateClientAndProjectFMSOrg : " + e.getMessage());
                commonDao.saveAPILog(methodName, scheduleJob, "Exception in createOrUpdateClientAndProjectFMSOrg : " + e.getMessage(), "");
            }
        }
    }
}
