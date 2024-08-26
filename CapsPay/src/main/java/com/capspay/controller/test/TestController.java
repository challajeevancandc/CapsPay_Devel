package com.capspay.controller.test;


import com.capspay.controller.reports.SubmitReportController;
import com.capspay.utils.CommonUtil;
import com.capspay.utils.HttpClientUtil;
import com.capspay.utils.URLConstants;
import com.fasterxml.jackson.core.type.TypeReference;
import com.fasterxml.jackson.databind.DeserializationFeature;
import com.fasterxml.jackson.databind.ObjectMapper;

import java.io.File;
import java.io.FileOutputStream;
import java.net.URLEncoder;
import java.sql.Timestamp;
import java.text.SimpleDateFormat;
import java.util.Arrays;
import java.util.Date;
import java.util.ResourceBundle;

import com.symmetry.ste.STEException;
import org.apache.commons.io.FileUtils;
import org.apache.commons.lang.exception.ExceptionUtils;
import org.apache.http.HttpEntity;
import org.apache.http.HttpResponse;
import com.capspay.controller.ErrorHandlingController;
import com.capspay.controller.common.CommonController;
import com.capspay.quartz.schedule.vo.AuthResponse;
import org.apache.http.entity.StringEntity;
import org.apache.poi.ss.usermodel.Row;
import org.apache.poi.xssf.usermodel.XSSFSheet;
import org.apache.poi.xssf.usermodel.XSSFWorkbook;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.env.Environment;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;
import com.capspay.quartz.schedule.AutomateUploadExperianExportFileService;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

@RestController
public class TestController extends ErrorHandlingController {
    @Autowired
    Environment environment;

    @Autowired
    SubmitReportController submitReportController;

    @Autowired
    AutomateUploadExperianExportFileService experian;

    @RequestMapping(value = "/testController/downloadChecksFromFMS", method = RequestMethod.POST, headers = "Accept=application/json")
    @ResponseBody
    public String downloadChecksFromFMS(@RequestBody Map<String,Object> request) throws Exception {
        String  responseStr =  submitReportController.downloadChecksFromFMS(request);
        return responseStr;
    }
    @RequestMapping(value = "/testController/downloadCheckStub", method = RequestMethod.POST, headers = "Accept=application/json")
    @ResponseBody
    public String downloadCheckStub(@RequestBody Map<String,Object> request) throws Exception {

        String fileName = request.get("checkNumber")+"",
                outPath=environment.getProperty("FILESERVER_OUTPATH"),//"\\var\\chk",
                mountPath=environment.getProperty("MOUNT_PATH"),//"/var/capspay/",
                checkPath=environment.getProperty("FILESERVER_CHK_OUTPATH");// "/var/tmp";
        Boolean isCheck=(Boolean)request.get("isCheck");

        if(!"".equals(CommonUtil.nullCheck(fileName)))
        {
            fileName = request.get("checkNumber")+"";
        }
        else  {
            return "File Name can not be empty";
        }
        File resultFile=null;
        if(isCheck) {
            resultFile = new File(checkPath,
                    fileName + ".pdf").getAbsoluteFile();
        }
        if(!isCheck) {
            resultFile = new File(outPath,
                    fileName + ".pdf").getAbsoluteFile();
        }
        // Files.copy(resultFile.toPath(), new File(mountPath,
        //       fileName + ".pdf").toPath());
        if(resultFile.exists()) {
            FileUtils.copyFile(resultFile, new File(mountPath,
                    fileName + ".pdf"));
            return "File has been downloaded.";
        }
        else{
            return "File does not exist";

        }
    }

    @RequestMapping(value = "/testController/testExperianJob", method = RequestMethod.POST, headers = "Accept=application/json")
    @ResponseBody
    public String testExperianJob() throws Exception {
        if(!"capspay-prod".equalsIgnoreCase(CommonUtil.appName())) {
            experian.experianJobProcess();
        }
        return "experain completed";
    }

}
