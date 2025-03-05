package com.capspay.service.common;

import java.util.Map;

public interface PayrollModificationsNotifierService {

    public void sendtoNotifierApi(Map<String, Object> jsonBody) throws Exception;

    public void sendtoNotifierKafka(Map<String, Object> jsonBody) throws Exception;

}
