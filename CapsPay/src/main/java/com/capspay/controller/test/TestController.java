package com.capspay.controller.test;

import com.capspay.controller.reports.SubmitReportController;
import com.capspay.controller.venueInterface.VenueInterfaceController;
import com.capspay.dao.common.CommonDao;
import com.capspay.dao.venueInterface.VenueInterfaceTimecardDao;
import com.capspay.quartz.schedule.AutomateUploadFileSagaIntacctService;
import com.capspay.quartz.schedule.GetOrganizationDetailsVO;
import com.capspay.quartz.schedule.GetOrganizationsVO;
import com.capspay.quartz.schedule.vo.ResponseVO;
import com.capspay.service.client.ClientService;
import com.capspay.service.client.ProjectService;
import com.capspay.service.symmetry.impl.AddressVerificationData;
import com.capspay.service.symmetry.impl.SymmetryAddressVerificationServiceImpl;
import com.capspay.service.test.TestService;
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
import org.apache.commons.io.IOUtils;
import org.apache.commons.lang3.exception.ExceptionUtils;
import org.apache.http.HttpEntity;
import org.apache.http.HttpResponse;
import com.capspay.controller.ErrorHandlingController;
import com.capspay.controller.common.CommonController;
import com.capspay.quartz.schedule.vo.AuthResponse;
import org.apache.http.entity.StringEntity;
import org.apache.pdfbox.pdmodel.PDDocument;
import org.apache.pdfbox.pdmodel.PDDocumentCatalog;
import org.apache.pdfbox.pdmodel.PDDocumentNameDictionary;
import org.apache.pdfbox.pdmodel.PDEmbeddedFilesNameTreeNode;
import org.apache.pdfbox.pdmodel.common.filespecification.PDComplexFileSpecification;
import org.apache.pdfbox.pdmodel.common.filespecification.PDEmbeddedFile;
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
import com.capspay.quartz.schedule.AutomateExperianExportFileService;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;import org.apache.commons.io.FileUtils;

@RestController
public class TestController extends ErrorHandlingController {

    @Autowired
    private CommonController commonController;

    @Autowired
    private ClientService clientService;

    @Autowired
    private ProjectService projectService;

    @Autowired
    private TestService testService;

    @Autowired
    Environment environment;

    @Autowired
    private VenueInterfaceTimecardDao venueInterfaceTimecardDao;
    @Autowired
    private VenueInterfaceController venueInterfaceController;

    @Autowired
    private CommonDao commonDao;

    @Autowired
    SubmitReportController submitReportController;
    @Autowired
    SymmetryAddressVerificationServiceImpl symmetryAddressVerificationServiceImpl;

    @Autowired
    AutomateExperianExportFileService experian;

    @Autowired
    AutomateUploadFileSagaIntacctService automateUploadFileSagaIntacctService;

