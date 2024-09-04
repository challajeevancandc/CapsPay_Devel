package com.capspay.dao.test.impl;

import com.capspay.dao.test.TestDao;
import org.mybatis.spring.SqlSessionTemplate;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@Repository
public class TestDaoImpl implements TestDao {

    @Autowired
    SqlSessionTemplate sessionTemplate;
    @Override
    public List<Map<String, String>> getEmployeeAddressDetails(Map<String, Object> input) {
        List<Map<String, String>> addressDetails = new ArrayList<Map<String, String>>();
        Map<String, Object> params = new HashMap<String, Object>();
        params.put("state",input.get("state"));
        params.put("limit",Integer.valueOf((String) input.get("limit")));
        addressDetails = sessionTemplate.selectList("testSqlMap.getEmployeeAddressDetails", params);
        return addressDetails;
    }
}
