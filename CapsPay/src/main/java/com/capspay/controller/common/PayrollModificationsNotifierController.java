package com.capspay.controller.common;

import com.capspay.controller.ErrorHandlingController;
import com.capspay.service.common.PayrollModificationsNotifierService;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.RestController;

import java.util.Map;

@RestController
public class PayrollModificationsNotifierController  extends ErrorHandlingController {
    private static final Logger logger = LoggerFactory.getLogger(PayrollModificationsNotifierController.class);

    @Autowired
    PayrollModificationsNotifierService payrollModificationsNotifierService;

    public void sendtoNotifierKafka(Map<String, Object> payrolModifyDetails) throws Exception {
        payrollModificationsNotifierService.sendtoNotifierKafka(payrolModifyDetails);
    }
}