    @RequestMapping(value = "/testController/getOrganizationDetailsFromFMS", method = RequestMethod.GET, headers = "Accept=application/json")
    public @ResponseBody
    List<Map<String, Object>> getOrganizationDetailsFromFMS() throws Exception {

        Map<String, String> headers = new HashMap<String, String>();
        ResponseVO responseVO = null;
        List<GetOrganizationDetailsVO> getOrganizationsVOs = new ArrayList<GetOrganizationDetailsVO>();
        List<GetOrganizationDetailsVO> getOrgsVOs = new ArrayList<GetOrganizationDetailsVO>();
        List<GetOrganizationDetailsVO> duplicateOrgsVOs = new ArrayList<GetOrganizationDetailsVO>();
        List<GetOrganizationDetailsVO> duplicateProjectOrgsVOs = new ArrayList<GetOrganizationDetailsVO>();
        List<GetOrganizationDetailsVO> finalGetOrganizationsVOs = new ArrayList<GetOrganizationDetailsVO>();
        List<GetOrganizationDetailsVO> finalGetOrgsVOs = new ArrayList<GetOrganizationDetailsVO>();
        List<Map<String, Object>> matchingResponseVO = new ArrayList<>();
        try {
            // Call to FMS
            AuthResponse authResponse = commonController.fmsAuthentication("getOrganizationDetailsFromFMS");
            headers.put("Authorization", "Bearer " + authResponse.getAccessToken());
            HttpResponse httpResponse = HttpClientUtil.getAPI(environment.getProperty("FMS_BASE_URL") + URLConstants.GET_ORG_LIST, headers);
            HttpEntity responseEntity = httpResponse.getEntity();
            ObjectMapper objectMapper = new ObjectMapper();
            objectMapper.disable(DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES);
            responseVO = objectMapper.readValue(responseEntity.getContent(), ResponseVO.class);
            if (httpResponse.getStatusLine().getStatusCode() == 200) {
                LinkedHashMap<String, List<GetOrganizationDetailsVO>> dataMap = (LinkedHashMap<String, List<GetOrganizationDetailsVO>>) responseVO.getResult();
                getOrgsVOs = objectMapper.convertValue(
                        dataMap.get("items"),
                        new TypeReference<List<GetOrganizationDetailsVO>>() {
                        });
                getOrganizationsVOs.addAll(getOrgsVOs);
                if (getOrgsVOs != null && !getOrgsVOs.isEmpty()) {
                    for (GetOrganizationDetailsVO getOrganizationsVO : getOrgsVOs) {
                        headers.put("Authorization", "Bearer " + authResponse.getAccessToken());
                        HttpResponse httpResp = HttpClientUtil.getAPI(environment.getProperty("FMS_BASE_URL") + URLConstants.GET_CHILD_ORG_LIST_BY_PARENTID + "?parentId=" + getOrganizationsVO.getId(), headers);
                        HttpEntity responseEnt = httpResp.getEntity();
                        ObjectMapper objectMap = new ObjectMapper();
                        objectMap.disable(DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES);
                        responseVO = objectMap.readValue(responseEnt.getContent(), ResponseVO.class);
                        if (httpResp.getStatusLine().getStatusCode() == 200) {
                            LinkedHashMap<String, List<GetOrganizationDetailsVO>> dataMapp = (LinkedHashMap<String, List<GetOrganizationDetailsVO>>) responseVO.getResult();
                            finalGetOrganizationsVOs = objectMap.convertValue(
                                    dataMapp.get("items"),
                                    new TypeReference<List<GetOrganizationDetailsVO>>() {
                                    });
                            getOrganizationsVOs.addAll(finalGetOrganizationsVOs);
                        }
                    }
                }
                if (finalGetOrganizationsVOs != null && !finalGetOrganizationsVOs.isEmpty()) {
                    for (GetOrganizationDetailsVO getOrganizationsVO : finalGetOrganizationsVOs) {
                        headers.put("Authorization", "Bearer " + authResponse.getAccessToken());
                        HttpResponse httpResp = HttpClientUtil.getAPI(environment.getProperty("FMS_BASE_URL") + URLConstants.GET_CHILD_ORG_LIST_BY_PARENTID + "?parentId=" + getOrganizationsVO.getId(), headers);
                        HttpEntity responseEnt = httpResp.getEntity();
                        ObjectMapper objectMap = new ObjectMapper();
                        objectMap.disable(DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES);
                        responseVO = objectMap.readValue(responseEnt.getContent(), ResponseVO.class);
                        if (httpResp.getStatusLine().getStatusCode() == 200) {
                            LinkedHashMap<String, List<GetOrganizationDetailsVO>> dataMapp = (LinkedHashMap<String, List<GetOrganizationDetailsVO>>) responseVO.getResult();
                            finalGetOrgsVOs = objectMap.convertValue(
                                    dataMapp.get("items"),
                                    new TypeReference<List<GetOrganizationDetailsVO>>() {
                                    });
                            getOrganizationsVOs.addAll(finalGetOrgsVOs);
                        }
                    }
                }
                    List<Map<String, Object>> clientDetails = clientService.getClientDetailsList();
                    int rownum = 0;
                    int cellnum = 0;
                    Date date = new Date();
                    SimpleDateFormat sdf = new SimpleDateFormat("yyMMdd_HHmmss");
                    String dateTime = sdf.format(date);
                    FileOutputStream out = new FileOutputStream(
                            new File(environment.getProperty("MOUNT_PATH") + "fmsOrgMismatchReport/" + "fmsOrgMismatchReport_" + dateTime + ".xls"));
                    XSSFWorkbook workbook = new XSSFWorkbook();
                    XSSFSheet sheet = workbook.createSheet("ClientMismatchedOrgData");
                    Row row = sheet.createRow(0);
                    row.createCell(cellnum).setCellValue("CLIENTID");
                    row.createCell(++cellnum).setCellValue("CLIENTNAME");
                    row.createCell(++cellnum).setCellValue("CLIENTORGID");
                    row.createCell(++cellnum).setCellValue("PARENTCLIENTID");
                    row.createCell(++cellnum).setCellValue("PARENTCLIENTORGID");
                    row.createCell(++cellnum).setCellValue("FMSEXTERNALID");
                    row.createCell(++cellnum).setCellValue("FMSORGID");
                    row.createCell(++cellnum).setCellValue("FMSPARENTORGID");
                    row.createCell(++cellnum).setCellValue("DISPLAYNAME");
                    row.createCell(++cellnum).setCellValue("REASON FOR MISMATCH");
                    int rowNum = 1;
                    for (int i = 0; i < clientDetails.size(); i++) {
                        Integer clientId = (Integer) clientDetails.get(i).get("clientId");
                        String clientName = (String) clientDetails.get(i).get("clientName");
                        Integer clientOrganizationId = (Integer) clientDetails.get(i).get("clientOrgId");
                        Integer clientParentId = (Integer) clientDetails.get(i).get("clientParentId");
                        Integer clientParentOrganizationId = (Integer) clientDetails.get(i).get("parentClientOrgId");
                        if (getOrganizationsVOs != null && !getOrganizationsVOs.isEmpty()) {
                            for (GetOrganizationDetailsVO getOrganizationsVO : getOrganizationsVOs) {
                                cellnum = 0;
                                if (CommonUtil.nullCheck(getOrganizationsVO.getExternalId()).equals(CommonUtil.nullCheck(String.valueOf(clientId)))
                                        && (CommonUtil.nullCheck(clientName.trim()).equals(CommonUtil.nullCheck(getOrganizationsVO.getDisplayName().trim())))
                                        && clientOrganizationId == null) {
                                    matchingResponseVO.add(clientDetails.get(i));

                                    Row rw = sheet.createRow(rowNum);
                                    rw.createCell(cellnum).setCellValue(CommonUtil.nullCheck((Integer) clientDetails.get(i).get("clientId")) == 0 ? 0 : (Integer) clientDetails.get(i).get("clientId"));
                                    rw.createCell(++cellnum).setCellValue(CommonUtil.nullCheck((String) clientDetails.get(i).get("clientName")) == null ? "null" : clientDetails.get(i).get("clientName") + "");
                                    rw.createCell(++cellnum).setCellValue(CommonUtil.nullCheck((Integer) clientDetails.get(i).get("clientOrgId")) == 0 ? "null" : clientDetails.get(i).get("clientOrgId").toString());
                                    rw.createCell(++cellnum).setCellValue(CommonUtil.nullCheck((Integer) clientDetails.get(i).get("clientParentId")) == 0 ? "null" : clientDetails.get(i).get("clientParentId").toString());
                                    rw.createCell(++cellnum).setCellValue(CommonUtil.nullCheck((Integer) clientDetails.get(i).get("parentClientOrgId")) == 0 ? "null" : clientDetails.get(i).get("parentClientOrgId").toString());
                                    rw.createCell(++cellnum).setCellValue(CommonUtil.nullCheck(getOrganizationsVO.getExternalId()).equals("0") ? "null" : getOrganizationsVO.getExternalId() + "");
                                    rw.createCell(++cellnum).setCellValue(CommonUtil.nullCheck(getOrganizationsVO.getId()).equals("0") ? "null" : getOrganizationsVO.getId() + "");
                                    rw.createCell(++cellnum).setCellValue(CommonUtil.nullCheck(getOrganizationsVO.getParentId()).equals("0") ? "null" : getOrganizationsVO.getParentId() + "");
                                    rw.createCell(++cellnum).setCellValue(CommonUtil.nullCheck(getOrganizationsVO.getDisplayName()).equals("") ? "null" : getOrganizationsVO.getDisplayName());
                                    rw.createCell(++cellnum).setCellValue("CLIENT ORG ID IS NULL");
                                    rowNum++;
                                    break;
                                }else if (CommonUtil.nullCheck(getOrganizationsVO.getExternalId()).equals(CommonUtil.nullCheck(String.valueOf(clientId)))
                                        && (CommonUtil.nullCheck(clientName.trim()).equals(CommonUtil.nullCheck(getOrganizationsVO.getDisplayName().trim())))
                                        && clientParentOrganizationId == null) {
                                    matchingResponseVO.add(clientDetails.get(i));

                                    Row rw = sheet.createRow(rowNum);
                                    rw.createCell(cellnum).setCellValue(CommonUtil.nullCheck((Integer) clientDetails.get(i).get("clientId")) == 0 ? 0 : (Integer) clientDetails.get(i).get("clientId"));
                                    rw.createCell(++cellnum).setCellValue(CommonUtil.nullCheck((String) clientDetails.get(i).get("clientName")) == null ? "null" : clientDetails.get(i).get("clientName") + "");
                                    rw.createCell(++cellnum).setCellValue(CommonUtil.nullCheck((Integer) clientDetails.get(i).get("clientOrgId")) == 0 ? "null" : clientDetails.get(i).get("clientOrgId").toString());
                                    rw.createCell(++cellnum).setCellValue(CommonUtil.nullCheck((Integer) clientDetails.get(i).get("clientParentId")) == 0 ? "null" : clientDetails.get(i).get("clientParentId").toString());
                                    rw.createCell(++cellnum).setCellValue(CommonUtil.nullCheck((Integer) clientDetails.get(i).get("parentClientOrgId")) == 0 ? "null" : clientDetails.get(i).get("parentClientOrgId").toString());
                                    rw.createCell(++cellnum).setCellValue(CommonUtil.nullCheck(getOrganizationsVO.getExternalId()).equals("0") ? "null" : getOrganizationsVO.getExternalId() + "");
                                    rw.createCell(++cellnum).setCellValue(CommonUtil.nullCheck(getOrganizationsVO.getId()).equals("0") ? "null" : getOrganizationsVO.getId() + "");
                                    rw.createCell(++cellnum).setCellValue(CommonUtil.nullCheck(getOrganizationsVO.getParentId()).equals("0") ? "null" : getOrganizationsVO.getParentId() + "");
                                    rw.createCell(++cellnum).setCellValue(CommonUtil.nullCheck(getOrganizationsVO.getDisplayName()).equals("") ? "null" : getOrganizationsVO.getDisplayName());
                                    rw.createCell(++cellnum).setCellValue("PARENT CLIENT ORG ID IS NULL");
                                    rowNum++;
                                    break;
                                }else if (CommonUtil.nullCheck(getOrganizationsVO.getExternalId()).equals(CommonUtil.nullCheck(String.valueOf(clientId)))
                                        && (CommonUtil.nullCheck(clientOrganizationId).equals(CommonUtil.nullCheck(getOrganizationsVO.getId()))
                                        && !CommonUtil.nullCheck(clientName.trim()).equals(CommonUtil.nullCheck(getOrganizationsVO.getDisplayName().trim())))) {
                                    matchingResponseVO.add(clientDetails.get(i));

                                    Row rw = sheet.createRow(rowNum);
                                    rw.createCell(cellnum).setCellValue(CommonUtil.nullCheck((Integer) clientDetails.get(i).get("clientId")) == 0 ? 0 : (Integer) clientDetails.get(i).get("clientId"));
                                    rw.createCell(++cellnum).setCellValue(CommonUtil.nullCheck((String) clientDetails.get(i).get("clientName")) == null ? "null" : clientDetails.get(i).get("clientName").toString());
                                    rw.createCell(++cellnum).setCellValue(CommonUtil.nullCheck((Integer) clientDetails.get(i).get("clientOrgId")) == 0 ? "null" : clientDetails.get(i).get("clientOrgId").toString());
                                    rw.createCell(++cellnum).setCellValue(CommonUtil.nullCheck((Integer) clientDetails.get(i).get("clientParentId")) == 0 ? "null" : clientDetails.get(i).get("clientParentId").toString());
                                    rw.createCell(++cellnum).setCellValue(CommonUtil.nullCheck((Integer) clientDetails.get(i).get("parentClientOrgId")) == 0 ? "null" : clientDetails.get(i).get("parentClientOrgId").toString());
                                    rw.createCell(++cellnum).setCellValue(CommonUtil.nullCheck(getOrganizationsVO.getExternalId()).equals("0") ? "null" : getOrganizationsVO.getExternalId() + "");
                                    rw.createCell(++cellnum).setCellValue(CommonUtil.nullCheck(getOrganizationsVO.getId()).equals("0") ? "null" : getOrganizationsVO.getId() + "");
                                    rw.createCell(++cellnum).setCellValue(CommonUtil.nullCheck(getOrganizationsVO.getParentId()).equals("0") ? "null" : getOrganizationsVO.getParentId() + "");
                                    rw.createCell(++cellnum).setCellValue(CommonUtil.nullCheck(getOrganizationsVO.getDisplayName()).equals("") ? "null" : getOrganizationsVO.getDisplayName());
                                    rw.createCell(++cellnum).setCellValue("CLIENTNAME AND DISPLAYNAME MISMATCH");
                                    rowNum++;
                                    break;
                                }  else if (CommonUtil.nullCheck(getOrganizationsVO.getExternalId()).equals(CommonUtil.nullCheck(String.valueOf(clientId)))
                                        && CommonUtil.nullCheck(clientName.trim()).equals(CommonUtil.nullCheck(getOrganizationsVO.getDisplayName().trim()))
                                        && (!CommonUtil.nullCheck(clientOrganizationId).equals(CommonUtil.nullCheck(getOrganizationsVO.getId())))) {
                                    matchingResponseVO.add(clientDetails.get(i));
                                    headers.put("Authorization", "Bearer " + authResponse.getAccessToken());
                                    HttpResponse httpResp = HttpClientUtil.getAPI(environment.getProperty("FMS_BASE_URL") + URLConstants.GET_ORG_LIST_BY_EXTERNAL_ID + "?ExternalId=" + getOrganizationsVO.getExternalId(), headers);
                                    HttpEntity responseEnt = httpResp.getEntity();
                                    ObjectMapper objectMap = new ObjectMapper();
                                    objectMap.disable(DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES);
                                    responseVO = objectMap.readValue(responseEnt.getContent(), ResponseVO.class);
                                    if (httpResp.getStatusLine().getStatusCode() == 200) {
                                        LinkedHashMap<String, List<GetOrganizationDetailsVO>> dataMapp = (LinkedHashMap<String, List<GetOrganizationDetailsVO>>) responseVO.getResult();
                                        duplicateOrgsVOs = objectMap.convertValue(
                                                dataMapp.get("items"),
                                                new TypeReference<List<GetOrganizationDetailsVO>>() {
                                                });
                                    }
                                    if(duplicateOrgsVOs != null && !duplicateOrgsVOs.isEmpty()){
                                        if(duplicateOrgsVOs.size() > 1){
                                            Row rw = sheet.createRow(rowNum);
                                            rw.createCell(cellnum).setCellValue(CommonUtil.nullCheck((Integer) clientDetails.get(i).get("clientId")) == 0 ? 0 : (Integer) clientDetails.get(i).get("clientId"));
                                            rw.createCell(++cellnum).setCellValue(CommonUtil.nullCheck((String) clientDetails.get(i).get("clientName")) == null ? "null" : clientDetails.get(i).get("clientName").toString());
                                            rw.createCell(++cellnum).setCellValue(CommonUtil.nullCheck((Integer) clientDetails.get(i).get("clientOrgId")) == 0 ? "null" : clientDetails.get(i).get("clientOrgId").toString());
                                            rw.createCell(++cellnum).setCellValue(CommonUtil.nullCheck((Integer) clientDetails.get(i).get("clientParentId")) == 0 ? "null" : clientDetails.get(i).get("clientParentId").toString());
                                            rw.createCell(++cellnum).setCellValue(CommonUtil.nullCheck((Integer) clientDetails.get(i).get("parentClientOrgId")) == 0 ? "null" : clientDetails.get(i).get("parentClientOrgId").toString());
                                            rw.createCell(++cellnum).setCellValue(CommonUtil.nullCheck(getOrganizationsVO.getExternalId()).equals("0") ? "null" : getOrganizationsVO.getExternalId() + "");
                                            rw.createCell(++cellnum).setCellValue(CommonUtil.nullCheck(getOrganizationsVO.getId()).equals("0") ? "null" : getOrganizationsVO.getId() + "");
                                            rw.createCell(++cellnum).setCellValue(CommonUtil.nullCheck(getOrganizationsVO.getParentId()).equals("0") ? "null" : getOrganizationsVO.getParentId() + "");
                                            rw.createCell(++cellnum).setCellValue(CommonUtil.nullCheck(getOrganizationsVO.getDisplayName()).equals("") ? "null" : getOrganizationsVO.getDisplayName());
                                            rw.createCell(++cellnum).setCellValue("DUPLICATE CLIENTORG FOUND");
                                            rowNum++;
                                            break;
                                        }else{
                                            Row rw = sheet.createRow(rowNum);
                                            rw.createCell(cellnum).setCellValue(CommonUtil.nullCheck((Integer) clientDetails.get(i).get("clientId")) == 0 ? 0 : (Integer) clientDetails.get(i).get("clientId"));
                                            rw.createCell(++cellnum).setCellValue(CommonUtil.nullCheck((String) clientDetails.get(i).get("clientName")) == null ? "null" : clientDetails.get(i).get("clientName").toString());
                                            rw.createCell(++cellnum).setCellValue(CommonUtil.nullCheck((Integer) clientDetails.get(i).get("clientOrgId")) == 0 ? "null" : clientDetails.get(i).get("clientOrgId").toString());
                                            rw.createCell(++cellnum).setCellValue(CommonUtil.nullCheck((Integer) clientDetails.get(i).get("clientParentId")) == 0 ? "null" : clientDetails.get(i).get("clientParentId").toString());
                                            rw.createCell(++cellnum).setCellValue(CommonUtil.nullCheck((Integer) clientDetails.get(i).get("parentClientOrgId")) == 0 ? "null" : clientDetails.get(i).get("parentClientOrgId").toString());
                                            rw.createCell(++cellnum).setCellValue(CommonUtil.nullCheck(getOrganizationsVO.getExternalId()).equals("0") ? "null" : getOrganizationsVO.getExternalId() + "");
                                            rw.createCell(++cellnum).setCellValue(CommonUtil.nullCheck(getOrganizationsVO.getId()).equals("0") ? "null" : getOrganizationsVO.getId() + "");
                                            rw.createCell(++cellnum).setCellValue(CommonUtil.nullCheck(getOrganizationsVO.getParentId()).equals("0") ? "null" : getOrganizationsVO.getParentId() + "");
                                            rw.createCell(++cellnum).setCellValue(CommonUtil.nullCheck(getOrganizationsVO.getDisplayName()).equals("") ? "null" : getOrganizationsVO.getDisplayName());
                                            rw.createCell(++cellnum).setCellValue("CLIENTORGID MISMATCH");
                                            rowNum++;
                                            break;
                                        }
                                    }

                                }

                                //parent mismatch

                                else if (CommonUtil.nullCheck(getOrganizationsVO.getExternalId()).equals(CommonUtil.nullCheck(String.valueOf(clientId)))
                                        && (CommonUtil.nullCheck(clientOrganizationId).equals(CommonUtil.nullCheck(getOrganizationsVO.getId()))
                                        && CommonUtil.nullCheck(clientName.trim()).equals(CommonUtil.nullCheck(getOrganizationsVO.getDisplayName().trim()))
                                        && (!CommonUtil.nullCheck(clientParentOrganizationId).equals(CommonUtil.nullCheck(getOrganizationsVO.getParentId()))))) {
                                    matchingResponseVO.add(clientDetails.get(i));

                                    Row rw = sheet.createRow(rowNum);
                                    rw.createCell(cellnum).setCellValue(CommonUtil.nullCheck((Integer) clientDetails.get(i).get("clientId")) == 0 ? 0 : (Integer) clientDetails.get(i).get("clientId"));
                                    rw.createCell(++cellnum).setCellValue(CommonUtil.nullCheck((String) clientDetails.get(i).get("clientName")) == null ? "null" : clientDetails.get(i).get("clientName").toString());
                                    rw.createCell(++cellnum).setCellValue(CommonUtil.nullCheck((Integer) clientDetails.get(i).get("clientOrgId")) == 0 ? "null" : clientDetails.get(i).get("clientOrgId").toString());
                                    rw.createCell(++cellnum).setCellValue(CommonUtil.nullCheck((Integer) clientDetails.get(i).get("clientParentId")) == 0 ? "null" : clientDetails.get(i).get("clientParentId").toString());
                                    rw.createCell(++cellnum).setCellValue(CommonUtil.nullCheck((Integer) clientDetails.get(i).get("parentClientOrgId")) == 0 ? "null" : clientDetails.get(i).get("parentClientOrgId").toString());
                                    rw.createCell(++cellnum).setCellValue(CommonUtil.nullCheck(getOrganizationsVO.getExternalId()).equals("0") ? "null" : getOrganizationsVO.getExternalId() + "");
                                    rw.createCell(++cellnum).setCellValue(CommonUtil.nullCheck(getOrganizationsVO.getId()).equals("0") ? "null" : getOrganizationsVO.getId() + "");
                                    rw.createCell(++cellnum).setCellValue(CommonUtil.nullCheck(getOrganizationsVO.getParentId()).equals("0") ? "null" : getOrganizationsVO.getParentId() + "");
                                    rw.createCell(++cellnum).setCellValue(CommonUtil.nullCheck(getOrganizationsVO.getDisplayName()).equals("") ? "null" : getOrganizationsVO.getDisplayName());
                                    rw.createCell(++cellnum).setCellValue("PARENTID MISMATCH");
                                    rowNum++;
                                    break;
                                } else if ((CommonUtil.nullCheck(clientOrganizationId).equals(CommonUtil.nullCheck(getOrganizationsVO.getId()))
                                        && (!CommonUtil.nullCheck(getOrganizationsVO.getExternalId()).equals(CommonUtil.nullCheck(String.valueOf(clientId)))))) {
                                    matchingResponseVO.add(clientDetails.get(i));
                                    Row rw = sheet.createRow(rowNum);
                                    rw.createCell(cellnum).setCellValue(CommonUtil.nullCheck((Integer) clientDetails.get(i).get("clientId")) == 0 ? 0 : (Integer) clientDetails.get(i).get("clientId"));
                                    rw.createCell(++cellnum).setCellValue(CommonUtil.nullCheck((String) clientDetails.get(i).get("clientName")) == null ? "null" : clientDetails.get(i).get("clientName").toString());
                                    rw.createCell(++cellnum).setCellValue(CommonUtil.nullCheck((Integer) clientDetails.get(i).get("clientOrgId")) == 0 ? "null" : clientDetails.get(i).get("clientOrgId").toString());
                                    rw.createCell(++cellnum).setCellValue(CommonUtil.nullCheck((Integer) clientDetails.get(i).get("clientParentId")) == 0 ? "null" : clientDetails.get(i).get("clientParentId").toString());
                                    rw.createCell(++cellnum).setCellValue(CommonUtil.nullCheck((Integer) clientDetails.get(i).get("parentClientOrgId")) == 0 ? "null" : clientDetails.get(i).get("parentClientOrgId").toString());
                                    rw.createCell(++cellnum).setCellValue(CommonUtil.nullCheck(getOrganizationsVO.getExternalId()).equals("0") ? "null" : getOrganizationsVO.getExternalId() + "");
                                    rw.createCell(++cellnum).setCellValue(CommonUtil.nullCheck(getOrganizationsVO.getId()).equals("0") ? "null" : getOrganizationsVO.getId() + "");
                                    rw.createCell(++cellnum).setCellValue(CommonUtil.nullCheck(getOrganizationsVO.getParentId()).equals("0") ? "null" : getOrganizationsVO.getParentId() + "");
                                    rw.createCell(++cellnum).setCellValue(CommonUtil.nullCheck(getOrganizationsVO.getDisplayName()).equals("") ? "null" : getOrganizationsVO.getDisplayName());
                                    rw.createCell(++cellnum).setCellValue("CLIENTID AND EXTERNALID MISMATCH");
                                    rowNum++;
                                    break;
                                }
                            }
                        }
                    }
                    List<Map<String, Object>> projectDetails = projectService.getProjectDetailsList();
                    XSSFSheet projSheet = workbook.createSheet("ProjectMismatchedOrgData");
                    Row row1 = projSheet.createRow(0);
                    cellnum=0;
                    row1.createCell(cellnum).setCellValue("PROJECTID");
                    row1.createCell(++cellnum).setCellValue("PROJECTNAME");
                    row1.createCell(++cellnum).setCellValue("PROJECTORGID");
                    row1.createCell(++cellnum).setCellValue("CLIENTID");
                    row1.createCell(++cellnum).setCellValue("CLIENTORGID");
                    row1.createCell(++cellnum).setCellValue("FMSEXTERNALID");
                    row1.createCell(++cellnum).setCellValue("FMSORGID");
                    row1.createCell(++cellnum).setCellValue("FMSPARENTORGID");
                    row1.createCell(++cellnum).setCellValue("DISPLAYNAME");
                    row1.createCell(++cellnum).setCellValue("REASON FOR MISMATCH");
                    int rowNo = 1;
                    System.out.println("projectDetails.size(): " + projectDetails.size());

                    for (int i = 0; i < projectDetails.size(); i++) {
                        Integer projectId = (Integer) projectDetails.get(i).get("projectId");
                        String projectName = (String) projectDetails.get(i).get("projectName");
                        Integer projectOrgId = (Integer) projectDetails.get(i).get("projectOrgId");
                        Integer clientId = (Integer) projectDetails.get(i).get("clientId");
                        Integer clientOrgId = (Integer) projectDetails.get(i).get("clientOrgId");
                        if (getOrganizationsVOs != null && !getOrganizationsVOs.isEmpty()) {
                            for (GetOrganizationDetailsVO getOrganizationsVO : getOrganizationsVOs) {
                                cellnum = 0;
                                if (CommonUtil.nullCheck(getOrganizationsVO.getExternalId()).equals(CommonUtil.nullCheck(String.valueOf(projectId)))
                                        && (CommonUtil.nullCheck(projectName.trim()).equals(CommonUtil.nullCheck(getOrganizationsVO.getDisplayName().trim())))
                                        && projectOrgId == null) {
                                    matchingResponseVO.add(projectDetails.get(i));
                                    Row rw = projSheet.createRow(rowNo);
                                    rw.createCell(cellnum).setCellValue(CommonUtil.nullCheck((Integer) projectDetails.get(i).get("projectId")) == 0 ? 0 : (Integer) projectDetails.get(i).get("projectId"));
                                    rw.createCell(++cellnum).setCellValue(CommonUtil.nullCheck((String) projectDetails.get(i).get("projectName")).equals("") ? "null" : projectDetails.get(i).get("projectName") + "");
                                    rw.createCell(++cellnum).setCellValue(CommonUtil.nullCheck(projectDetails.get(i).get("projectOrgId") + "").equals("") ? "null" : projectDetails.get(i).get("projectOrgId") + "");
                                    rw.createCell(++cellnum).setCellValue(CommonUtil.nullCheck(projectDetails.get(i).get("clientId") + "").equals("") ? "null" : projectDetails.get(i).get("clientId") + "");
                                    rw.createCell(++cellnum).setCellValue(CommonUtil.nullCheck(projectDetails.get(i).get("clientOrgId") + "").equals("") ? "null" : projectDetails.get(i).get("clientOrgId") + "");
                                    rw.createCell(++cellnum).setCellValue(CommonUtil.nullCheck(getOrganizationsVO.getExternalId()).equals("0") ? "null" : getOrganizationsVO.getExternalId() + "");
                                    rw.createCell(++cellnum).setCellValue(CommonUtil.nullCheck(getOrganizationsVO.getId()).equals("0") ? "null" : getOrganizationsVO.getId() + "");
                                    rw.createCell(++cellnum).setCellValue(CommonUtil.nullCheck(getOrganizationsVO.getParentId()).equals("0") ? "null" : getOrganizationsVO.getParentId() + "");
                                    rw.createCell(++cellnum).setCellValue(CommonUtil.nullCheck(getOrganizationsVO.getDisplayName()).equals("") ? "null" : getOrganizationsVO.getDisplayName());
                                    rw.createCell(++cellnum).setCellValue("PROJECT ORG ID IS NULL");
                                    rowNo++;
                                    break;
                                } else if (CommonUtil.nullCheck(getOrganizationsVO.getExternalId()).equals(CommonUtil.nullCheck(String.valueOf(projectId)))
                                        && (CommonUtil.nullCheck(projectOrgId).equals(CommonUtil.nullCheck(getOrganizationsVO.getId()))
                                        && !CommonUtil.nullCheck(projectName.trim()).equals(CommonUtil.nullCheck(getOrganizationsVO.getDisplayName().trim())))) {
                                    matchingResponseVO.add(projectDetails.get(i));
                                    Row rw = projSheet.createRow(rowNo);
                                    rw.createCell(cellnum).setCellValue(CommonUtil.nullCheck((Integer) projectDetails.get(i).get("projectId")) == 0 ? 0 : (Integer) projectDetails.get(i).get("projectId"));
                                    rw.createCell(++cellnum).setCellValue(CommonUtil.nullCheck((String) projectDetails.get(i).get("projectName")).equals("") ? "null" : projectDetails.get(i).get("projectName") + "");
                                    rw.createCell(++cellnum).setCellValue(CommonUtil.nullCheck(projectDetails.get(i).get("projectOrgId") + "").equals("") ? "null" : projectDetails.get(i).get("projectOrgId") + "");
                                    rw.createCell(++cellnum).setCellValue(CommonUtil.nullCheck(projectDetails.get(i).get("clientId") + "").equals("") ? "null" : projectDetails.get(i).get("clientId") + "");
                                    rw.createCell(++cellnum).setCellValue(CommonUtil.nullCheck(projectDetails.get(i).get("clientOrgId") + "").equals("") ? "null" : projectDetails.get(i).get("clientOrgId") + "");
                                    rw.createCell(++cellnum).setCellValue(CommonUtil.nullCheck(getOrganizationsVO.getExternalId()).equals("0") ? "null" : getOrganizationsVO.getExternalId() + "");
                                    rw.createCell(++cellnum).setCellValue(CommonUtil.nullCheck(getOrganizationsVO.getId()).equals("0") ? "null" : getOrganizationsVO.getId() + "");
                                    rw.createCell(++cellnum).setCellValue(CommonUtil.nullCheck(getOrganizationsVO.getParentId()).equals("0") ? "null" : getOrganizationsVO.getParentId() + "");
                                    rw.createCell(++cellnum).setCellValue(CommonUtil.nullCheck(getOrganizationsVO.getDisplayName()).equals("") ? "null" : getOrganizationsVO.getDisplayName());
                                    rw.createCell(++cellnum).setCellValue("PROJECT NAME AND DISPLAYNAME MISMATCH");
                                    rowNo++;
                                    break;
                                } else if (CommonUtil.nullCheck(getOrganizationsVO.getExternalId()).equals(CommonUtil.nullCheck(String.valueOf(projectId)))
                                        && CommonUtil.nullCheck(projectName.trim()).equals(CommonUtil.nullCheck(getOrganizationsVO.getDisplayName().trim()))
                                        && (!CommonUtil.nullCheck(projectOrgId).equals(CommonUtil.nullCheck(getOrganizationsVO.getId())))) {
                                    matchingResponseVO.add(projectDetails.get(i));
                                    Row rw = projSheet.createRow(rowNo);
                                    rw.createCell(cellnum).setCellValue(CommonUtil.nullCheck((Integer) projectDetails.get(i).get("projectId")) == 0 ? 0 : (Integer) projectDetails.get(i).get("projectId"));
                                    rw.createCell(++cellnum).setCellValue(CommonUtil.nullCheck((String) projectDetails.get(i).get("projectName")).equals("") ? "null" : projectDetails.get(i).get("projectName") + "");
                                    rw.createCell(++cellnum).setCellValue(CommonUtil.nullCheck(projectDetails.get(i).get("projectOrgId") + "").equals("") ? "null" : projectDetails.get(i).get("projectOrgId") + "");
                                    rw.createCell(++cellnum).setCellValue(CommonUtil.nullCheck(projectDetails.get(i).get("clientId") + "").equals("") ? "null" : projectDetails.get(i).get("clientId") + "");
                                    rw.createCell(++cellnum).setCellValue(CommonUtil.nullCheck(projectDetails.get(i).get("clientOrgId") + "").equals("") ? "null" : projectDetails.get(i).get("clientOrgId") + "");
                                    rw.createCell(++cellnum).setCellValue(CommonUtil.nullCheck(getOrganizationsVO.getExternalId()).equals("0") ? "null" : getOrganizationsVO.getExternalId() + "");
                                    rw.createCell(++cellnum).setCellValue(CommonUtil.nullCheck(getOrganizationsVO.getId()).equals("0") ? "null" : getOrganizationsVO.getId() + "");
                                    rw.createCell(++cellnum).setCellValue(CommonUtil.nullCheck(getOrganizationsVO.getParentId()).equals("0") ? "null" : getOrganizationsVO.getParentId() + "");
                                    rw.createCell(++cellnum).setCellValue(CommonUtil.nullCheck(getOrganizationsVO.getDisplayName()).equals("") ? "null" : getOrganizationsVO.getDisplayName());
                                    rw.createCell(++cellnum).setCellValue("PROJECTORGID MISMATCH");
                                    rowNo++;
                                    break;
                                   /* headers.put("Authorization", "Bearer " + authResponse.getAccessToken());
                                    HttpResponse httpResp = HttpClientUtil.getAPI(environment.getProperty("FMS_BASE_URL") + URLConstants.GET_ORG_LIST_BY_EXTERNAL_ID + "?ExternalId=" + getOrganizationsVO.getExternalId(), headers);
                                    HttpEntity responseEnt = httpResp.getEntity();
                                    ObjectMapper objectMap = new ObjectMapper();
                                    objectMap.disable(DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES);
                                    responseVO = objectMap.readValue(responseEnt.getContent(), ResponseVO.class);
                                    if (httpResp.getStatusLine().getStatusCode() == 200) {
                                        LinkedHashMap<String, List<GetOrganizationDetailsVO>> dataMapp = (LinkedHashMap<String, List<GetOrganizationDetailsVO>>) responseVO.getResult();
                                        duplicateProjectOrgsVOs = objectMap.convertValue(
                                                dataMapp.get("items"),
                                                new TypeReference<List<GetOrganizationDetailsVO>>() {
                                                });
                                    }
                                    if (duplicateOrgsVOs != null && !duplicateOrgsVOs.isEmpty()) {
                                        if (duplicateOrgsVOs.size() > 1) {
                                            Row rw = sheet.createRow(rowNum);
                                            rw.createCell(cellnum).setCellValue(CommonUtil.nullCheck((Integer) clientDetails.get(i).get("clientId")) == 0 ? 0 : (Integer) clientDetails.get(i).get("clientId"));
                                            rw.createCell(++cellnum).setCellValue(CommonUtil.nullCheck((String) clientDetails.get(i).get("clientName")) == null ? "null" : clientDetails.get(i).get("clientName").toString());
                                            rw.createCell(++cellnum).setCellValue(CommonUtil.nullCheck((Integer) clientDetails.get(i).get("clientOrgId")) == 0 ? "null" : clientDetails.get(i).get("clientOrgId").toString());
                                            rw.createCell(++cellnum).setCellValue(CommonUtil.nullCheck((Integer) clientDetails.get(i).get("clientParentId")) == 0 ? "null" : clientDetails.get(i).get("clientParentId").toString());
                                            rw.createCell(++cellnum).setCellValue(CommonUtil.nullCheck((Integer) clientDetails.get(i).get("parentClientOrgId")) == 0 ? "null" : clientDetails.get(i).get("parentClientOrgId").toString());
                                            rw.createCell(++cellnum).setCellValue(CommonUtil.nullCheck(getOrganizationsVO.getExternalId()).equals("0") ? "null" : getOrganizationsVO.getExternalId() + "");
                                            rw.createCell(++cellnum).setCellValue(CommonUtil.nullCheck(getOrganizationsVO.getId()).equals("0") ? "null" : getOrganizationsVO.getId() + "");
                                            rw.createCell(++cellnum).setCellValue(CommonUtil.nullCheck(getOrganizationsVO.getParentId()).equals("0") ? "null" : getOrganizationsVO.getParentId() + "");
                                            rw.createCell(++cellnum).setCellValue(CommonUtil.nullCheck(getOrganizationsVO.getDisplayName()).equals("") ? "null" : getOrganizationsVO.getDisplayName());
                                            rw.createCell(++cellnum).setCellValue("DUPLICATE PROJECTORG FOUND");
                                            rowNum++;
                                            break;
                                        } else {
                                            Row rw = projSheet.createRow(rowNo);
                                            rw.createCell(cellnum).setCellValue(CommonUtil.nullCheck((Integer) projectDetails.get(i).get("projectId")) == 0 ? 0 : (Integer) projectDetails.get(i).get("projectId"));
                                            rw.createCell(++cellnum).setCellValue(CommonUtil.nullCheck((String) projectDetails.get(i).get("projectName")).equals("") ? "null" : projectDetails.get(i).get("projectName") + "");
                                            rw.createCell(++cellnum).setCellValue(CommonUtil.nullCheck(projectDetails.get(i).get("projectOrgId") + "").equals("") ? "null" : projectDetails.get(i).get("projectOrgId") + "");
                                            rw.createCell(++cellnum).setCellValue(CommonUtil.nullCheck(projectDetails.get(i).get("clientId") + "").equals("") ? "null" : projectDetails.get(i).get("clientId") + "");
                                            rw.createCell(++cellnum).setCellValue(CommonUtil.nullCheck(projectDetails.get(i).get("clientOrgId") + "").equals("") ? "null" : projectDetails.get(i).get("clientOrgId") + "");
                                            rw.createCell(++cellnum).setCellValue(CommonUtil.nullCheck(getOrganizationsVO.getExternalId()).equals("0") ? "null" : getOrganizationsVO.getExternalId() + "");
                                            rw.createCell(++cellnum).setCellValue(CommonUtil.nullCheck(getOrganizationsVO.getId()).equals("0") ? "null" : getOrganizationsVO.getId() + "");
                                            rw.createCell(++cellnum).setCellValue(CommonUtil.nullCheck(getOrganizationsVO.getParentId()).equals("0") ? "null" : getOrganizationsVO.getParentId() + "");
                                            rw.createCell(++cellnum).setCellValue(CommonUtil.nullCheck(getOrganizationsVO.getDisplayName()).equals("") ? "null" : getOrganizationsVO.getDisplayName());
                                            rw.createCell(++cellnum).setCellValue("PROJECTORGID MISMATCH");
                                            rowNo++;
                                            break;
                                        }
                                    }*/
                                    //parent mismatch

                                }else if (CommonUtil.nullCheck(getOrganizationsVO.getExternalId()).equals(CommonUtil.nullCheck(String.valueOf(projectId)))
                                        && (CommonUtil.nullCheck(projectOrgId).equals(CommonUtil.nullCheck(getOrganizationsVO.getId()))
                                        && CommonUtil.nullCheck(projectName.trim()).equals(CommonUtil.nullCheck(getOrganizationsVO.getDisplayName().trim()))
                                        && (!CommonUtil.nullCheck(clientOrgId).equals(CommonUtil.nullCheck(getOrganizationsVO.getParentId()))))) {
                                    matchingResponseVO.add(projectDetails.get(i));
                                    Row rw = projSheet.createRow(rowNo);
                                    rw.createCell(cellnum).setCellValue(CommonUtil.nullCheck((Integer) projectDetails.get(i).get("projectId")) == 0 ? 0 : (Integer) projectDetails.get(i).get("projectId"));
                                    rw.createCell(++cellnum).setCellValue(CommonUtil.nullCheck((String) projectDetails.get(i).get("projectName")).equals("") ? "null" : projectDetails.get(i).get("projectName") + "");
                                    rw.createCell(++cellnum).setCellValue(CommonUtil.nullCheck(projectDetails.get(i).get("projectOrgId") + "").equals("") ? "null" : projectDetails.get(i).get("projectOrgId") + "");
                                    rw.createCell(++cellnum).setCellValue(CommonUtil.nullCheck(projectDetails.get(i).get("clientId") + "").equals("") ? "null" : projectDetails.get(i).get("clientId") + "");
                                    rw.createCell(++cellnum).setCellValue(CommonUtil.nullCheck(projectDetails.get(i).get("clientOrgId") + "").equals("") ? "null" : projectDetails.get(i).get("clientOrgId") + "");
                                    rw.createCell(++cellnum).setCellValue(CommonUtil.nullCheck(getOrganizationsVO.getExternalId()).equals("0") ? "null" : getOrganizationsVO.getExternalId() + "");
                                    rw.createCell(++cellnum).setCellValue(CommonUtil.nullCheck(getOrganizationsVO.getId()).equals("0") ? "null" : getOrganizationsVO.getId() + "");
                                    rw.createCell(++cellnum).setCellValue(CommonUtil.nullCheck(getOrganizationsVO.getParentId()).equals("0") ? "null" : getOrganizationsVO.getParentId() + "");
                                    rw.createCell(++cellnum).setCellValue(CommonUtil.nullCheck(getOrganizationsVO.getDisplayName()).equals("") ? "null" : getOrganizationsVO.getDisplayName());
                                    rw.createCell(++cellnum).setCellValue("PARENTID MISMATCH");
                                    rowNo++;
                                    break;
                                } else if ((CommonUtil.nullCheck(projectOrgId).equals(CommonUtil.nullCheck(getOrganizationsVO.getId()))
                                        && (!CommonUtil.nullCheck(getOrganizationsVO.getExternalId()).equals(CommonUtil.nullCheck(String.valueOf(projectId)))))) {
                                    matchingResponseVO.add(projectDetails.get(i));
                                    Row rw = projSheet.createRow(rowNo);
                                    rw.createCell(cellnum).setCellValue(CommonUtil.nullCheck((Integer) projectDetails.get(i).get("projectId")) == 0 ? 0 : (Integer) projectDetails.get(i).get("projectId"));
                                    rw.createCell(++cellnum).setCellValue(CommonUtil.nullCheck((String) projectDetails.get(i).get("projectName")).equals("") ? "null" : projectDetails.get(i).get("projectName") + "");
                                    rw.createCell(++cellnum).setCellValue(CommonUtil.nullCheck(projectDetails.get(i).get("projectOrgId") + "").equals("") ? "null" : projectDetails.get(i).get("projectOrgId") + "");
                                    rw.createCell(++cellnum).setCellValue(CommonUtil.nullCheck(projectDetails.get(i).get("clientId") + "").equals("") ? "null" : projectDetails.get(i).get("clientId") + "");
                                    rw.createCell(++cellnum).setCellValue(CommonUtil.nullCheck(projectDetails.get(i).get("clientOrgId") + "").equals("") ? "null" : projectDetails.get(i).get("clientOrgId") + "");
                                    rw.createCell(++cellnum).setCellValue(CommonUtil.nullCheck(getOrganizationsVO.getExternalId()).equals("0") ? "null" : getOrganizationsVO.getExternalId() + "");
                                    rw.createCell(++cellnum).setCellValue(CommonUtil.nullCheck(getOrganizationsVO.getId()).equals("0") ? "null" : getOrganizationsVO.getId() + "");
                                    rw.createCell(++cellnum).setCellValue(CommonUtil.nullCheck(getOrganizationsVO.getParentId()).equals("0") ? "null" : getOrganizationsVO.getParentId() + "");
                                    rw.createCell(++cellnum).setCellValue(CommonUtil.nullCheck(getOrganizationsVO.getDisplayName()).equals("") ? "null" : getOrganizationsVO.getDisplayName());
                                    rw.createCell(++cellnum).setCellValue("PROJECTID AND EXTERNALID MISMATCH");
                                    rowNo++;
                                    break;
                                }
                            }
                        }
                    }
                    workbook.write(out);
                    workbook.close();

            }
            } catch(Exception e){
                throw new Exception("Error while fetching organization details from FMS" + e.getMessage());
            }
            return matchingResponseVO;

    }

