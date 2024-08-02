package com.capspay.controller.test;

import com.capspay.controller.venueInterface.VenueInterfaceController;
import com.capspay.dao.common.CommonDao;
import com.capspay.dao.venueInterface.VenueInterfaceTimecardDao;
import com.capspay.quartz.schedule.GetOrganizationsVO;
import com.capspay.quartz.schedule.vo.ResponseVO;
import com.capspay.service.client.ClientService;
import com.capspay.utils.HttpClientUtil;
import com.capspay.utils.URLConstants;
import com.fasterxml.jackson.core.type.TypeReference;
import com.fasterxml.jackson.databind.DeserializationFeature;
import com.fasterxml.jackson.databind.ObjectMapper;
import java.util.Arrays;
import java.util.ResourceBundle;
import org.apache.commons.lang.exception.ExceptionUtils;
import org.apache.http.HttpEntity;
import org.apache.http.HttpResponse;
import com.capspay.controller.ErrorHandlingController;
import com.capspay.controller.common.CommonController;
import com.capspay.quartz.schedule.vo.AuthResponse;
import org.apache.http.entity.StringEntity;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.env.Environment;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

@RestController
public class TestController extends ErrorHandlingController {

    @Autowired
    private CommonController commonController;

    @Autowired
    private ClientService clientService;

    @Autowired
    Environment environment;

    @Autowired
    private VenueInterfaceTimecardDao venueInterfaceTimecardDao;
    @Autowired
    private VenueInterfaceController venueInterfaceController;

    @Autowired
    private CommonDao commonDao;

    @RequestMapping(value = "/testController/getOrganizationDetailsFromFMS", method = RequestMethod.GET, headers = "Accept=application/json")
    public @ResponseBody
    List<GetOrganizationsVO> getOrganizationDetailsFromFMS() throws Exception {

        Map<String, String> headers = new HashMap<String,String>();
        ResponseVO responseVO = null;
        List<GetOrganizationsVO> getOrganizationsVOs = null;
        List<GetOrganizationsVO> matchingResponseVO =new ArrayList<>();
        try {

            // Call to FMS
            AuthResponse authResponse = commonController.fmsAuthentication("getOrganizationDetailsFromFMS");
            headers.put("Authorization", "Bearer " + authResponse.getAccessToken());
            HttpResponse httpResponse = HttpClientUtil.getAPI(environment.getProperty("FMS_BASE_URL") + URLConstants.GET_ORG_LIST, headers);
            HttpEntity responseEntity  = httpResponse.getEntity();

            ObjectMapper objectMapper = new ObjectMapper();
            objectMapper.disable(DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES);
            responseVO = objectMapper.readValue(responseEntity.getContent(), ResponseVO.class);

            if(httpResponse.getStatusLine().getStatusCode() ==200 ) {
                LinkedHashMap<String, List<GetOrganizationsVO>> dataMap = (LinkedHashMap<String, List<GetOrganizationsVO>>)responseVO.getResult();
                getOrganizationsVOs = objectMapper.convertValue(
                        dataMap.get("items"),
                        new TypeReference<List<GetOrganizationsVO>>() { });
                List<Map<String,Object>> clientDetails = clientService.getClientDetailsList();
                    for(Map<String,Object> clientDetail : clientDetails) {
                            Integer externalId = (Integer) clientDetail.get("clientId");
                            String displayName = (String) clientDetail.get("clientName");
                            Integer clientOrgId = (Integer) clientDetail.get("clientOrgId");
                            Integer parentClientOrgId = (Integer) clientDetail.get("parentClientOrgId");
                        if(getOrganizationsVOs !=null && !getOrganizationsVOs.isEmpty()) {
                            for(GetOrganizationsVO getOrganizationsVO : getOrganizationsVOs){
                                if(getOrganizationsVO.getExternalId()!=null  && externalId.equals(String.valueOf(getOrganizationsVO.getExternalId()))
                                && (!displayName.equals(getOrganizationsVO.getDisplayName())
                                        || !clientOrgId.equals(getOrganizationsVO.getId()) || !parentClientOrgId.equals(getOrganizationsVO.getParentId()))){
                                    matchingResponseVO.add(getOrganizationsVO);
                                    break;
                                }
                            }

                        }
                    }
            }
        } catch (Exception e) {
            throw new Exception("Error while fetching organization details from FMS"+e.getMessage());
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
}
