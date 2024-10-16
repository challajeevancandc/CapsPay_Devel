package com.capspay.dao.test;

import java.util.List;
import java.util.Map;

public interface TestDao {
    List<Map<String, String>> getEmployeeAddressDetails(Map<String, Object> input);
}