    @RequestMapping(value = "/testController/processVenue", method = RequestMethod.GET, headers = "Accept=application/json")
    public @ResponseBody List<String> processVenue(){
        ResourceBundle resource = ResourceBundle.getBundle("buildInfo");
        String serverEnvironment = resource.getString("serverEnvironment");
        if (!"PROD".equals(serverEnvironment)) {
            List<Integer> interfaceBatchIds=venueInterfaceTimecardDao.getInterfaceBatchIds();
            int count=0;
            List<String> response=new ArrayList<>();
            for(Integer batchId:interfaceBatchIds){
                count++;
                try {
                    String msg=venueInterfaceController.venueInterfaceProcess(batchId+"");
                    response.add(msg+" count:"+count);
                } catch (Exception e) {
                    commonDao.saveAPILog("VenueInterface", "VenueInterfaceProcess", batchId+":Exception in VenueInterfaceProcess : " + ExceptionUtils.getStackTrace(e), null);
                    response.add("batchId: "+batchId+" count: "+count+":Exception in VenueInterfaceProcess : " + ExceptionUtils.getStackTrace(e));
                }
            }
            return response;
        }
        return Arrays.asList("Process not allowed in PROD environment");

    }

    @RequestMapping(value = "/testController/downloadChecksFromFMS", method = RequestMethod.POST, headers = "Accept=application/json")
    @ResponseBody
    public String downloadChecksFromFMS(@RequestBody Map<String,Object> request) throws Exception {
        String  responseStr =  submitReportController.downloadChecksFromFMS(request);
        return responseStr;
    }

