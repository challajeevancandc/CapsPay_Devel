package com.capspay.service.common;

import java.util.Map;

public interface PayrollModificationsNotifier {

    public void sendtoNotifierApi(Map<String, Object> jsonBody) throws Exception;
    
}
