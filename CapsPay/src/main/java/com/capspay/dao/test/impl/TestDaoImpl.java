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
    public List<Map<String, String>> getEmployeeAddressDetails(String state) {
        List<Map<String, String>> addressDetails = new ArrayList<Map<String, String>>();
        addressDetails = sessionTemplate.selectList("testSqlMap.getEmployeeAddressDetails", state);
        return addressDetails;
    }
}
