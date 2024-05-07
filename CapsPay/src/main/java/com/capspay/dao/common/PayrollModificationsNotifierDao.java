package com.capspay.dao.common;

import com.fasterxml.jackson.core.JsonProcessingException;

import java.util.Map;

public interface PayrollModificationsNotifierDao {

    public void payrollModificationsNotifier(Map<String, Object> payrolModifyResp)throws JsonProcessingException;
}