    @RequestMapping(value = "/testController/geoCodeService", method = RequestMethod.POST, headers = "Accept=application/json")
    public @ResponseBody AddressVerificationData geoCodeService(@RequestBody AddressVerificationData addressVerificationData) throws STEException {
        AddressVerificationData avd = symmetryAddressVerificationServiceImpl.geoCodeAddressNew(addressVerificationData);
        return avd;
    }


    @RequestMapping(value = "/testController/geoCodeServiceAddressesValidation", method = RequestMethod.POST, headers = "Accept=application/json")
    public @ResponseBody List<Map<String, String>> geoCodeServiceAddressesValidation(@RequestBody Map<String, Object> input) throws STEException {
        try {

            List<Map<String, String>> addressDetails = testService.getEmployeeAddressDetails(input);
            String methodName = new Throwable().getStackTrace()[0].getMethodName();
            commonDao.saveAPILog(methodName,"getAddressDetailsSize" ,"Size of address list fetched from DB: "+addressDetails.size(), null);
            List<Map<String, String>> mismatchAddressDetails = new ArrayList<>();
            for (Map<String, String> addressDetail : addressDetails) {
                AddressVerificationData addressVerificationData = new AddressVerificationData();
                addressVerificationData.setOriginalAddress1(addressDetail.get("addrLine1"));
                addressVerificationData.setOriginalAddress2(addressDetail.get("addrLine2"));
                addressVerificationData.setOriginalState(addressDetail.get("state"));
                addressVerificationData.setOriginalCity(addressDetail.get("city"));
                addressVerificationData.setOriginalZip(addressDetail.get("zip"));
                AddressVerificationData avd = symmetryAddressVerificationServiceImpl.geoCodeAddressNew(addressVerificationData);
                String address1 = "".equals(CommonUtil.nullCheck(avd.getOriginalAddress1()))? "" : avd.getOriginalAddress1();
                String address2 = "".equals(CommonUtil.nullCheck(avd.getOriginalAddress2()))? "" : avd.getOriginalAddress2();
                String normalizedCity = "".equals(CommonUtil.nullCheck(avd.getNormalizedCity()))? "" : avd.getNormalizedCity();
                String normalizedState = "".equals(CommonUtil.nullCheck(avd.getNormalizedState()))? "" : avd.getNormalizedState();
                String zip = "".equals(CommonUtil.nullCheck(avd.getNormalizedZip()))? "" : avd.getNormalizedZip();
                String geoCode = "".equals(CommonUtil.nullCheck(avd.getLocationCode()))? "" : avd.getLocationCode();
                String muniCode = "".equals(CommonUtil.nullCheck(avd.getMunicipalityCode())) ? "" : avd.getMunicipalityCode();
                String transitCode = "".equals(CommonUtil.nullCheck(avd.getTransitDistrictCode())) ? "" : avd.getTransitDistrictCode();
                String schoolCode = "".equals(CommonUtil.nullCheck(avd.getSchoolDistrictCode())) ? "" : avd.getSchoolDistrictCode();
                if (address1.equalsIgnoreCase(CommonUtil.nullCheck(addressDetail.get("addrLine1")))
                        && address2.equalsIgnoreCase(CommonUtil.nullCheck(addressDetail.get("addrLine2")))
                        && normalizedCity.equalsIgnoreCase(CommonUtil.nullCheck(addressDetail.get("city")))
                        && normalizedState.equalsIgnoreCase(CommonUtil.nullCheck(addressDetail.get("state")))
                        && zip.equalsIgnoreCase(CommonUtil.nullCheck(addressDetail.get("zip")))
                        && (!muniCode.trim().equalsIgnoreCase(CommonUtil.nullCheck(addressDetail.get("municipalityCode").trim()))
                        || !schoolCode.trim().equalsIgnoreCase(CommonUtil.nullCheck(addressDetail.get("schoolDistrictCode").trim()))
                        || !geoCode.trim().equalsIgnoreCase(CommonUtil.nullCheck(addressDetail.get("geoCode").trim()))
                        || !transitCode.trim().equalsIgnoreCase(CommonUtil.nullCheck(addressDetail.get("transitDistrictCode").trim())))) {
                    addressDetail.put("responseGeoCode",geoCode);
                    addressDetail.put("responseLocationCode",avd.getLocationCode());
                    addressDetail.put("responseLocationCodeFull",avd.getLocationCodeFull());
                    addressDetail.put("responseMunicipalityCode",muniCode);
                    addressDetail.put("responseSchoolDistrictCode",schoolCode);
                    addressDetail.put("responseTransitCode",transitCode);
                    addressDetail.put("addressId",String.valueOf(addressDetail.get("addressId")));
                    mismatchAddressDetails.add(addressDetail);
                }
            }
            commonDao.saveAPILog(methodName,"getMismatchAddressDetailsSize" ,"Size of mismatch address list fetched from DB: "+mismatchAddressDetails.size(), null);
            return mismatchAddressDetails;
        }catch (Exception e){
            throw new STEException("Error while verifying mismatch address details" + e.getMessage());
        }
    }

