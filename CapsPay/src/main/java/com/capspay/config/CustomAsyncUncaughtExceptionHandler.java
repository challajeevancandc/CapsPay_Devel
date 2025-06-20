package com.capspay.config;

import com.capspay.dao.common.CommonDao;
import org.apache.commons.lang3.exception.ExceptionUtils;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.aop.interceptor.AsyncUncaughtExceptionHandler;
import org.springframework.stereotype.Component;

import java.lang.reflect.Method;
import java.util.Arrays;

@Component
public class CustomAsyncUncaughtExceptionHandler implements AsyncUncaughtExceptionHandler {

    private static final Logger logger = LoggerFactory.getLogger(CustomAsyncUncaughtExceptionHandler.class);

    private final CommonDao commonDao;

    public CustomAsyncUncaughtExceptionHandler(CommonDao commonDao) {
        this.commonDao = commonDao;
    }

    @Override
    public void handleUncaughtException(Throwable ex, Method method, Object... params) {
        logger.error(String.format("Error while executing method %s with params %s", method.getName(), Arrays.toString(params)), ex);
        String msg = String.format("Error while executing method %s with params %s: %s", method.getName(), Arrays.toString(params), ExceptionUtils.getStackTrace(ex));
        commonDao.saveAPILog("handleUncaughtException", "AsyncUncaughtExceptionHandler", msg, null);
    }
}
