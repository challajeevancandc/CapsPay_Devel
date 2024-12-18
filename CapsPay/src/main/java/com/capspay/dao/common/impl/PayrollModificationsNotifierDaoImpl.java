package com.capspay.dao.common.impl;

import com.capspay.dao.common.CommonDao;
import com.capspay.dao.common.PayrollModificationsNotifierDao;
import com.capspay.service.common.PayrollModificationsNotifierService;
import com.fasterxml.jackson.core.JsonProcessingException;
import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.env.Environment;
import org.springframework.stereotype.Repository;

import java.util.HashMap;
import java.util.List;
import java.util.Map;
@Repository
public class PayrollModificationsNotifierDaoImpl implements PayrollModificationsNotifierDao {

    private static final Logger logger = LoggerFactory.getLogger(PayrollModificationsNotifierDaoImpl.class);

    @Autowired
    Environment environment;

    @Autowired
    private SqlSessionTemplate sessionTemplate;

    @Autowired
    PayrollModificationsNotifierService payrollModificationsNotifierService;
    @Autowired
    CommonDao commonDao;

    public Map<String, Object> getEntityUpdates(Long entityId, String entity) {
        List<Map<String, Object>> entityDetails = null;
        entityDetails =  sessionTemplate.selectList("PayrollModificationsNotifierSqlMap.get" + entity + "Updates", entityId);
        if(entityDetails != null && entityDetails.size() > 0) {
            commonDao.saveAPILog("getEntityUpdates ", "getEntityUpdates Parameters", "getEntityUpdates Details = " + entityId != null ? entityId.toString() : "" + " entity :" + entity != null ? entity.toString() : "" , "");
        }
        return entityDetails!= null && entityDetails.size() > 0 ? entityDetails.get(0) : null;
    }