    @RequestMapping(value = "/testController/downloadCheckStub", method = RequestMethod.POST, headers = "Accept=application/json")
    @ResponseBody
    public String downloadCheckStub(@RequestBody Map<String,Object> request) throws Exception {

        String fileName = request.get("fileName")+"",
                outPath=environment.getProperty("FILESERVER_OUTPATH"),//"\\var\\chk",
                mountPath=environment.getProperty("MOUNT_PATH"),//"/var/capspay/",
                checkPath=environment.getProperty("FILESERVER_CHK_OUTPATH");// "/var/tmp";
        Boolean isCheck=(Boolean)request.get("isCheck");

        if(!"".equals(CommonUtil.nullCheck(fileName)))
        {
            fileName = request.get("fileName")+"";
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

    @RequestMapping(value = "/testController/testSageJob", method = RequestMethod.POST, headers = "Accept=application/json")
    @ResponseBody
    public String testSageJob() throws Exception {
        if(!"capspay-prod".equalsIgnoreCase(CommonUtil.appName())) {
            automateUploadFileSagaIntacctService.uploadFileSagaIntacct();
        }
        return "Sage Job completed";
    }
    @RequestMapping(value = "/testController/geoCodeServiceOld", method = RequestMethod.POST, headers = "Accept=application/json")
    public @ResponseBody AddressVerificationData geoCodeServiceOld(@RequestBody AddressVerificationData addressVerificationData) throws STEException {
        AddressVerificationData avd = symmetryAddressVerificationServiceImpl.geoCodeAddress(addressVerificationData);
        return avd;
    }
    @RequestMapping(value = "/externalController/deleteReport", method = RequestMethod.POST, headers = "Accept=application/json")
    public void deleteReport(@RequestParam String reportName) throws Exception {
        String methodName = "deleteReport";
        try {
            File resultFile = new File(environment.getProperty("FILESERVER_TMPPATH"), reportName + ".pdf");
            if (resultFile.exists() && resultFile.getCanonicalPath().startsWith(environment.getProperty("FILESERVER_TMPPATH"))) {
                resultFile.delete();
                commonDao.saveAPILog(methodName, "deleteFile", "deleted the file successfully: " + resultFile, null);
            } else {
                commonDao.saveAPILog(methodName, "deleteFile", "could not delete the file : " + resultFile, null);
            }

        } catch (Exception e) {
            commonDao.saveAPILog(methodName, "deleteFile", "Exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method : " + e.getStackTrace()[1].getMethodName() + " : " + e.getMessage(), null);
        }
    }
    @RequestMapping(value = "/testController/pdfStripper", method = RequestMethod.POST, headers = "Accept=application/json")
    public void pdfStripper1(@RequestParam String reportName) throws Exception {
        String methodName = "strippingPdfFile";
        File resultFile = new File(environment.getProperty("FILESERVER_TMPPATH"), reportName + ".pdf");
        try {
            PDDocumentCatalog z= PDDocument.load(resultFile).getDocumentCatalog();
            PDDocumentNameDictionary names = new PDDocumentNameDictionary(z);
            PDEmbeddedFilesNameTreeNode efTree = names.getEmbeddedFiles();
            if(efTree == null){
                commonDao.saveAPILog(methodName, "strippingPdfFile", "embedded files are null " , null);
            }else{
                Map<String, PDComplexFileSpecification> existedNames = efTree.getNames();
                System.out.println(existedNames);
                System.out.println("Total attachments: " + existedNames.size());
                for (Map.Entry<String, PDComplexFileSpecification> entry : existedNames.entrySet()) {
                    PDComplexFileSpecification fileSpec = entry.getValue();
                    PDEmbeddedFile embeddedFile = fileSpec.getEmbeddedFile();
                    byte[] fileBytes = IOUtils.toByteArray(embeddedFile.createInputStream());
                    String outputFileName = String.valueOf(fileSpec.getFile());
                    commonDao.saveAPILog(methodName, "strippingPdfFile", "Extracted: " + outputFileName+ " filebytes "+fileBytes.length, null);
                }
            }
        } catch (Exception e) {
            throw new Exception("Error while stripping the pdf file" + ExceptionUtils.getStackTrace(e));
        }
    }

}

