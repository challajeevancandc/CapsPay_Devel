package com.capspay.service.test.impl;

import com.capspay.dao.test.TestDao;
import com.capspay.service.test.TestService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.util.List;
import java.util.Map;

@Service
public class TestServiceImpl implements TestService {

    @Autowired
    TestDao testDao;
    @Override
    public List<Map<String, String>> getEmployeeAddressDetails(String state){
        List<Map<String, String>> addressDetails = testDao.getEmployeeAddressDetails(state);
        return addressDetails;
    }
}