    @Override
    public void payrollModificationsNotifier(Map<String, Object> payrolModifyDetails) throws JsonProcessingException {
        try {
            if (environment.getProperty("PMN_API_URL") != null && !environment.getProperty("PMN_API_URL").isEmpty()) {
                Long entityId = null;
                Map<String, Object> payrolModifySouceDetails = new HashMap<String, Object>();

                if (payrolModifyDetails.containsKey("batchId") && !"".equals(payrolModifyDetails.get("batchId") + "")) {
                    entityId = (Long) payrolModifyDetails.get("batchId");
                    payrolModifySouceDetails = this.getEntityUpdates(entityId, "Batch");
                    if (payrolModifySouceDetails != null && payrolModifySouceDetails.size() > 0) {
                        payrolModifySouceDetails.put("entity", "Batch");
                        commonDao.saveAPILog("payrollModificationsNotifier ", "PayrollNotifications Batch", "Batch SouceDetails = " + payrolModifySouceDetails, "");
                    }
                }
                if (payrolModifyDetails.containsKey("invoiceGroupId") && !"".equals(payrolModifyDetails.get("invoiceGroupId") + "")) {
                    entityId = (Long) payrolModifyDetails.get("invoiceGroupId");
                    payrolModifySouceDetails = this.getEntityUpdates(entityId, "BatchInvoiceGroup");
                    if (payrolModifySouceDetails != null && payrolModifySouceDetails.size() > 0) {
                        payrolModifySouceDetails.put("entity", "Batch");
                        commonDao.saveAPILog("payrollModificationsNotifier ", "PayrollNotifications Batch", "Batch SouceDetails = " + payrolModifySouceDetails, "");
                    }

                }else if (payrolModifyDetails.containsKey("Project_location_id") && !"".equals(payrolModifyDetails.get("Project_location_id") + "")) {
                    entityId = Long.valueOf((Integer) payrolModifyDetails.get("Project_location_id"));
                    payrolModifySouceDetails = this.getEntityUpdates(entityId, "ProjectLocation");
                    if (payrolModifySouceDetails != null && payrolModifySouceDetails.size() > 0) {
                        payrolModifySouceDetails.put("entity", "ProjectLocation");
                        payrolModifySouceDetails.put("payrollUserId", payrolModifyDetails.get("userId"));
                        commonDao.saveAPILog("payrollModificationsNotifier ", "PayrollNotifications ProjectLocation", "ProjectLocation SouceDetails = " + payrolModifySouceDetails, "");
                    }

                } else if (payrolModifyDetails.containsKey("project_id") && !"".equals(payrolModifyDetails.get("project_id") + "")) {
                    entityId = Long.valueOf((Integer) payrolModifyDetails.get("project_id"));
                    //payrolModifySouceDetails = this.getEntityUpdates(entityId, "Project");
                    payrolModifySouceDetails.put("entity", "Project");
                    payrolModifySouceDetails.put("payrollId", entityId);
                    payrolModifySouceDetails.put("payrollUserId", payrolModifyDetails.get("userId"));
                    payrolModifySouceDetails.put("externalReferenceId", payrolModifyDetails.get("externalReferenceId"));
                    commonDao.saveAPILog("payrollModificationsNotifier ", "PayrollNotifications Project", "ProjectLocation SouceDetails = " + payrolModifySouceDetails, "");
                } else if (payrolModifyDetails.containsKey("client_id") && !"".equals(payrolModifyDetails.get("client_id") + "")) {
                    entityId = Long.valueOf((Integer) payrolModifyDetails.get("client_id"));
                    //payrolModifySouceDetails = this.getEntityUpdates(entityId, "Client");
                    payrolModifySouceDetails.put("entity", "Client");
                    payrolModifySouceDetails.put("payrollId", entityId);
                    payrolModifySouceDetails.put("payrollUserId", payrolModifyDetails.get("userId"));
                    commonDao.saveAPILog("payrollModificationsNotifier ", "PayrollNotifications Client", "ProjectLocation SouceDetails = " + payrolModifySouceDetails, "");
                } else if (payrolModifyDetails.containsKey("timecardHeaderId") && !"".equals(payrolModifyDetails.get("timecardHeaderId") + "")) {
                    entityId = (Long) payrolModifyDetails.get("timecardHeaderId");
                    if(payrolModifyDetails.containsKey("action") && payrolModifyDetails.get("action").equals("Delete")){
                        payrolModifySouceDetails = this.getEntityUpdates(entityId, "TimecardDelete");
                    }else{
                    payrolModifySouceDetails = this.getEntityUpdates(entityId, "Timecard");
                    }
                    if (payrolModifySouceDetails != null && payrolModifySouceDetails.size() > 0) {
                        payrolModifySouceDetails.put("entity", "Timecard");
                        commonDao.saveAPILog("payrollModificationsNotifier ", "PayrollNotifications Timecard", "Time Card SouceDetails = " + payrolModifySouceDetails, "");
                    }

                } else if (payrolModifyDetails.containsKey("employee_id") && !"".equals(payrolModifyDetails.get("employee_id") + "")) {
                    if (payrolModifyDetails.containsKey("batchId_emp") && !"".equals(payrolModifyDetails.get("batchId_emp") + "")) {
                        entityId = (Long) payrolModifyDetails.get("batchId_emp");
                        payrolModifySouceDetails = this.getEntityUpdates(entityId, "Employee");
                    }
                    payrolModifySouceDetails.put("entity", "Employee");
                    payrolModifySouceDetails.put("payrollId", payrolModifyDetails.get("employee_id"));
                    payrolModifySouceDetails.put("payrollUserId", payrolModifyDetails.get("userId"));
                    commonDao.saveAPILog("payrollModificationsNotifier ", "PayrollNotifications Employee", "Employee SouceDetails = " + payrolModifySouceDetails, "");
                } else if (payrolModifyDetails.containsKey("proj_employee_id") && !"".equals(payrolModifyDetails.get("proj_employee_id") + "")) {
                    entityId = (Long) payrolModifyDetails.get("proj_employee_id");
                    payrolModifySouceDetails = this.getEntityUpdates(entityId, "ProjectEmployee");
                    if (payrolModifySouceDetails != null && payrolModifySouceDetails.size() > 0) {
                        payrolModifySouceDetails.put("entity", "Employee");
                        payrolModifySouceDetails.put("payrollUserId", payrolModifyDetails.get("userId"));
                        commonDao.saveAPILog("payrollModificationsNotifier ", "PayrollNotifications ProjectEmployee", "ProjectEmployee SouceDetails = " + payrolModifySouceDetails, "");
                    }

                } else if (payrolModifyDetails.containsKey("client_employee_id") && !"".equals(payrolModifyDetails.get("client_employee_id") + "")) {
                    entityId = (Long) payrolModifyDetails.get("client_employee_id");
                    payrolModifySouceDetails = this.getEntityUpdates(entityId, "ClientEmployee");
                    if (payrolModifySouceDetails != null && payrolModifySouceDetails.size() > 0) {
                        payrolModifySouceDetails.put("entity", "Employee");
                        payrolModifySouceDetails.put("payrollUserId", payrolModifyDetails.get("userId"));
                        commonDao.saveAPILog("payrollModificationsNotifier ", "PayrollNotifications ClientEmployee", "ClientEmployee SouceDetails = " + payrolModifySouceDetails, "");
                    }

                }

                //integrate capspayOne notification method here
                if (payrolModifySouceDetails != null && payrolModifySouceDetails.size() > 0) {
                    payrolModifySouceDetails.put("action", payrolModifyDetails.get("action"));
                    payrollModificationsNotifierService.sendtoNotifierApi(payrolModifySouceDetails);
                    commonDao.saveAPILog("payrollModificationsNotifier ", "Notification sent to API", "PayrollNotifications Sent to API for "+payrolModifySouceDetails.get("action")+" - "+payrolModifySouceDetails.get("entity"), payrolModifySouceDetails.get("payrollUserId")+"");
                }
            }
        } catch (Exception e) {
            logger.error("Exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method : " + e.getStackTrace()[1].getMethodName() + " : " + e.getMessage());
            commonDao.saveAPILog(e.getStackTrace()[0].getMethodName(), "PayrollNotifications Exception", "Exception Message : " + e.getStackTrace()[0].getClassName() + ":" + e.getMessage(), "");
        }

    }
}
